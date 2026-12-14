-- One paid puzzle, one paid pause and one pair bonus per UTC day.
alter table gamification.reward_rules
  drop constraint reward_rules_mission_check,
  add constraint reward_rules_mission_check
    check (mission in ('puzzle_completed', 'pause_completed', 'daily_combo'));

update gamification.reward_rules set daily_steps = 1 where mission = 'puzzle_completed';
insert into gamification.reward_rules (mission, coins, daily_steps)
values ('daily_combo', 5, 1);

create or replace function gamification.apply_reward(
  p_user uuid, p_day date, p_args jsonb
) returns integer
language plpgsql security invoker set search_path = '' as $$
declare
  rule gamification.reward_rules%rowtype;
  cap integer;
  earned_today bigint;
  done integer;
  bonus integer;
  game text := p_args->>'game';
begin
  if p_args->>'day' is distinct from to_char(p_day, 'YYYY-MM-DD') then
    raise sqlstate 'P0001' using message = 'day_changed';
  end if;
  select daily_coin_limit into strict cap from gamification.economy for share;
  select * into rule from gamification.reward_rules r
    where r.mission = p_args->>'mission' and r.enabled and r.mission in ('puzzle_completed', 'pause_completed') for share;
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
  -- mutate holds the account wallet lock throughout. The pair bonus is
  -- recorded once and included in the same receipt as the second activity.
  select r.coins into bonus from gamification.reward_rules r
    where r.mission = 'daily_combo' and r.enabled for share;
  if bonus is not null and earned_today + rule.coins + bonus <= cap and exists (
    select 1 from gamification.daily_progress d
    where d.user_id = p_user and d.utc_day = p_day
      and d.mission = case rule.mission
        when 'puzzle_completed' then 'pause_completed' else 'puzzle_completed' end
  ) then
    insert into gamification.daily_progress (user_id, utc_day, mission, steps, earned)
      values (p_user, p_day, 'daily_combo', 1, bonus)
      on conflict (user_id, utc_day, mission) do nothing;
    if found then return rule.coins + bonus; end if;
  end if;
  return rule.coins;
end;
$$;

-- The original missions array stays compatible with older builds.
create or replace function public.gamification_sync() returns jsonb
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
      'daily_combo_coins', (select r.coins from gamification.reward_rules r
        where r.mission = 'daily_combo' and r.enabled),
      'daily_combo_earned', coalesce((select d.earned from gamification.daily_progress d
        where d.user_id = uid and d.utc_day = today and d.mission = 'daily_combo'),0),
      'missions', coalesce((
        select jsonb_agg(jsonb_build_object(
          'mission', r.mission, 'coins', r.coins, 'daily_steps', r.daily_steps,
          'steps', coalesce(d.steps,0), 'earned', coalesce(d.earned,0)
        ) order by r.mission)
        from gamification.reward_rules r left join gamification.daily_progress d
          on d.user_id = uid and d.utc_day = today and d.mission = r.mission
        where r.enabled and r.mission <> 'daily_combo'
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
