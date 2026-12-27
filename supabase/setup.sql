-- Kuppaayam store: run this once in Supabase -> SQL Editor -> New query -> Run.
-- It creates the products table, the admins list, the image bucket and the security rules.

-- 1. Who is allowed to edit the store (add your admin email at the bottom of this file)
create table if not exists public.admins (
  email text primary key
);
alter table public.admins enable row level security;
drop policy if exists "admins read self" on public.admins;
create policy "admins read self" on public.admins
  for select to authenticated using (email = auth.jwt() ->> 'email');

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where email = auth.jwt() ->> 'email');
$$;

-- 2. Products
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null default 'Shirts',
  price integer not null check (price >= 0),
  compare_price integer check (compare_price >= 0),
  tag text,
  description text,
  fabric text,
  fit text,
  colors jsonb not null default '[]'::jsonb,   -- [{ "name": "Brick Red", "hex": "#9f1521", "img": "https://..." }]
  sizes jsonb not null default '{}'::jsonb,    -- { "S": 4, "M": null }  null = quantity not tracked, 0 = sold out
  scale real not null default 1,               -- size of the shirt on the rail (0.7 to 1.3)
  on_rail boolean not null default true,
  active boolean not null default true,
  sort integer not null default 100,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.products enable row level security;

drop policy if exists "public reads active products" on public.products;
create policy "public reads active products" on public.products
  for select using (active = true or public.is_admin());

drop policy if exists "admins manage products" on public.products;
create policy "admins manage products" on public.products
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Make the tables reachable through the API (needed when automatic API access is off)
grant usage on schema public to anon, authenticated;
grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;
grant select on public.admins to authenticated;
grant execute on function public.is_admin() to anon, authenticated;

-- 3. Image storage (public to read, only admins can upload or delete)
insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do update set public = true;

drop policy if exists "public reads product images" on storage.objects;
create policy "public reads product images" on storage.objects
  for select using (bucket_id = 'product-images');

drop policy if exists "admins upload product images" on storage.objects;
create policy "admins upload product images" on storage.objects
  for insert to authenticated with check (bucket_id = 'product-images' and public.is_admin());

drop policy if exists "admins change product images" on storage.objects;
create policy "admins change product images" on storage.objects
  for update to authenticated using (bucket_id = 'product-images' and public.is_admin());

drop policy if exists "admins delete product images" on storage.objects;
create policy "admins delete product images" on storage.objects
  for delete to authenticated using (bucket_id = 'product-images' and public.is_admin());

-- 4. Your admin login: change the email below to the shop owner's email, then run.
--    Then create the same user in Authentication -> Users -> Add user (with a password).
insert into public.admins (email) values ('owner@kuppayam.com') on conflict do nothing;
