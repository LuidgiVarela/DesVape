begin;
select 'gamification_test_sandbox'::regnamespace;
set local plpgsql.check_asserts = on;
insert into auth.users(id,email_confirmed_at) values
 ('00000000-0000-4000-8000-000000000011',now()),
 ('00000000-0000-4000-8000-000000000012',now());
insert into public.profiles(id) values ('00000000-0000-4000-8000-000000000011');
insert into storage.objects values ('avatars'), ('unrelated');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-4000-8000-000000000011';
do $$
begin
  perform public.gamification_sync();
  perform public.journey_sync(auth.uid(),0,'[]');
  perform public.community_status();
  assert (select count(*) from public.profiles)=1;
  assert (select count(*) from storage.objects)=2;
end;
$$;
reset role;
delete from auth.sessions where user_id=auth.uid();
set local role authenticated;
do $$
declare sid text;
begin
  foreach sid in array array[auth.uid()::text,'','00000000-0000-4000-8000-000000000012'] loop
    perform set_config('test.session_id',sid,true);
    begin
      perform public.gamification_sync(); raise exception 'wallet exposed';
    exception when insufficient_privilege then null; end;
    begin
      perform public.journey_sync(auth.uid(),0,'[]'); raise exception 'journal exposed';
    exception when insufficient_privilege then null; end;
    begin
      perform public.community_status(); raise exception 'community exposed';
    exception when insufficient_privilege then null; end;
    assert not exists (select from public.profiles);
    assert (select array_agg(bucket_id) from storage.objects)=array['unrelated'];
  end loop;
end;
$$;
rollback;
