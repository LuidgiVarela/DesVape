-- Opt-in, member-only projections. No grants on the private schema.
create schema community;
revoke all on schema community from public, anon, authenticated, service_role;

create table community.members (
  user_id uuid primary key references auth.users on delete cascade,
  handle uuid unique not null default gen_random_uuid(),
  nickname text not null check (char_length(nickname) between 2 and 24
    and nickname ~ '^[A-Za-zÀ-ÖØ-öø-ÿ][A-Za-zÀ-ÖØ-öø-ÿ0-9 _-]+$'
    and nickname !~ '[0-9]{5}'),
  -- 96x96 raw RGBA only. No URLs, EXIF, arbitrary image decoders or storage paths.
  portrait bytea check (octet_length(portrait) = 36864),
  consent_at timestamptz not null default now(),
  consent_version smallint not null default 1
);
create table community.blocks (
  owner_id uuid not null references auth.users on delete cascade,
  target_id uuid not null references auth.users on delete cascade,
  primary key(owner_id,target_id), check(owner_id <> target_id)
);
create index community_reverse_blocks on community.blocks(target_id,owner_id);
create table community.reports (
  reporter_id uuid not null references auth.users on delete cascade,
  target_id uuid not null references auth.users on delete cascade,
  handle uuid not null,
  reason text not null check(reason in ('identity','content','minor','spam')),
  reported_at timestamptz not null default now(),
  primary key(reporter_id,handle), check(reporter_id <> target_id)
);
create index community_review on community.reports(target_id,reported_at);
create table community.suspensions (
  user_id uuid primary key references auth.users on delete cascade,
  suspended_at timestamptz not null default now()
);
create table community.throttle (
  user_id uuid not null references auth.users on delete cascade,
  action text not null, window_start timestamptz not null, hits integer not null,
  primary key(user_id,action)
);
alter table community.members enable row level security;
alter table community.blocks enable row level security;
alter table community.reports enable row level security;
alter table community.suspensions enable row level security;
alter table community.throttle enable row level security;
revoke all on all tables in schema community from public, anon, authenticated, service_role;

create function community.caller() returns uuid
language plpgsql stable set search_path = '' as $$
declare me uuid := gamification.current_owner();
begin
  if exists (select 1 from auth.users where id = me and is_anonymous) then
    raise exception 'account_required' using errcode = '42501';
  end if;
  return me;
end;
$$;

-- One bounded counter per account/action, serialized by the primary key.
create function community.limit_calls(me uuid, kind text, cap int, span interval)
returns void language plpgsql set search_path = '' as $$
declare stamp timestamptz := statement_timestamp();
begin
  insert into community.throttle as t values (me,kind,stamp,1)
  on conflict (user_id,action) do update set
    hits = case when t.window_start + span <= stamp then 1 else t.hits + 1 end,
    window_start = case when t.window_start + span <= stamp then stamp else t.window_start end
  where t.window_start + span <= stamp or t.hits < cap;
  if not found then raise exception 'community_rate_limit'; end if;
end;
$$;

create function community.visible(me uuid, other_id uuid) returns boolean
language sql stable set search_path = '' as $$
  select not exists (select from community.blocks
    where (owner_id = me and target_id = other_id)
       or (owner_id = other_id and target_id = me))
$$;

create function public.community_status() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := community.caller();
begin
  perform community.limit_calls(me,'status',45,interval '1 minute');
  if exists(select from community.suspensions where user_id=me) then
    return jsonb_build_object('joined',false,'suspended',true,'count',0);
  end if;
  -- Detect departures even when somebody else joined between two checks.
  return (select jsonb_build_object(
    'joined',coalesce(bool_or(user_id=me),false),'suspended',false,
    'week',date_trunc('week',statement_timestamp() at time zone 'UTC')::date,
    'roster',case when bool_or(user_id=me) then bit_xor(hashtextextended(handle::text,0))::text end,
    'count',count(*))
    from community.members where community.visible(me,user_id));
end;
$$;

create function public.community_join(p_nickname text, p_adult boolean, p_consent boolean, p_portrait text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare me uuid := community.caller();
begin
  if p_adult is not true or p_consent is not true then raise exception 'consent_required'; end if;
  if p_nickname is null or char_length(p_nickname)>24 or length(p_portrait) <> 49152 then
    raise exception 'invalid_profile';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(me::text, 1907));
  if exists(select from community.suspensions where user_id=me) then raise exception 'suspended'; end if;
  if exists(select from community.members where user_id=me) then return; end if;
  perform community.limit_calls(me,'join',4,interval '1 hour');
  insert into community.members(user_id,nickname,portrait)
    values(me,btrim(p_nickname),decode(p_portrait,'base64'));
end;
$$;

create function public.community_leave() returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := gamification.current_owner();
begin
  perform pg_advisory_xact_lock(hashtextextended(me::text, 1907));
  delete from community.members where user_id=me;
end;
$$;

-- Accessible only to the database owner through the administrative SQL console.
create function community.suspend(p_user uuid) returns void
language plpgsql set search_path = '' as $$
begin
  perform pg_advisory_xact_lock(hashtextextended(p_user::text, 1907));
  insert into community.suspensions(user_id) values(p_user) on conflict do nothing;
  delete from community.members where user_id=p_user;
