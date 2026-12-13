-- For isolated test databases only. Requires auth.users, auth.uid() and the migrations.
begin;
select 'gamification_test_sandbox'::regnamespace;
set local timezone = 'Pacific/Auckland';
insert into auth.users(id) values
 ('00000000-0000-4000-8000-000000000001'), ('00000000-0000-4000-8000-000000000002');
insert into gamification.catalog(item_id, category, display_name, price, listed) values
 ('cap','head','Cap',5,true), ('hat','head','Hat',4,true),
 ('rare','head','Rare',100,true), ('hidden','head','Hidden',1,false);

create function pg_temp.check_ok(ok boolean, label text) returns void
language plpgsql as $$
begin
  if ok is not true then raise exception 'Failed: %', label; end if;
end;
$$;
create function pg_temp.reject(cmd text, code text, msg text default null) returns void
language plpgsql as $$
begin
  begin
    execute cmd;
  exception when others then
    if sqlstate = code and (msg is null or msg = sqlerrm) then return; end if;
    raise;
  end;
  raise exception 'Unexpected success: %', cmd;
end;
$$;

do $$
declare
  r record;
  role_name text;
begin
  for r in select oid, relname, relrowsecurity from pg_class
           where relnamespace = 'gamification'::regnamespace and relkind = 'r' loop
    perform pg_temp.check_ok(r.relrowsecurity, r.relname);
    foreach role_name in array array['anon','authenticated'] loop
      perform pg_temp.check_ok(not has_table_privilege(role_name,r.oid,
        'select,insert,update,delete,truncate,references,trigger'), 'direct grant ' || r.relname);
    end loop;
  end loop;
  for r in select oid, proname, prosecdef, proconfig from pg_proc
           where pronamespace = 'public'::regnamespace and proname like 'gamification_%' loop
    perform pg_temp.check_ok(r.prosecdef and 'search_path=""' = any(r.proconfig)
      and not has_function_privilege('anon',r.oid,'execute')
      and has_function_privilege('authenticated',r.oid,'execute'), r.proname);
  end loop;
end;
$$;

set local role anon;
select pg_temp.reject('select public.gamification_sync()', '42501');
set local role authenticated;
select pg_temp.reject('select public.gamification_sync()', '42501', 'account_required');
set local request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
select pg_temp.reject('update gamification.wallets set balance = 999', '42501');
select pg_temp.reject('delete from gamification.transactions', '42501');
select pg_temp.reject('insert into gamification.inventory default values', '42501');
select pg_temp.reject('select gamification.mutate(gen_random_uuid(), null, null)', '42501');

do $$
declare
  today date := (statement_timestamp() at time zone 'UTC')::date;
  first_id uuid := gen_random_uuid();
  purchase_id uuid := gen_random_uuid();
  equip_id uuid := gen_random_uuid();
  receipt jsonb;
  snapshot jsonb;
begin
  snapshot := public.gamification_sync();
  perform pg_temp.check_ok(snapshot @> '{"balance":0,"revision":0}' and
    jsonb_array_length(snapshot->'catalog') = 3 and (snapshot->>'utc_day')::date = today, 'initial');
  perform pg_temp.reject('select public.gamification_purchase(gen_random_uuid(),''hidden'',1)',
    'P0001', 'item_unavailable');
  perform pg_temp.reject('select public.gamification_purchase(gen_random_uuid(),''cap'',5)',
    'P0001', 'insufficient_balance');
  perform pg_temp.reject(format('select public.gamification_reward(null,%L,''pause_completed'')',today),
    '22023','invalid_request');
  perform pg_temp.reject(format('select public.gamification_reward(gen_random_uuid(),%L,''pause_completed'')',today-1),
    'P0001','day_changed');
  perform pg_temp.reject(format('select public.gamification_reward(gen_random_uuid(),%L,''zero_puffs'')',today),
    'P0001','mission_unavailable');
  perform pg_temp.reject(format('select public.gamification_reward(gen_random_uuid(),%L,''puzzle_completed'',''fake'')',today),
    '22023','invalid_game');
  receipt := public.gamification_reward(first_id,today,'puzzle_completed','paths');
  perform pg_temp.check_ok(receipt @> '{"revision":1,"delta":5,"balance_after":5}'
    and not receipt ? 'user_id' and receipt = public.gamification_reward(first_id,today,'puzzle_completed','paths'), 'reward retry');
  perform pg_temp.reject(format('select public.gamification_purchase(%L,''cap'',5)',first_id),
    'P0001','request_conflict');
  perform pg_temp.reject(format('select public.gamification_reward(gen_random_uuid(),%L,''puzzle_completed'',''paths'')',today),
    'P0001','step_already_rewarded');
  perform public.gamification_reward(gen_random_uuid(),today,'puzzle_completed','shapes');
  perform pg_temp.reject(format('select public.gamification_reward(gen_random_uuid(),%L,''puzzle_completed'',''garden'')',today),
    'P0001','daily_limit');
  perform pg_temp.reject('select public.gamification_purchase(gen_random_uuid(),''cap'',1)',
    'P0001','price_changed');
  receipt := public.gamification_purchase(purchase_id,'cap',5);
  perform pg_temp.check_ok(receipt @> '{"delta":-5,"balance_after":5}'
    and receipt = public.gamification_purchase(purchase_id,'cap',5), 'purchase retry');
  perform pg_temp.reject('select public.gamification_purchase(gen_random_uuid(),''cap'',5)',
    'P0001','already_owned');
  perform pg_temp.reject('select public.gamification_equip(gen_random_uuid(),''face'',''cap'')',
    'P0001','item_not_owned_or_wrong_category');
  receipt := public.gamification_equip(equip_id,'head','cap');
  perform pg_temp.reject('select public.gamification_equip(gen_random_uuid(),''head'',''cap'')',
    'P0001','equipment_unchanged');
  perform public.gamification_purchase(gen_random_uuid(),'hat',4);
  perform public.gamification_equip(gen_random_uuid(),'head','hat');
  perform pg_temp.check_ok(receipt = public.gamification_equip(equip_id,'head','cap')
    and public.gamification_sync()->'equipped' = '{"head":"hat"}'::jsonb, 'equip replay after replacement');
  perform public.gamification_equip(gen_random_uuid(),'head',null);
  perform pg_temp.check_ok(public.gamification_sync()->'equipped' = '{}'::jsonb, 'unequip');
  perform public.gamification_equip(gen_random_uuid(),'head','hat');
  snapshot := public.gamification_sync();
  perform pg_temp.check_ok(snapshot @> '{"balance":1,"earned_today":10,"revision":8,"inventory":["cap","hat"],
    "rewarded_games":["paths","shapes"],"missions":[{"mission":"puzzle_completed","steps":2}]}'
    and jsonb_array_length(public.gamification_history(2,2)) = 2
    and public.gamification_history(2,2)->0->>'revision' = '3', 'sync and pagination');
  perform pg_temp.reject('select public.gamification_history(0,101)', '22023','invalid_cursor');
