-- Run once in Supabase SQL Editor on your existing project. Safe to run again.
-- 1. Remove the policies that let any logged in user edit their own profile (and so make themselves owner).
drop policy if exists profiles_insert on public.profiles;
drop policy if exists profiles_update on public.profiles;
-- 2. Replace the broad grants with only what the app needs.
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke all on sequences from anon, authenticated;
alter default privileges in schema public revoke all on routines from anon, authenticated;
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
revoke all on all routines in schema public from anon, authenticated;
grant usage on schema public to authenticated;
grant select on public.profiles to authenticated;
grant select, insert, update, delete on public.items to authenticated;
grant select, insert, update, delete on public.shop to authenticated;
grant select, insert, update on public.bills to authenticated;
grant execute on function public.is_owner() to authenticated;
