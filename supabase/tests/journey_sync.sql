-- Disposable test database only
begin;
select 'gamification_test_sandbox'::regnamespace;
insert into auth.users values ('aaaaaaaa-aaaa-aaaa-aaaa-000000001111'),('aaaaaaaa-aaaa-aaaa-aaaa-000000002222');
do $$
begin
  assert not has_function_privilege('anon','public.journey_sync(uuid,bigint,jsonb)','execute');
  assert (select bool_and(relrowsecurity) from pg_class where relnamespace='journey'::regnamespace and relkind='r');
end $$;
set local role authenticated;
do $$
declare
  a uuid := 'aaaaaaaa-aaaa-aaaa-aaaa-000000001111';
  b uuid := 'aaaaaaaa-aaaa-aaaa-aaaa-000000002222';
  op jsonb := '{"id":"aaaaaaaa-0000-0000-0000-000000000001","kind":"puff","data":{"day":"2026-12-13","target":0,"sample":1,"at":123456789}}';
  page jsonb;
begin
  perform set_config('request.jwt.claim.sub', a::text, true);
  begin
    perform * from journey.changes;
    raise exception 'direct read';
  exception when insufficient_privilege then null; end;
  begin
    delete from journey.streams;
    raise exception 'direct write';
  exception when insufficient_privilege then null; end;
  page := public.journey_sync(a,0,jsonb_build_array(op,op));
  assert page->>'head'='1';
  assert page=public.journey_sync(a,0,jsonb_build_array(op));
  begin
    perform public.journey_sync(a,0,jsonb_build_array(jsonb_set(op,'{data,at}','1')));
    raise exception 'conflict';
  exception when invalid_parameter_value then null; end;
  begin
    perform public.journey_sync(a,1,jsonb_build_array(jsonb_set(op,'{id}',to_jsonb(gen_random_uuid())),
      jsonb_set(op,'{data,reason}','"private"')));
    raise exception 'extra fields';
  exception when invalid_parameter_value then null; end;
  assert public.journey_sync(a,1,'[]')->>'head'='1';
  begin
    perform public.journey_sync(a,2,'[]');
    raise exception 'skipped revision';
  exception when invalid_parameter_value then null; end;
  page := public.journey_sync(a,0,(select jsonb_agg(jsonb_set(op,'{id}',to_jsonb(gen_random_uuid()))) from generate_series(1,100)));
  assert jsonb_array_length(page->'changes')=100 and page->>'head'='101';
  assert public.journey_sync(a,100,'[]')#>>'{changes,0,revision}'='101';
  perform set_config('request.jwt.claim.sub',b::text,true);
  begin
    perform public.journey_sync(a,0,'[]');
    raise exception 'wrong account';
  exception when insufficient_privilege then null; end;
  assert public.journey_sync(b,0,'[]')->>'head'='0';
  begin
    perform public.journey_sync(b,0,'[{"id":"aaaaaaaa-0000-0000-0000-000000000002","kind":"undo","data":{"day":"2026-12-13","ref":"aaaaaaaa-0000-0000-0000-000000000001","at":456}}]');
    raise exception 'foreign undo';
  exception when invalid_parameter_value then null; end;
end $$;
reset role;
delete from auth.users where id = auth.uid();
do $$
begin
  assert not exists(select from journey.streams where owner=auth.uid());
  assert (select count(*) from journey.changes)=101;
  begin
    perform public.journey_sync(auth.uid(),0,'[]');
    raise exception 'deleted owner';
  exception when insufficient_privilege then null; end;
end $$;
delete from auth.users where id='aaaaaaaa-aaaa-aaaa-aaaa-000000001111';
do $$ begin assert not exists(select from journey.changes); end $$;
rollback;
