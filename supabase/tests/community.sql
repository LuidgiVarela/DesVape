-- Disposable DB only. Run after the gamification bootstrap + migrations.
begin;
select 'gamification_test_sandbox'::regnamespace;
set local plpgsql.check_asserts = on;
do $$
declare
  existing uuid := gen_random_uuid();
  newcomer uuid := gen_random_uuid();
  original community.members%rowtype;
  updated community.members%rowtype;
begin
  insert into auth.users(id,email_confirmed_at) values (existing,now()),(newcomer,now());
  insert into public.profiles(id,display_name) values (existing,'Luz'),(newcomer,'Sol');
  -- Legacy rows have sharing consent and may already have an approved photo.
  insert into community.members(user_id,share_profile_name,portrait,portrait_approved)
    values(existing,true,decode(repeat('A',49152),'base64'),true)
    returning * into original;
  assert original.rules_version is null and original.rules_accepted_at is null;
  assert to_regprocedure('public.community_join(boolean,boolean,boolean,text)') is null;
  assert not has_function_privilege('anon','public.community_join(boolean,boolean,boolean,boolean,integer,text)','execute');
  set local role authenticated;
  perform set_config('request.jwt.claim.sub',existing::text,true);
  assert public.community_status() @> '{"joined":true,"rules_required":true,"count":0}';
  begin
    perform public.community_ranking(true); raise exception 'legacy ranking';
  exception when raise_exception then assert sqlerrm='rules_required'; end;
  begin
    perform public.community_join(false,true,true,false,1); raise exception 'legacy rules bypass';
  exception when raise_exception then assert sqlerrm='rules_required'; end;
  perform set_config('request.jwt.claim.sub',newcomer::text,true);
  begin
    perform public.community_join(false,true,true,null,1); raise exception 'missing acceptance';
  exception when raise_exception then assert sqlerrm='rules_required'; end;
  begin
    perform public.community_join(false,true,true,true,0); raise exception 'outdated rules';
  exception when raise_exception then assert sqlerrm='invalid_rules_version'; end;
  perform public.community_join(false,true,true,true,1);
  assert public.community_status() @> '{"joined":true,"rules_required":false,"count":1}';
  begin
    perform public.community_profile(original.handle); raise exception 'legacy visible';
  exception when raise_exception then assert sqlerrm='member_unavailable'; end;
  perform set_config('request.jwt.claim.sub',existing::text,true);
  perform public.community_join(false,true,true,true,1);
  perform public.community_join(false,true,true,true,1);
  assert public.community_status() @> '{"joined":true,"rules_required":false,"count":2}';
  reset role;
  select * into updated from community.members where user_id=existing;
  assert updated.rules_version=1 and updated.rules_accepted_at is not null;
  assert updated.handle=original.handle and updated.share_profile_name=original.share_profile_name
    and updated.portrait=original.portrait and updated.portrait_approved=original.portrait_approved
    and updated.consent_version=original.consent_version and updated.consent_at=original.consent_at;
  delete from auth.users where id in (existing,newcomer);
end;
$$;

do $$
declare
  a uuid := gen_random_uuid(); b uuid := gen_random_uuid(); c uuid := gen_random_uuid();
  day date := (statement_timestamp() at time zone 'UTC')::date;
  old date := date_trunc('week',day::timestamp)::date - 1;
  h uuid; h2 uuid; uid uuid; page jsonb; next_page jsonb; entry jsonb;
  req uuid; receipt jsonb;
