-- AL-MARINA DATES billing: Complete Supabase Database Setup & Permissions
-- Run this in your Supabase Dashboard: SQL Editor -> New query -> Paste and click "Run".

-- 1. Grant schema usage
grant usage on schema public to postgres, anon, authenticated, service_role;

-- 2. Profiles table
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  role text not null default 'staff' check (role in ('owner','staff')),
  code text unique not null
);

create sequence if not exists public.staff_seq;

-- 3. Automatic profile creation trigger on signup
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, role, code)
  values (
    new.id,
    case when lower(coalesce(new.email, '')) = 'arorahardik2005@gmail.com' then 'owner' else 'staff' end,
    case when lower(coalesce(new.email, '')) = 'arorahardik2005@gmail.com' then 'OW' else 'S' || lpad(nextval('public.staff_seq')::text, 2, '0') end
  )
  on conflict (id) do update set
    role = case when lower(coalesce(new.email, '')) = 'arorahardik2005@gmail.com' then 'owner' else public.profiles.role end;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- 4. Helper function to check if current user is owner
create or replace function public.is_owner() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'owner')
$$;

-- 5. Updated_at touch trigger
create or replace function public.touch() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;

-- 6. Items table
create table if not exists public.items (
  id text primary key,
  name text not null,
  packs jsonb not null default '[]',
  deleted boolean not null default false,
  updated_at timestamptz not null default now()
);

-- 7. Bills table
create table if not exists public.bills (
  id text primary key,
  no text unique not null,
  ts timestamptz not null,
  cust text,
  phone text,
  lines jsonb not null,
  total numeric not null,
  created_by uuid not null default auth.uid() references auth.users,
  deleted boolean not null default false,
  updated_at timestamptz not null default now()
);

-- 8. Shop table
create table if not exists public.shop (
  id int primary key default 1 check (id = 1),
  addr text, phone text, note text,
  updated_at timestamptz not null default now()
);
insert into public.shop (id, addr, phone, note) 
values (1, '', '', 'Thank you for shopping with us.')
on conflict (id) do nothing;

-- 9. Indexes & Triggers
create index if not exists idx_items_updated_at on public.items (updated_at);
create index if not exists idx_bills_updated_at on public.bills (updated_at);

drop trigger if exists t_items on public.items;
create trigger t_items before insert or update on public.items for each row execute function public.touch();

drop trigger if exists t_bills on public.bills;
create trigger t_bills before insert or update on public.bills for each row execute function public.touch();

drop trigger if exists t_shop on public.shop;
create trigger t_shop before insert or update on public.shop for each row execute function public.touch();

-- 10. Enable Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.items enable row level security;
alter table public.bills enable row level security;
alter table public.shop enable row level security;

-- 11. Policies
-- Profiles: Users can read their own or owner can read all
drop policy if exists profiles_read on public.profiles;
create policy profiles_read on public.profiles for select to authenticated using (id = auth.uid() or public.is_owner());

-- Items: Any authenticated user can read; Owner can insert/update
drop policy if exists items_read on public.items;
create policy items_read on public.items for select to authenticated using (true);

drop policy if exists items_write on public.items;
create policy items_write on public.items for all to authenticated using (public.is_owner()) with check (public.is_owner());

-- Shop: Any authenticated user can read; Owner can update
drop policy if exists shop_read on public.shop;
create policy shop_read on public.shop for select to authenticated using (true);

drop policy if exists shop_write on public.shop;
create policy shop_write on public.shop for all to authenticated using (public.is_owner()) with check (public.is_owner());

-- Bills: Users can read their own or owner can read all; Users can insert their own bills; Owner can update
drop policy if exists bills_read on public.bills;
create policy bills_read on public.bills for select to authenticated using (public.is_owner() or created_by = auth.uid());

drop policy if exists bills_insert on public.bills;
create policy bills_insert on public.bills for insert to authenticated with check (created_by = auth.uid());

drop policy if exists bills_update on public.bills;
create policy bills_update on public.bills for update to authenticated using (public.is_owner()) with check (public.is_owner());

-- 12. Least privilege grants. Staff cannot write profiles, so nobody can make themselves owner.
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
revoke all on all routines in schema public from anon, authenticated;
grant usage on schema public to authenticated;
grant select on public.profiles to authenticated;
grant select, insert, update, delete on public.items to authenticated;
grant select, insert, update, delete on public.shop to authenticated;
grant select, insert, update on public.bills to authenticated;
grant execute on function public.is_owner() to authenticated;

alter table public.items add column if not exists photo text;

alter table public.items add column if not exists ctn jsonb;
alter table public.bills add column if not exists lab numeric not null default 0;
