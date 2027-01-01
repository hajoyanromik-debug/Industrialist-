-- Run this once in Supabase: SQL Editor > New query > paste > Run. It is safe to run again.
-- The owner is romik.hajoyan@icloud.com. Only that account can change prices, pictures, numbers,
-- the banner and the gallery. The database enforces this, not the website.

create table if not exists public.gallery (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  title text not null check (char_length(title) between 1 and 60),
  author text check (char_length(author) <= 30),
  description text check (char_length(description) <= 200),
  data jsonb not null check (pg_column_size(data) < 200000),
  hidden boolean not null default false
);
alter table public.gallery enable row level security;
drop policy if exists "anyone can read the gallery" on public.gallery;
create policy "anyone can read the gallery" on public.gallery for select using (hidden = false);
drop policy if exists "anyone can add a factory" on public.gallery;
create policy "anyone can add a factory" on public.gallery for insert with check (hidden = false);
drop policy if exists "owner manages the gallery" on public.gallery;
create policy "owner manages the gallery" on public.gallery for all to authenticated
  using ((auth.jwt() ->> 'email') = 'romik.hajoyan@icloud.com')
  with check ((auth.jwt() ->> 'email') = 'romik.hajoyan@icloud.com');

create table if not exists public.overrides (
  key text primary key check (char_length(key) <= 80),
  value jsonb not null check (pg_column_size(value) < 150000),
  updated_at timestamptz not null default now()
);
alter table public.overrides enable row level security;
drop policy if exists "anyone can read overrides" on public.overrides;
create policy "anyone can read overrides" on public.overrides for select using (true);
drop policy if exists "owner writes overrides" on public.overrides;
create policy "owner writes overrides" on public.overrides for all to authenticated
  using ((auth.jwt() ->> 'email') = 'romik.hajoyan@icloud.com')
  with check ((auth.jwt() ->> 'email') = 'romik.hajoyan@icloud.com');

-- Let the website reach these tables (harmless if already allowed).
grant usage on schema public to anon, authenticated;
grant select, insert on public.gallery to anon;
grant select on public.overrides to anon;
grant select, insert, update, delete on public.gallery to authenticated;
grant select, insert, update, delete on public.overrides to authenticated;