begin
  insert into auth.users(id,email_confirmed_at) values (a,now()),(b,now()),(c,now());
  insert into public.profiles(id,display_name) values (a,'Ári Silva'),(b,'Bia'),(c,'Cris');
  update auth.users set is_anonymous=true where id=c;
  perform set_config('request.jwt.claim.sub',c::text,true);
  begin
    perform public.community_join(false,true,true,true,1); raise exception 'anonymous auth';
  exception when insufficient_privilege then null; end;
  update auth.users set is_anonymous=false where id=c;
  perform set_config('request.jwt.claim.sub','',true);
  assert not has_function_privilege('anon','public.community_status()','execute');
  assert not has_function_privilege('authenticated','community.suspend(uuid)','execute');
  assert not has_function_privilege('authenticated','community.review_portrait(uuid,boolean)','execute');
  assert not has_schema_privilege('authenticated','community','usage');
  assert not exists(select from pg_class where relnamespace='community'::regnamespace
    and relkind='r' and not relrowsecurity);
  set local role authenticated;
  begin
    perform public.community_status(); raise exception 'missing auth';
  exception when insufficient_privilege then null; end;
  perform set_config('request.jwt.claim.sub',a::text,true);
  assert public.community_status() @> '{"joined":false,"count":0}';
  begin
    perform public.community_ranking(true); raise exception 'nonmember ranking';
  exception when raise_exception then assert sqlerrm='join_required'; end;
  begin
    perform public.community_join(false,false,true,true,1); raise exception 'minor';
  exception when raise_exception then assert sqlerrm='consent_required'; end;
  begin
    perform public.community_join(false,true,null,true,1); raise exception 'no consent';
  exception when raise_exception then assert sqlerrm='consent_required'; end;
  begin
    perform public.community_join(false,true,true,true,1,'url'); raise exception 'unsafe image';
  exception when raise_exception then assert sqlerrm='invalid_profile'; end;
  foreach entry in array array['"https://site.com"'::jsonb,'"P0RN"'::jsonb,'"PØRN"'::jsonb,'"P Ó R N"'::jsonb,
    '"ＦＵＣＫ"'::jsonb,'"P​uta"'::jsonb,'"N-a-z-i-s"'::jsonb,'"F U C K"'::jsonb] loop
    reset role;
    update public.profiles set display_name=entry#>>'{}' where id=a;
    set local role authenticated;
    begin
      perform public.community_join(true,true,true,true,1); raise exception 'unsafe display name';
    exception when raise_exception then assert sqlerrm='invalid_display_name'; end;
  end loop;
  reset role;
  update public.profiles set display_name='Ári Silva' where id=a;
  set local role authenticated;
  foreach uid in array array[a,b,c] loop
    perform set_config('request.jwt.claim.sub',uid::text,true);
    perform public.community_join(uid<>c,
      true,true,true,1,case when uid=b then repeat('A',49152) end);
    if uid=c then continue; end if;
    req := gen_random_uuid();
    receipt := public.gamification_reward(req,day,'puzzle_completed','paths');
    perform public.gamification_reward(req,day,'puzzle_completed','paths');
    perform public.gamification_reward(gen_random_uuid(),day,'pause_completed');
  end loop;
  reset role;
  select handle into h from community.members where user_id=b;
  select handle into h2 from community.members where user_id=a;
  -- Last Sunday, plus non-activity credits, must not affect the current week.
  insert into gamification.daily_progress values(a,old,'pause_completed',1,5);
  insert into gamification.transactions(user_id,request_id,revision,operation,arguments,delta,balance_after,occurred_at)
    values(a,gen_random_uuid(),3,'reward',jsonb_build_object('day',to_char(old,'YYYY-MM-DD'),
      'mission','pause_completed','game',null),5,20,old::timestamp at time zone 'UTC'),
      (a,gen_random_uuid(),4,'reward','{"mission":"admin"}',100,120,now()),
      (a,gen_random_uuid(),5,'reward','{"mission":"test"}',10,130,now());
  update gamification.wallets set revision=5,balance=130 where user_id=a;
  set local role authenticated;
  perform set_config('request.jwt.claim.sub',a::text,true);
  perform public.gamification_purchase(gen_random_uuid(),'pink_beanie',30);
  perform public.gamification_equip(gen_random_uuid(),'head','pink_beanie');
  page := public.community_ranking(true,1);
  assert public.community_status()->>'roster' is not null;
  assert public.community_status()->>'week'=page->>'week';
  assert page @> '{"count":3,"more":true,"me":{"position":1,"xp":15,"mine":true}}';
  assert page->>'week'=to_char(old+1,'YYYY-MM-DD');
  assert position(a::text in page::text)=0 and position(b::text in page::text)=0;
  entry := page->'rows'->0;
  next_page := public.community_ranking(true,2,15,(entry->>'handle')::uuid);
  assert next_page->'rows'->0->>'handle' <> entry->>'handle';
  assert next_page @> '{"more":false,"rows":[{"position":1,"xp":15},{"position":3,"xp":0}]}';
  assert public.community_ranking(false) @> '{"me":{"xp":20}}';
  assert public.community_profile(h2)='{"nickname":"Ári Silva","portrait":null,"equipment":{"head":"pink_beanie"}}'::jsonb;
  assert public.community_profile(h)->>'portrait' is null;
  begin
    perform public.community_report(h,'photo'); raise exception 'unexposed photo';
  exception when raise_exception then assert sqlerrm='invalid_reason'; end;
  reset role;
  perform community.review_portrait(h,true);
  update public.profiles set display_name='P 0 R N' where id=a;
  set local role authenticated;
  assert length(public.community_profile(h)->>'portrait')=49152;
  assert public.community_profile(h2)->>'nickname' like 'Pinguim %';
  assert public.community_ranking(false)->'me'->>'nickname' like 'Pinguim %';
  begin
    perform public.community_ranking(false,51); raise exception 'unbounded';
  exception when raise_exception then assert sqlerrm='invalid_page'; end;
  begin
    perform public.community_block(h2); raise exception 'self';
  exception when raise_exception then assert sqlerrm='invalid_target'; end;
  perform public.community_report(h,'minor');
  perform public.community_report(h,'photo');
  perform public.community_report(h,'name');
  for i in 1..3 loop perform public.community_report(h,'name'); end loop;
  begin
    perform public.community_report(h,'spam'); raise exception 'report spam';
  exception when raise_exception then assert sqlerrm='community_rate_limit'; end;
  perform public.community_block(h);
  assert public.community_ranking(true)->>'count'='2';
  perform set_config('request.jwt.claim.sub',b::text,true);
  assert public.community_ranking(false)->>'count'='2';
  begin
    perform public.community_profile(h2); raise exception 'reverse block';
  exception when raise_exception then assert sqlerrm='member_unavailable'; end;
  reset role;
  assert (select count(*) from community.reports where target_id=b)=3;
  perform community.suspend(b);
  set local role authenticated;
  assert public.community_status() @> '{"joined":false,"suspended":true}';
  assert public.gamification_sync() @> '{"balance":15}';
  begin
    perform public.community_join(true,true,true,true,1); raise exception 'banned';
  exception when raise_exception then assert sqlerrm='suspended'; end;
  perform set_config('request.jwt.claim.sub',a::text,true);
  perform public.community_leave();
  perform public.community_leave();
  perform set_config('request.jwt.claim.sub',c::text,true);
  begin
    perform public.community_profile(h2); raise exception 'left';
  exception when raise_exception then assert sqlerrm='member_unavailable'; end;
  perform set_config('request.jwt.claim.sub',a::text,true);
  for i in 1..3 loop
    perform public.community_join(false,true,true,true,1);
    assert public.community_ranking(false)->'me'->>'handle'<>h2::text;
    perform public.community_leave();
  end loop;
  begin
    perform public.community_join(false,true,true,true,1); raise exception 'no throttle';
  exception when raise_exception then assert sqlerrm='community_rate_limit'; end;
  reset role;
  delete from auth.users where id in (a,b,c);
  assert not exists(select from community.members);
  assert not exists(select from community.blocks);
  assert not exists(select from community.suspensions);
  assert not exists(select from community.reports);
  assert not exists(select from community.throttle);
end;
$$;
rollback;
