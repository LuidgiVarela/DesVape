-- A signed JWT can outlive the Auth session revoked by logout.
create function gamification.session_active() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from auth.sessions s
    where s.user_id = auth.uid()
      and s.id = nullif(auth.jwt()->>'session_id', '')::uuid
      and (s.not_after is null or s.not_after > statement_timestamp())
  )
$$;
revoke all on function gamification.session_active() from public, anon, service_role;
grant execute on function gamification.session_active() to authenticated;

create or replace function gamification.current_owner() returns uuid
language plpgsql stable security invoker set search_path = '' as $$
begin
  if not gamification.session_active() then
    raise sqlstate '42501' using message = 'account_required';
  end if;
  return auth.uid();
end;
$$;

-- Keep the journal implementation and its transaction in the private schema.
alter function public.journey_sync(uuid,bigint,jsonb) set schema journey;
revoke all on function journey.journey_sync(uuid,bigint,jsonb)
  from public, anon, authenticated, service_role;
create function public.journey_sync(p_owner uuid, p_after bigint, p_changes jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
begin
  perform gamification.current_owner();
  return journey.journey_sync(p_owner, p_after, p_changes);
end;
$$;
revoke all on function public.journey_sync(uuid,bigint,jsonb) from public, anon, service_role;
grant execute on function public.journey_sync(uuid,bigint,jsonb) to authenticated;

-- Restrictive policies preserve the existing owner checks and unrelated buckets.
create policy "profile requires active session" on public.profiles
  as restrictive for all to authenticated
  using ((select gamification.session_active()))
  with check ((select gamification.session_active()));
create policy "avatar requires active session" on storage.objects
  as restrictive for all to authenticated
  using (bucket_id <> 'avatars' or (select gamification.session_active()))
  with check (bucket_id <> 'avatars' or (select gamification.session_active()));
