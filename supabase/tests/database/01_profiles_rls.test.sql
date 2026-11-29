-- Proves the Phase 1 promise: one person cannot read or change another person's rows.
-- Runs in GitHub Actions on a throwaway local database (supabase test db).
begin;
create extension if not exists pgtap with schema extensions;

select plan(16);

-- Two people sign up: Ana and Ben.
insert into auth.users (id, email, aud, role)
values
  ('11111111-1111-1111-1111-111111111111', 'ana@example.com', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'ben@example.com', 'authenticated', 'authenticated');

select is(
  (select count(*)::int from public.profiles),
  2,
  'a profile is made for each new account'
);

select ok(
  (select relrowsecurity from pg_class where oid = 'public.profiles'::regclass),
  'Row Level Security is on for profiles'
);

-- Act as Ana.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

select results_eq(
  'select id from public.profiles',
  $$values ('11111111-1111-1111-1111-111111111111'::uuid)$$,
  'Ana sees only her own profile'
);

select is_empty(
  $$select id from public.profiles where id = '22222222-2222-2222-2222-222222222222'$$,
  'Ana cannot read Ben''s profile even by asking for it directly'
);

-- Ana tries to rename Ben: the rules simply find no row of his to change.
select lives_ok(
  $$update public.profiles set display_name = 'hacked' where id = '22222222-2222-2222-2222-222222222222'$$,
  'Ana''s attempt to change Ben''s profile touches nothing (checked at the end)'
);

select lives_ok(
  $$update public.profiles set language = 'taglish', coach_style = 'barkada'
    where id = '11111111-1111-1111-1111-111111111111'$$,
  'Ana can change her own language and coach style'
);

select results_eq(
  'select language, coach_style, version from public.profiles',
  $$values ('taglish'::text, 'barkada'::text, 2)$$,
  'her change is saved and the version goes up'
);

select throws_ok(
  $$update public.profiles set plan = 'plus' where id = '11111111-1111-1111-1111-111111111111'$$,
  '42501',
  null,
  'Ana cannot give herself a paid plan'
);

select throws_ok(
  $$update public.profiles set language = 'klingon' where id = '11111111-1111-1111-1111-111111111111'$$,
  '23514',
  null,
  'only English, Filipino or Taglish is accepted'
);

select throws_ok(
  $$insert into public.profiles (id) values ('33333333-3333-3333-3333-333333333333')$$,
  '42501',
  null,
  'nobody can add a profile by hand'
);

select throws_ok(
  $$delete from public.profiles where id = '11111111-1111-1111-1111-111111111111'$$,
  '42501',
  null,
  'a profile cannot be deleted from the app (account deletion comes later, server side)'
);

-- Act as Ben.
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);

select results_eq(
  'select id, display_name from public.profiles',
  $$values ('22222222-2222-2222-2222-222222222222'::uuid, null::text)$$,
  'Ben sees only his own profile, untouched by Ana'
);

select is_empty(
  $$select id from public.profiles where id = '11111111-1111-1111-1111-111111111111'$$,
  'Ben cannot read Ana''s profile'
);

-- Signed out.
reset role;
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);

select throws_ok(
  'select id from public.profiles',
  '42501',
  null,
  'a signed-out visitor cannot read profiles at all'
);

select throws_ok(
  $$update public.profiles set display_name = 'x'$$,
  '42501',
  null,
  'a signed-out visitor cannot change profiles'
);

reset role;
select is(
  (select display_name from public.profiles where id = '22222222-2222-2222-2222-222222222222'),
  null,
  'Ben''s profile is still unchanged at the end'
);

select * from finish();
rollback;
