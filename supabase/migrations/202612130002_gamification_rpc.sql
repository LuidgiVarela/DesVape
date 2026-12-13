-- Only typed public entry points may construct a command.
create function gamification.current_owner() returns uuid
language plpgsql stable security invoker set search_path = '' as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null or not exists (select 1 from auth.users u where u.id = uid) then
    raise sqlstate '42501' using message = 'account_required';
  end if;
  return uid;
end;
$$;

create function gamification.apply_reward(
  p_user uuid, p_day date, p_args jsonb
) returns integer
language plpgsql security invoker set search_path = '' as $$
declare
  rule gamification.reward_rules%rowtype;
  cap integer;
  earned_today bigint;
  done integer;
  game text := p_args->>'game';
begin
  if p_args->>'day' is distinct from to_char(p_day, 'YYYY-MM-DD') then
    raise sqlstate 'P0001' using message = 'day_changed';
  end if;
  select daily_coin_limit into strict cap from gamification.economy for share;
  select * into rule from gamification.reward_rules r
    where r.mission = p_args->>'mission' and r.enabled for share;
  if not found then
    raise sqlstate 'P0001' using message = 'mission_unavailable';
  end if;
  if (rule.mission = 'puzzle_completed' and
      (game is null or game not in ('paths','shapes','garden','details')))
     or (rule.mission = 'pause_completed' and game is not null) then
    raise sqlstate '22023' using message = 'invalid_game';
  end if;
  if exists (
    select 1 from gamification.transactions t
    where t.user_id = p_user and t.utc_day = p_day and t.operation = 'reward'
      and t.arguments->>'mission' = rule.mission
      and coalesce(t.arguments->>'game','') = coalesce(game,'')
  ) then
    raise sqlstate 'P0001' using message = 'step_already_rewarded';
  end if;
  select coalesce(sum(d.earned),0), coalesce(max(d.steps) filter (where d.mission = rule.mission),0)
    into earned_today, done from gamification.daily_progress d
    where d.user_id = p_user and d.utc_day = p_day;
  if done >= rule.daily_steps or earned_today + rule.coins > cap then
    raise sqlstate 'P0001' using message = 'daily_limit';
  end if;
  insert into gamification.daily_progress as d (user_id, utc_day, mission, steps, earned)
    values (p_user, p_day, rule.mission, 1, rule.coins)
    on conflict (user_id, utc_day, mission) do update
      set steps = d.steps + 1, earned = d.earned + excluded.earned;
  return rule.coins;
end;
$$;

-- Pin the wire format. New internal columns must never be exposed implicitly.
create function gamification.receipt(t gamification.transactions) returns jsonb
language sql stable security invoker set search_path = '' as $$
  select jsonb_build_object(
    'request_id', t.request_id, 'revision', t.revision, 'operation', t.operation,
    'arguments', t.arguments, 'delta', t.delta, 'balance_after', t.balance_after,
    'occurred_at', t.occurred_at, 'utc_day', t.utc_day);
$$;

create function gamification.mutate(p_request_id uuid, p_operation text, p_args jsonb)
returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  uid uuid := gamification.current_owner();
  stamp timestamptz := statement_timestamp();
  wallet gamification.wallets%rowtype;
  receipt gamification.transactions%rowtype;
  item text := p_args->>'item_id';
  slot text := p_args->>'category';
  cost integer;
  change integer := 0;
begin
  if p_request_id is null or octet_length(p_args::text) > 512 then
    raise sqlstate '22023' using message = 'invalid_request';
  end if;
  -- Serialize even the first two commands for a new account. All checks for
  -- duplicates and remaining quota happen AFTER acquiring the same row lock.
  insert into gamification.wallets(user_id) values (uid) on conflict do nothing;
  select * into strict wallet from gamification.wallets w where w.user_id = uid for update;
  select * into receipt from gamification.transactions t
    where t.user_id = uid and t.request_id = p_request_id;
  if found then
    if receipt.operation <> p_operation or receipt.arguments <> p_args then
      raise sqlstate 'P0001' using message = 'request_conflict';
    end if;
    return gamification.receipt(receipt);
  end if;

  case p_operation
    when 'reward' then
      change := gamification.apply_reward(uid, (stamp at time zone 'UTC')::date, p_args);
    when 'purchase' then
      select price into cost from gamification.catalog c where c.item_id = item and c.listed for share;
      if not found then
        raise sqlstate 'P0001' using message = 'item_unavailable';
      end if;
      if exists (select 1 from gamification.inventory i where i.user_id = uid and i.item_id = item) then
        raise sqlstate 'P0001' using message = 'already_owned';
      end if;
      if cost is distinct from (p_args->>'expected_price')::integer then
        raise sqlstate 'P0001' using message = 'price_changed';
      end if;
      if wallet.balance < cost then
        raise sqlstate 'P0001' using message = 'insufficient_balance';
      end if;
      insert into gamification.inventory(user_id, item_id, acquired_at) values (uid, item, stamp);
      change := -cost;
    when 'equip' then
      if slot is null or slot !~ '^[a-z][a-z0-9_]{0,31}$' then
        raise sqlstate '22023' using message = 'invalid_category';
      end if;
      if item is null then
        delete from gamification.equipped e where e.user_id = uid and e.category = slot;
      else
        if not exists (
          select 1 from gamification.inventory i join gamification.catalog c using (item_id)
          where i.user_id = uid and i.item_id = item and c.category = slot
        ) then
          raise sqlstate 'P0001' using message = 'item_not_owned_or_wrong_category';
        end if;
        insert into gamification.equipped as e (user_id, category, item_id) values (uid, slot, item)
          on conflict (user_id, category) do update set item_id = excluded.item_id
          where e.item_id <> excluded.item_id;
      end if;
      if not found then
        raise sqlstate 'P0001' using message = 'equipment_unchanged';
      end if;
    else
      raise sqlstate '22023' using message = 'invalid_operation';
  end case;

  update gamification.wallets w set balance = w.balance + change, revision = w.revision + 1
    where w.user_id = uid returning * into strict wallet;
  insert into gamification.transactions
    (user_id, request_id, revision, operation, arguments, delta, balance_after, occurred_at)
    values (uid, p_request_id, wallet.revision, p_operation, p_args, change, wallet.balance, stamp)
    returning * into strict receipt;
  return gamification.receipt(receipt);
