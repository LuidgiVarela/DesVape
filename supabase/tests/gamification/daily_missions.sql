-- Run after the daily missions migration in the disposable test database.
begin;
select 'gamification_test_sandbox'::regnamespace;
insert into auth.users(id) values
 ('00000000-0000-4000-8000-000000000041'), ('00000000-0000-4000-8000-000000000042');
set local role authenticated;

do $$
declare
  uid uuid;
  day date := (statement_timestamp() at time zone 'UTC')::date;
  first_mission text;
  second_mission text;
  first_game text;
  second_game text;
  replay_game text;
  req uuid := gen_random_uuid();
  receipt jsonb;
  snapshot jsonb;
begin
  foreach uid in array array[
    '00000000-0000-4000-8000-000000000041'::uuid,
    '00000000-0000-4000-8000-000000000042'::uuid
  ] loop
    perform set_config('request.jwt.claim.sub', uid::text, true);
    snapshot := public.gamification_sync();
    if not snapshot @> '{"balance":0,"daily_combo_coins":5,"daily_combo_earned":0}' then
      raise exception 'Unexpected initial state: %', snapshot;
    end if;
    if right(uid::text, 1) = '1' then
      first_mission := 'puzzle_completed'; first_game := 'paths';
      second_mission := 'pause_completed'; second_game := null;
    else
      first_mission := 'pause_completed'; first_game := null;
      second_mission := 'puzzle_completed'; second_game := 'paths';
    end if;
    begin
      perform public.gamification_reward(gen_random_uuid(),day,'daily_combo',null);
      raise exception 'Client awarded itself the bonus';
    exception when raise_exception then
      if sqlerrm <> 'mission_unavailable' then raise; end if;
    end;
    receipt := public.gamification_reward(gen_random_uuid(),day,first_mission,first_game);
    if not receipt @> '{"delta":5,"balance_after":5}' then raise exception 'First reward'; end if;
    receipt := public.gamification_reward(req,day,second_mission,second_game);
    if not receipt @> '{"delta":10,"balance_after":15}'
        or receipt <> public.gamification_reward(req,day,second_mission,second_game) then
      raise exception 'Bonus or idempotency mismatch';
    end if;
    -- More levels, replays and switching games must share one daily credit.
    for i in 1..60 loop
      replay_game := (array['paths','shapes','garden','details'])[1 + i % 4];
      begin
        perform public.gamification_reward(gen_random_uuid(),day,'puzzle_completed',replay_game);
        raise exception 'Another puzzle paid';
      exception when raise_exception then
        if sqlerrm <> (case when replay_game = 'paths' then 'step_already_rewarded' else 'daily_limit' end)
          then raise; end if;
      end;
    end loop;
    begin
      perform public.gamification_reward(gen_random_uuid(),day,second_mission,second_game);
      raise exception 'Duplicate activity paid';
    exception when raise_exception then
      if sqlerrm <> 'step_already_rewarded' then raise; end if;
    end;
    snapshot := public.gamification_sync();
    if not snapshot @> '{"balance":15,"earned_today":15,"revision":2,"daily_combo_earned":5}'
      or jsonb_array_length(snapshot->'missions') <> 2 then
      raise exception 'Incorrect mission snapshot: %', snapshot;
    end if;
  end loop;
end;
$$;
rollback;
