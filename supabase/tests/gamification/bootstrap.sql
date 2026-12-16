-- Only for a fresh disposable PostgreSQL instance, without Supabase.
create schema gamification_test_sandbox;
create role anon nologin;
create role authenticated nologin;
create role service_role nologin bypassrls;
create schema auth;
create table auth.users(id uuid primary key, is_anonymous boolean default false, email_confirmed_at timestamptz);
create table public.profiles(id uuid primary key references auth.users on delete cascade, display_name text);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
grant usage on schema auth to authenticated, anon;
create table auth.sessions(id uuid primary key, user_id uuid references auth.users on delete cascade, not_after timestamptz);
create function auth.jwt() returns jsonb language sql stable as $$
  select jsonb_build_object('session_id',coalesce(current_setting('test.session_id',true),auth.uid()::text))
$$;
create function auth.mock_session() returns trigger language plpgsql as $$
begin
  insert into auth.sessions(id,user_id) values(new.id,new.id);
  return new;
end;
$$;
create trigger mock_session after insert on auth.users for each row execute function auth.mock_session();
create schema storage;
create table storage.objects(bucket_id text, name text);
create function storage.allow_only_operation(expected text) returns boolean
language sql stable as $$
  select current_setting('storage.operation', true) = expected
$$;
grant usage on schema storage to authenticated;
grant select on storage.objects, public.profiles to authenticated;
alter table storage.objects enable row level security;
alter table public.profiles enable row level security;
create policy mock_storage on storage.objects for select to authenticated using (true);
create policy mock_profile on public.profiles for select to authenticated using (auth.uid()=id);
-- Simulate permissive API defaults to exercise explicit revokes.
alter default privileges in schema public grant execute on functions to anon, authenticated, service_role;
alter default privileges grant all on tables to anon, authenticated;
