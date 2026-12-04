-- Run once in Supabase SQL Editor before using the new version (adds the photo column).
alter table public.items add column if not exists photo text;
