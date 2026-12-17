begin;

alter table community.members
  add column rules_version integer,
  add column rules_accepted_at timestamptz,
  add constraint community_rules_acceptance_complete check (
    (rules_version is null and rules_accepted_at is null)
    or (rules_version is not null and rules_version > 0 and rules_accepted_at is not null)
  );

create function community.current_rules_version() returns integer
language sql immutable set search_path = '' as $$
  select 1
$$;

-- Status and enrollment must remain available to members awaiting acceptance.
create function community.confirmed_account() returns uuid
language plpgsql stable set search_path = '' as $$
declare me uuid := gamification.current_owner();
begin
  if exists (select from auth.users where id = me and (is_anonymous or email_confirmed_at is null)) then
    raise exception 'account_required' using errcode = '42501';
  end if;
  return me;
end;
$$;

create or replace function community.caller() returns uuid
language plpgsql stable set search_path = '' as $$
declare me uuid := community.confirmed_account();
begin
  if exists (select from community.members where user_id = me
      and rules_version is distinct from community.current_rules_version()) then
    raise exception 'rules_required';
  end if;
  return me;
end;
$$;

create or replace function community.visible(me uuid, other_id uuid) returns boolean
language sql stable set search_path = '' as $$
  select exists (select from community.members
    where user_id = other_id and rules_version = community.current_rules_version())
  and not exists (select from community.blocks
    where (owner_id = me and target_id = other_id)
       or (owner_id = other_id and target_id = me))
$$;

create or replace function public.community_status() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := community.confirmed_account();
  membership community.members%rowtype;
begin
  perform community.limit_calls(me,'status',45,interval '1 minute');
  if exists (select from community.suspensions where user_id = me) then
    return jsonb_build_object('joined',false,'suspended',true,'rules_required',false,'count',0);
  end if;
  select * into membership from community.members where user_id = me;
  return (select jsonb_build_object(
    'joined',membership.user_id is not null,
    'suspended',false,
    'rules_required',membership.user_id is not null
      and membership.rules_version is distinct from community.current_rules_version(),
    'week',date_trunc('week',statement_timestamp() at time zone 'UTC')::date,
    'roster',case when bool_or(m.user_id = me) then bit_xor(hashtextextended(m.handle::text || ':' ||
      community.display_name(m.share_profile_name,m.handle,p.display_name),0))::text end,
    'count',count(*))
    from community.members m left join public.profiles p on p.id = m.user_id
    where community.visible(me,m.user_id));
end;
$$;

drop function public.community_join(boolean,boolean,boolean,text);
create function public.community_join(
  p_share_name boolean, p_adult boolean, p_consent boolean,
  p_rules_accepted boolean, p_rules_version integer, p_portrait text default null
) returns void language plpgsql security definer set search_path = '' as $$
declare me uuid := community.confirmed_account();
begin
  if p_adult is not true or p_consent is not true then raise exception 'consent_required'; end if;
  if p_rules_accepted is not true then raise exception 'rules_required'; end if;
  if p_rules_version is distinct from community.current_rules_version() then
    raise exception 'invalid_rules_version';
  end if;
  if p_share_name is null or length(p_portrait) <> 49152 then
    raise exception 'invalid_profile';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(me::text, 1907));
  if exists (select from community.suspensions where user_id = me) then raise exception 'suspended'; end if;

  -- Keep the original sharing consent and profile, including the approved photo.
  update community.members
    set rules_version = p_rules_version, rules_accepted_at = statement_timestamp()
    where user_id = me and rules_version is distinct from p_rules_version;
  if found or exists (select from community.members where user_id = me) then return; end if;

  perform community.limit_calls(me,'join',4,interval '1 hour');
  if p_share_name and not exists (
    select from public.profiles p where p.id = me and community.safe_name(p.display_name) is not null
  ) then raise exception 'invalid_display_name'; end if;
  insert into community.members(user_id,share_profile_name,portrait,rules_version,rules_accepted_at)
    values(me,p_share_name,decode(p_portrait,'base64'),p_rules_version,statement_timestamp());
end;
$$;

revoke all on function community.current_rules_version(), community.confirmed_account()
  from public, anon, authenticated, service_role;
revoke all on function public.community_join(boolean,boolean,boolean,boolean,integer,text)
  from public, anon, authenticated, service_role;
grant execute on function public.community_join(boolean,boolean,boolean,boolean,integer,text)
  to authenticated;

commit;