end;
$$;

create function community.target(me uuid, p_handle uuid) returns uuid
language plpgsql stable set search_path = '' as $$
declare target uuid;
begin
  select m.user_id into target from community.members m
    where m.handle=p_handle and community.visible(me,m.user_id)
      and exists(select from community.members where user_id=me);
  if target is null then raise exception 'member_unavailable'; end if;
  return target;
end;
$$;

create function public.community_profile(p_handle uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := community.caller(); target uuid;
begin
  perform community.limit_calls(me,'profile',40,interval '1 minute');
  target := community.target(me,p_handle);
  return (select jsonb_build_object('nickname',m.nickname,
    'portrait',replace(encode(m.portrait,'base64'),chr(10),''),
    'equipment',coalesce((select jsonb_object_agg(category,item_id)
      from gamification.equipped where user_id=target),'{}'::jsonb))
    from community.members m where m.user_id=target and m.handle=p_handle
      and community.visible(me,target) and exists(select from community.members where user_id=me));
end;
$$;

create function public.community_report(p_handle uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := community.caller(); target uuid := community.target(me,p_handle);
begin
  if target=me then raise exception 'invalid_target'; end if;
  perform community.limit_calls(me,'report',10,interval '1 day');
  insert into community.reports(reporter_id,target_id,handle,reason)
    values(me,target,p_handle,p_reason) on conflict do nothing;
end;
$$;

create function public.community_block(p_handle uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := community.caller(); target uuid := community.target(me,p_handle);
begin
  if target=me then raise exception 'invalid_target'; end if;
  perform community.limit_calls(me,'block',60,interval '1 hour');
  insert into community.blocks values(me,target) on conflict do nothing;
end;
$$;

-- The combo bonus is already in the second receipt. Ignore all other sources.
create index community_rewards on gamification.transactions(utc_day,user_id)
  where operation='reward' and delta>0;

create function public.community_ranking(
  p_weekly boolean, p_limit int default 20, p_after_xp bigint default null, p_after_handle uuid default null
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  me uuid := community.caller();
  today date := (statement_timestamp() at time zone 'UTC')::date;
  monday date := date_trunc('week',today::timestamp)::date;
begin
  if p_weekly is null or p_limit is null or p_limit not between 1 and 50
      or (p_after_xp is null) <> (p_after_handle is null) or p_after_xp < 0 then
    raise exception 'invalid_page';
  end if;
  if not exists(select from community.members where user_id=me) then raise exception 'join_required'; end if;
  perform community.limit_calls(me,'ranking',30,interval '1 minute');
  return (
    with participants as materialized (
      select user_id,handle,nickname from community.members where community.visible(me,user_id)
        and exists(select from community.members where user_id=me)
    ), earned as (
      select t.user_id,sum(t.delta) xp
      from gamification.transactions t
      join participants m on m.user_id=t.user_id
      join gamification.daily_progress d on d.user_id=t.user_id and d.utc_day=t.utc_day
        and d.mission=t.arguments->>'mission'
      where t.operation='reward' and t.delta>0
        and t.utc_day between (case when p_weekly then monday else '-infinity'::date end) and today
        and t.arguments=jsonb_build_object('day',to_char(t.utc_day,'YYYY-MM-DD'),
          'mission',d.mission,'game',t.arguments->>'game')
        and ((d.mission='pause_completed' and t.arguments->>'game' is null)
          or (d.mission='puzzle_completed' and t.arguments->>'game' in ('paths','shapes','garden','details')))
      group by t.user_id
    ), scores as (
      select handle,nickname,m.user_id=me as mine,coalesce(xp,0) xp
        from participants m left join earned using(user_id)
    ), ranked as materialized (
      select *,rank() over(order by xp desc) as position from scores
    ), page as (
      select * from ranked where p_after_xp is null or xp < p_after_xp
         or (xp = p_after_xp and handle > p_after_handle)
      order by xp desc,handle limit p_limit+1
    )
    select jsonb_build_object('count',(select count(*) from ranked),
      'week',monday, 'me',(select to_jsonb(r) from ranked r where mine),
      'more',(select count(*)>p_limit from page),
      'rows',coalesce((select jsonb_agg(to_jsonb(r) order by xp desc,handle)
        from (select * from page order by xp desc,handle limit p_limit) r),'[]'::jsonb))
  );
end;
$$;

revoke all on all functions in schema community from public, anon, authenticated, service_role;
revoke all on function
  public.community_status(), public.community_join(text,boolean,boolean,text),
  public.community_leave(), public.community_profile(uuid), public.community_block(uuid),
  public.community_report(uuid,text), public.community_ranking(boolean,int,bigint,uuid)
  from public, anon, authenticated, service_role;
grant execute on function
  public.community_status(), public.community_join(text,boolean,boolean,text),
  public.community_leave(), public.community_profile(uuid), public.community_block(uuid),
  public.community_report(uuid,text), public.community_ranking(boolean,int,bigint,uuid)
  to authenticated;
