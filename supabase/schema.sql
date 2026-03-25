create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  email text unique,
  created_at timestamptz not null default now()
);

create table if not exists public.inventory_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  quantity integer not null default 0 check (quantity >= 0),
  category text not null,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists inventory_items_owner_id_idx
  on public.inventory_items (owner_id);

create index if not exists inventory_items_category_idx
  on public.inventory_items (category);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    new.email
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_inventory_items_updated_at on public.inventory_items;

create trigger set_inventory_items_updated_at
before update on public.inventory_items
for each row execute procedure public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.inventory_items enable row level security;

drop policy if exists "Profiles can view own profile" on public.profiles;
create policy "Profiles can view own profile"
on public.profiles
for select
using (auth.uid() = id);

drop policy if exists "Profiles can update own profile" on public.profiles;
create policy "Profiles can update own profile"
on public.profiles
for update
using (auth.uid() = id);

drop policy if exists "Profiles can insert own profile" on public.profiles;
create policy "Profiles can insert own profile"
on public.profiles
for insert
with check (auth.uid() = id);

drop policy if exists "Users can read own inventory items" on public.inventory_items;
create policy "Users can read own inventory items"
on public.inventory_items
for select
using (auth.uid() = owner_id);

drop policy if exists "Users can insert own inventory items" on public.inventory_items;
create policy "Users can insert own inventory items"
on public.inventory_items
for insert
with check (auth.uid() = owner_id);

drop policy if exists "Users can update own inventory items" on public.inventory_items;
create policy "Users can update own inventory items"
on public.inventory_items
for update
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

drop policy if exists "Users can delete own inventory items" on public.inventory_items;
create policy "Users can delete own inventory items"
on public.inventory_items
for delete
using (auth.uid() = owner_id);
