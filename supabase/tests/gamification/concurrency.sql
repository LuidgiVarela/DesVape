-- Docker sandbox only. These tests commit across two real backends.
select 'gamification_test_sandbox'::regnamespace;
create extension dblink;
insert into auth.users values ('00000000-0000-4000-8000-000000000003');
insert into gamification.catalog(item_id,category,display_name,price,listed) values
  ('one','head','One',5,true), ('two','head','Two',10,true), ('three','head','Three',10,true);

do $$
declare
  conn text;
begin
  foreach conn in array array['writer_a','writer_b'] loop
    perform dblink_connect(conn,'dbname=postgres user=postgres');
    perform dblink_exec(conn,'set role authenticated');
    perform dblink_exec(conn,$q$set request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003'$q$);
    perform dblink_exec(conn,'set statement_timeout = 10000');
  end loop;
end;
$$;

-- Hold A open until PostgreSQL confirms B is actually blocked by A.
create function pg_temp.race(a text, b text, expected_error text default null) returns void
language plpgsql as $$
declare
  pid_a integer;
  pid_b integer;
  result_a jsonb;
  result_b jsonb;
  err text;
  deadline timestamptz := clock_timestamp() + interval '5 seconds';
begin
  select pid into pid_a from dblink('writer_a','select pg_backend_pid()') as x(pid int);
  select pid into pid_b from dblink('writer_b','select pg_backend_pid()') as x(pid int);
  perform dblink_exec('writer_a','begin');
  select val into strict result_a from dblink('writer_a', a) as x(val jsonb);
  perform dblink_send_query('writer_b', b);
  while not pid_a = any(pg_blocking_pids(pid_b)) loop
    if clock_timestamp() > deadline then raise exception 'B did not wait for A'; end if;
    perform pg_sleep(0.01);
  end loop;
  perform dblink_exec('writer_a','commit');
  select val into result_b from dblink_get_result('writer_b',false) as x(val jsonb);
  err := dblink_error_message('writer_b');
  perform * from dblink_get_result('writer_b') as x(val jsonb);
  if expected_error is null then
    if result_a is null or result_b is distinct from result_a then
      raise exception 'Concurrent replay mismatch: %', err;
    end if;
  elsif err is null or position(expected_error in err) = 0 or result_b is not null then
    raise exception 'Expected %, received %', expected_error, err;
  end if;
end;
$$;

do $$
declare
  day_key date := (statement_timestamp() at time zone 'UTC')::date;
  reward text := format('select public.gamification_reward(%L,%L,''pause_completed'')',
    gen_random_uuid(), day_key);
  buy text := 'select public.gamification_purchase(gen_random_uuid(),''one'',5)';
  puzzle text := format('select public.gamification_reward(gen_random_uuid(),%L,''puzzle_completed'',',day_key);
begin
  perform pg_temp.race(reward, reward);
  perform pg_temp.race(buy, buy, 'already_owned');
  perform pg_temp.race(puzzle || '''paths'')', puzzle || '''paths'')', 'step_already_rewarded');
  perform pg_temp.race(puzzle || '''garden'')', puzzle || '''shapes'')', 'daily_limit');
  perform pg_temp.race('select public.gamification_purchase(gen_random_uuid(),''two'',10)',
    'select public.gamification_purchase(gen_random_uuid(),''three'',10)', 'insufficient_balance');
  perform pg_temp.race('select public.gamification_equip(gen_random_uuid(),''head'',''one'')',
    'select public.gamification_equip(gen_random_uuid(),''head'',''one'')', 'equipment_unchanged');
  perform dblink_disconnect('writer_a');
  perform dblink_disconnect('writer_b');
  if not exists (select from gamification.wallets where balance = 0 and revision = 6)
    or (select count(*) from gamification.transactions) <> 6
    or (select count(*) from gamification.inventory) <> 2
    or (select count(*) from gamification.equipped) <> 1
    or (select sum(earned) from gamification.daily_progress) <> 15 then
    raise exception 'Concurrent writes broke invariants';
  end if;
end;
$$;

-- Other suites check the exact production catalog in the same sandbox.
delete from auth.users where id = '00000000-0000-4000-8000-000000000003';
delete from gamification.catalog where item_id in ('one','two','three');