end;
$$;

reset role;
-- Reject a failure after the purchase has inserted the inventory row.
create function pg_temp.fail_receipt() returns trigger language plpgsql as $$
begin
  raise exception 'receipt_failure';
end;
$$;
create trigger fail_receipt before insert on gamification.transactions
  for each row execute function pg_temp.fail_receipt();
update gamification.catalog set price = 1 where item_id = 'rare';
set local role authenticated;
select pg_temp.reject('select public.gamification_purchase(gen_random_uuid(),''rare'',1)',
  'P0001','receipt_failure');
select pg_temp.check_ok(public.gamification_sync() @> '{"revision":8,"balance":1}'
  and public.gamification_sync()->'inventory' = '["cap","hat"]'::jsonb, 'atomic rollback');
reset role;
drop trigger fail_receipt on gamification.transactions;
update gamification.economy set daily_coin_limit = 12;
update gamification.reward_rules set coins = 3 where mission = 'pause_completed';
update gamification.catalog set listed = false where item_id = 'cap';
set local role authenticated;
select pg_temp.reject($q$select public.gamification_reward(gen_random_uuid(),
  (statement_timestamp() at time zone 'UTC')::date,'pause_completed')$q$,'P0001','daily_limit');
select pg_temp.check_ok(jsonb_array_length(public.gamification_sync()->'catalog') = 3,
  'delisted item retained for owner');

set local request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
select pg_temp.check_ok(public.gamification_history() = '[]'::jsonb
  and public.gamification_sync()->'inventory' = '[]'::jsonb
  and public.gamification_sync()->'equipped' = '{}'::jsonb
  and jsonb_array_length(public.gamification_sync()->'catalog') = 2, 'account isolation');
select pg_temp.reject('select public.gamification_equip(gen_random_uuid(),''head'',''hat'')',
  'P0001','item_not_owned_or_wrong_category');
select pg_temp.check_ok(public.gamification_reward(gen_random_uuid(),
  (statement_timestamp() at time zone 'UTC')::date,'pause_completed')->>'delta' = '3', 'new rate');

reset role;
-- Simulate yesterday's committed receipt. A late retry must not spend today's quota.
update gamification.transactions
   set occurred_at = occurred_at - interval '24 hours',
       arguments = jsonb_set(arguments, '{day}', to_jsonb(utc_day - 1)),
       request_id = '00000000-0000-4000-8000-000000000010'
 where user_id = '00000000-0000-4000-8000-000000000002';
update gamification.daily_progress set utc_day = utc_day - 1
 where user_id = '00000000-0000-4000-8000-000000000002';
set local role authenticated;
select pg_temp.check_ok(public.gamification_reward('00000000-0000-4000-8000-000000000010',
  (statement_timestamp() at time zone 'UTC')::date-1,'pause_completed')->>'revision' = '1'
  and public.gamification_sync()->>'earned_today' = '0', 'late retry');
select pg_temp.check_ok(public.gamification_reward(gen_random_uuid(),
  (statement_timestamp() at time zone 'UTC')::date,'pause_completed')->>'balance_after' = '6', 'new day');
reset role;
-- Even accidental table and schema grants leave RLS in default-deny mode.
grant usage on schema gamification to authenticated;
grant select,insert,update,delete on all tables in schema gamification to authenticated;
set local role authenticated;
select pg_temp.check_ok(not exists (select from gamification.wallets), 'RLS read');
select pg_temp.reject('insert into gamification.wallets(user_id) values (gen_random_uuid())','42501');
select pg_temp.reject('select gamification.current_owner()', '42501');
reset role;
select pg_temp.reject('update gamification.wallets set balance = -1', '23514');
select pg_temp.reject($q$insert into gamification.equipped values
  ('00000000-0000-4000-8000-000000000002','head','cap')$q$, '23503');
select pg_temp.check_ok(not exists (
  select from gamification.wallets w
  where w.balance <> (select sum(t.delta) from gamification.transactions t where t.user_id = w.user_id)
), 'ledger consistency');
delete from auth.users where id = '00000000-0000-4000-8000-000000000001';
select pg_temp.check_ok((select count(*) = 1 from gamification.wallets)
  and (select count(*) = 2 from gamification.transactions)
  and (select count(*) = 2 from gamification.daily_progress)
  and not exists (select from gamification.inventory)
  and not exists (select from gamification.equipped), 'cascade and preserve B');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
select pg_temp.reject('select public.gamification_sync()', '42501', 'account_required');
rollback;
