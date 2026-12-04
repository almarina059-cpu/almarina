-- Run once in Supabase SQL Editor before using this version.
alter table public.items add column if not exists ctn jsonb;
alter table public.bills add column if not exists lab numeric not null default 0;
