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
-- Simulate permissive API defaults to exercise explicit revokes.
alter default privileges in schema public grant execute on functions to anon, authenticated, service_role;
alter default privileges grant all on tables to anon, authenticated;
