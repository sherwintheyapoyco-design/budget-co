-- BudgetCo foundation: one profile per person, readable and changeable only by
-- that person. Every later personal table follows the same pattern.
-- Rule: never edit this file once it is applied; add a new numbered migration.

-- Keeps updated_at and version honest on every change.
create or replace function public.touch_row()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  new.version := old.version + 1;
  return new;
end;
$$;

create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  display_name text check (char_length(display_name) <= 60),
  language     text not null default 'en' check (language in ('en', 'fil', 'taglish')),
  coach_style  text not null default 'friendly' check (coach_style in ('barkada', 'friendly', 'serious')),
  plan         text not null default 'free' check (plan in ('free', 'plus')),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  deleted_at   timestamptz,
  version      integer not null default 1
);

comment on table public.profiles is
  'One row per person. Only that person can read or change it (RLS). plan is set by the server only.';

create trigger profiles_touch
  before update on public.profiles
  for each row execute function public.touch_row();

-- A profile is made for every new sign-in account, so the app never has to insert one.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id) on conflict (id) do nothing;
  return new;
end;
$$;

revoke all on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Row Level Security: on, so no policy means no access.
alter table public.profiles enable row level security;

-- Signed-out visitors get nothing at all.
revoke all on public.profiles from anon;

-- Signed-in people may read their own row and change only these columns of it.
revoke all on public.profiles from authenticated;
grant select on public.profiles to authenticated;
grant update (display_name, language, coach_style) on public.profiles to authenticated;

create policy "Read own profile"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "Update own profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);
