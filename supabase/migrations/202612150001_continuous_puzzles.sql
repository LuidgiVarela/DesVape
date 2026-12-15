-- Same journal and payloads. Permit safe integer phase indices beyond the starter sets.
create or replace function journey.valid(k text, d jsonb) returns boolean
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
          when key in ('current','unlocked','completed') then 9007199254740991
          else 2147483647 end) then return false; end if;
    end case;
  end loop;
  if k = 'goal' then
    return (d->>'puffs')::int > 0 and
      case when d->>'mode' = 'quit' then (d->>'target')::int = 0
        else (d->>'start')::bigint = 0 and (d->>'target')::int between 1 and (d->>'puffs')::int end;
  elsif k = 'game' then
    return  (d->>'current')::bigint <= (d->>'unlocked')::bigint and
      (d->>'completed')::bigint <= (d->>'unlocked')::bigint + 1;
  end if;
  return true;
end;
$$;
revoke all on function journey.valid(text,jsonb) from public, anon, authenticated, service_role;
