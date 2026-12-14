-- Private, append-only stream. Revision order is per account, including retries.
create schema journey;
revoke all on schema journey from public, anon, authenticated, service_role;
create table journey.streams (
  owner uuid primary key references auth.users(id) on delete cascade,
  head bigint not null default 0 check (head >= 0)
);
create table journey.changes (
  owner uuid not null references journey.streams on delete cascade,
  revision bigint not null check (revision > 0),
  op_id uuid not null,
  kind text not null,
  data jsonb not null check (jsonb_typeof(data) = 'object'),
  primary key (owner, revision),
  unique (owner, op_id)
);
alter table journey.streams enable row level security;
alter table journey.changes enable row level security;
revoke all on all tables in schema journey from public, anon, authenticated, service_role;

-- No arbitrary metadata, free text, owner or credentials in the wire format.
create function journey.valid(k text, d jsonb) returns boolean
language plpgsql immutable security invoker set search_path = '' as $$
declare
  required text[];
  key text;
  val text;
begin
  required := case k
    when 'goal' then array['mode','puffs','spend','period','start','target','created','at']
    when 'baseline' then array['day','puffs','handled','recorded','target','created','at']
    when 'sample' then array['at']
    when 'boundary' then array['at']
    when 'puff' then array['day','at','target','sample']
    when 'undo' then array['day','at','ref']
    when 'confirm' then array['day','at','target']
    when 'completion' then array['day','at','target','session']
    when 'receipt' then array['session','at']
    when 'session' then array['session','started','result','answered']
    when 'game' then array['game','current','unlocked','completed']
    when 'appearance' then array['appearance']
    when 'sound' then array['sound']
    when 'avatar' then array['avatar']
  end;
  if required is null or not (d ?& required) or d - required <> '{}'::jsonb then
    return false;
  end if;
  foreach key in array required loop
    val := d->>key;
    if val is null then return false; end if;
    case key
      when 'day' then
        if val !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' or val::date is null then return false; end if;
      when 'session', 'ref' then
        if val !~ '^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$' then return false; end if;
      when 'mode' then if val not in ('quit','reduce') then return false; end if;
      when 'period' then if val not in ('weekly','fortnightly','monthly') then return false; end if;
      when 'game' then if val not in ('paths','shapes','garden','details') then return false; end if;
      when 'appearance' then if val not in ('system','light','dark') then return false; end if;
      when 'result' then if val not in ('open','passed','reduced','strong') then return false; end if;
      else
        if jsonb_typeof(d->key) <> 'number' or val !~ '^(0|[1-9][0-9]{0,16})$' then return false; end if;
        if val::bigint > (case
          when key in ('at','created','start') then 9007199254740991
          when key in ('started','answered') then 9007199254740
          when key in ('recorded','sound','sample') then 1
          when key = 'avatar' then 3
          when key in ('current','unlocked','completed') then 10000
          else 2147483647 end) then return false; end if;
    end case;
  end loop;
  if k = 'goal' then
    return (d->>'puffs')::int > 0 and
      case when d->>'mode' = 'quit' then (d->>'target')::int = 0
        else (d->>'start')::bigint = 0 and (d->>'target')::int between 1 and (d->>'puffs')::int end;
  elsif k = 'game' then
    return (d->>'unlocked')::int < (case when d->>'game' = 'details' then 8 else 12 end) and
      (d->>'current')::int <= (d->>'unlocked')::int and
      (d->>'completed')::int <= (d->>'unlocked')::int + 1;
  end if;
  return true;
end;
$$;
revoke all on function journey.valid(text,jsonb) from public, anon, authenticated, service_role;

-- p_owner is a precondition against a client switching sessions in flight.
create function public.journey_sync(p_owner uuid, p_after bigint, p_changes jsonb) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  last_rev bigint;
  change jsonb;
  request_id uuid;
  action text;
  body jsonb;
  prior journey.changes%rowtype;
  page jsonb;
begin
  if uid is null or uid is distinct from p_owner or not exists (select 1 from auth.users where id = uid) then
    raise sqlstate '42501' using message = 'account_required';
  end if;
  if p_after is null or p_after < 0 or jsonb_typeof(p_changes) is distinct from 'array'
     or jsonb_array_length(p_changes) > 100 or octet_length(p_changes::text) > 65536 then
    raise sqlstate '22023' using message = 'invalid_batch';
  end if;
  insert into journey.streams(owner) values(uid) on conflict do nothing;
  select head into strict last_rev from journey.streams where owner = uid for update;
  if p_after > last_rev then
    raise sqlstate '22023' using message = 'invalid_cursor';
  end if;
  for change in select value from jsonb_array_elements(p_changes) loop
    request_id := (change->>'id')::uuid;
    action := change->>'kind';
    body := change->'data';
    if request_id is null or change - array['id','kind','data'] <> '{}'::jsonb
       or jsonb_typeof(body) is distinct from 'object' or
       journey.valid(action,body) is not true then
      raise sqlstate '22023' using message = 'invalid_change';
    end if;
    select * into prior from journey.changes where owner = uid and op_id = request_id;
    if found then
      if prior.kind <> action or prior.data <> body then
        raise sqlstate '22023' using message = 'request_conflict';
      end if;
      continue;
    end if;
    if action = 'undo' and not exists (
      select 1 from journey.changes where owner = uid and op_id = (body->>'ref')::uuid
        and kind = 'puff' and data->>'day' = body->>'day'
    ) then
      raise sqlstate '22023' using message = 'invalid_undo';
    end if;
    last_rev := last_rev + 1;
    insert into journey.changes(owner,revision,op_id,kind,data)
      values(uid,last_rev,request_id,action,body);
  end loop;
  update journey.streams set head = last_rev where owner = uid and head <> last_rev;
  select coalesce(jsonb_agg(jsonb_build_object(
    'revision',revision,'id',op_id,'kind',kind,'data',data
  ) order by revision),'[]'::jsonb) into page from (
    select revision,op_id,kind,data from journey.changes
      where owner = uid and revision > p_after order by revision limit 100
  ) changes;
  return jsonb_build_object('head',last_rev,'changes',page);
end;
$$;
revoke all on function public.journey_sync(uuid,bigint,jsonb) from public, anon, service_role;
grant execute on function public.journey_sync(uuid,bigint,jsonb) to authenticated;