end;
$$;

revoke all on all functions in schema gamification from public, anon, authenticated, service_role;

create function public.gamification_reward(
  p_request_id uuid, p_day date, p_mission text, p_game text default null
) returns jsonb language sql security definer set search_path = '' as $$
  select gamification.mutate(p_request_id, 'reward', jsonb_build_object(
    'day', p_day, 'mission', p_mission, 'game', p_game));
$$;

create function public.gamification_purchase(
  p_request_id uuid, p_item_id text, p_expected_price integer
) returns jsonb language sql security definer set search_path = '' as $$
  select gamification.mutate(p_request_id, 'purchase', jsonb_build_object(
    'item_id', p_item_id, 'expected_price', p_expected_price));
$$;

create function public.gamification_equip(
  p_request_id uuid, p_category text, p_item_id text
) returns jsonb language sql security definer set search_path = '' as $$
  select gamification.mutate(p_request_id, 'equip', jsonb_build_object(
    'category', p_category, 'item_id', p_item_id));
$$;

-- One consistent snapshot, including zero state before the first command.
create function public.gamification_sync() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  uid uuid := gamification.current_owner();
  today date := (statement_timestamp() at time zone 'UTC')::date;
begin
  return (
    select jsonb_build_object(
      'server_time', statement_timestamp(), 'utc_day', today,
      'balance', coalesce(w.balance, 0), 'revision', coalesce(w.revision, 0),
      'daily_coin_limit', s.daily_coin_limit,
      'earned_today', (select coalesce(sum(d.earned),0) from gamification.daily_progress d
        where d.user_id = uid and d.utc_day = today),
      'missions', coalesce((
        select jsonb_agg(jsonb_build_object(
          'mission', r.mission, 'coins', r.coins, 'daily_steps', r.daily_steps,
          'steps', coalesce(d.steps,0), 'earned', coalesce(d.earned,0)
        ) order by r.mission)
        from gamification.reward_rules r left join gamification.daily_progress d
          on d.user_id = uid and d.utc_day = today and d.mission = r.mission
        where r.enabled
      ), '[]'::jsonb),
      'rewarded_games', coalesce((
        select jsonb_agg(t.arguments->>'game' order by t.arguments->>'game')
        from gamification.transactions t where t.user_id = uid and t.utc_day = today
          and t.operation = 'reward' and t.arguments->>'mission' = 'puzzle_completed'
      ), '[]'::jsonb),
      'catalog', coalesce((
        select jsonb_agg(jsonb_build_object(
          'item_id', c.item_id, 'category', c.category, 'display_name', c.display_name,
          'price', c.price, 'listed', c.listed
        ) order by c.item_id) from gamification.catalog c
        where c.listed or exists (select 1 from gamification.inventory i
          where i.user_id = uid and i.item_id = c.item_id)
      ), '[]'::jsonb),
      'inventory', coalesce((
        select jsonb_agg(i.item_id order by i.item_id)
        from gamification.inventory i where i.user_id = uid
      ), '[]'::jsonb),
      'equipped', coalesce((
        select jsonb_object_agg(e.category, e.item_id)
        from gamification.equipped e where e.user_id = uid
      ), '{}'::jsonb)
    ) from gamification.economy s left join gamification.wallets w on w.user_id = uid
  );
end;
$$;

create function public.gamification_history(p_after bigint default 0, p_limit integer default 50)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  uid uuid := gamification.current_owner();
begin
  if p_after is null or p_after < 0 or p_limit is null or p_limit not between 1 and 100 then
    raise sqlstate '22023' using message = 'invalid_cursor';
  end if;
  return (
    select coalesce(jsonb_agg(gamification.receipt(page.entry) order by page.revision), '[]'::jsonb)
    from (select t as entry, t.revision from gamification.transactions t
          where t.user_id = uid and t.revision > p_after
          order by t.revision limit p_limit) page
  );
end;
$$;

revoke all on function
  public.gamification_reward(uuid,date,text,text),
  public.gamification_purchase(uuid,text,integer),
  public.gamification_equip(uuid,text,text),
  public.gamification_sync(),
  public.gamification_history(bigint,integer)
from public, anon, authenticated, service_role;

grant execute on function
  public.gamification_reward(uuid,date,text,text),
  public.gamification_purchase(uuid,text,integer),
  public.gamification_equip(uuid,text,text),
  public.gamification_sync(),
  public.gamification_history(bigint,integer)
to authenticated;
