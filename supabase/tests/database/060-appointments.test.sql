begin;
select plan(31);

select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- Hazırlık (postgres rolüyle). a0/b0 = gebelik, a1/b1 = randevu.
insert into public.pregnancies (id, user_id, lmp_date) values
  ('00000000-0000-4000-8000-0000000000a0', tests.get_supabase_uid('a'), date '2026-06-01'),
  ('00000000-0000-4000-8000-0000000000b0', tests.get_supabase_uid('b'), date '2026-07-01');
insert into public.appointments (id, user_id, pregnancy_id, title, scheduled_at) values
  ('00000000-0000-4000-8000-0000000000a1', tests.get_supabase_uid('a'),
   '00000000-0000-4000-8000-0000000000a0', 'Kontrol A', timestamptz '2026-12-01 10:00+03'),
  ('00000000-0000-4000-8000-0000000000b1', tests.get_supabase_uid('b'),
   '00000000-0000-4000-8000-0000000000b0', 'Kontrol B', timestamptz '2026-12-01 10:00+03');

-- Yetki ve politika
select table_privs_are('public', 'appointments', 'anon', array[]::text[], 'yetki: anon için hiçbir yetki yok');
select table_privs_are('public', 'appointments', 'authenticated',
  array['SELECT', 'INSERT', 'UPDATE', 'DELETE'], 'yetki: authenticated yalnızca dört işlem');
select policies_are('public', 'appointments', array[
  'appointments_select_own', 'appointments_insert_own',
  'appointments_update_own', 'appointments_delete_own'], 'politika: işlem başına bir politika');
select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'appointments'
      and (roles <> '{authenticated}' or cmd = 'ALL')),
  0, 'politika: hepsi to authenticated, for all yok');

-- R1
select tests.authenticate_as('a');
select is((select count(*)::int from public.appointments), 1, 'R1: A yalnızca bir randevu görüyor');
select is((select user_id from public.appointments), tests.get_supabase_uid('a'), 'R1: görünen randevu A''nın');

-- R2
select tests.authenticate_as('b');
select is((select count(*)::int from public.appointments), 1, 'R2 kontrol: B kendi randevusunu görüyor');
select is_empty(
  $$select 1 from public.appointments where id = '00000000-0000-4000-8000-0000000000a1'$$,
  'R2: B, A''nın randevusunu okuyamıyor');

-- R3
select is_empty(
  $$update public.appointments set title = 'Ele geçirildi'
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'R3: B, A''nın randevusunu güncelleyemiyor');

-- R4
select is_empty(
  $$delete from public.appointments where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'R4: B, A''nın randevusunu silemiyor');

select tests.authenticate_as('a');
select is(
  (select title from public.appointments where id = '00000000-0000-4000-8000-0000000000a1'),
  'Kontrol A', 'R2–R4 kontrol: A''nın randevusu duruyor ve değişmedi');

-- R5
select throws_ok(
  format($$insert into public.appointments (user_id, pregnancy_id, title, scheduled_at)
    values (%L, '00000000-0000-4000-8000-0000000000a0', 'x', now())$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, user_id = B ile randevu ekleyemiyor');
select throws_ok(
  format($$insert into public.appointments (user_id, pregnancy_id, title, scheduled_at)
    values (%L, '00000000-0000-4000-8000-0000000000b0', 'x', now())$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, B''nin gebeliğiyle de olsa B adına ekleyemiyor (FK geçer, with check durdurur)');

-- R6
select throws_ok(
  format($$update public.appointments set user_id = %L
    where id = '00000000-0000-4000-8000-0000000000a1'$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, kendi randevusunun user_id değerini B yapamıyor');
select throws_ok(
  format($$update public.appointments set user_id = %L, pregnancy_id = '00000000-0000-4000-8000-0000000000b0'
    where id = '00000000-0000-4000-8000-0000000000a1'$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, randevusunu gebeliğiyle birlikte B''ye aktaramıyor');

-- R7
select throws_ok(
  $$insert into public.appointments (pregnancy_id, title, scheduled_at)
    values ('00000000-0000-4000-8000-0000000000b0', 'x', now())$$,
  '23503', null, 'R7: A, B''nin gebeliğine randevu ekleyemiyor');
select throws_ok(
  $$update public.appointments set pregnancy_id = '00000000-0000-4000-8000-0000000000b0'
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  '23503', null, 'R7: A, randevusunu B''nin gebeliğine taşıyamıyor');
select is(
  (select pregnancy_id from public.appointments where id = '00000000-0000-4000-8000-0000000000a1'),
  '00000000-0000-4000-8000-0000000000a0'::uuid, 'R7 kontrol: randevu A''nın gebeliğinde kaldı');

-- Olumlu
select lives_ok(
  $$insert into public.appointments (pregnancy_id, title, scheduled_at, reminder_offset_minutes)
    values ('00000000-0000-4000-8000-0000000000a0', 'Ultrason', timestamptz '2026-12-10 09:00+03', 60)$$,
  'olumlu: user_id gönderilmeden randevu eklenir');
select is(
  (select user_id from public.appointments where title = 'Ultrason'),
  tests.get_supabase_uid('a'), 'olumlu: user_id = auth.uid() (default)');
select lives_ok(
  $$update public.appointments set status = 'completed', notes = 'İyi geçti' where title = 'Ultrason'$$,
  'olumlu: A kendi randevusunu güncelleyebiliyor');
select lives_ok(
  $$delete from public.appointments where title = 'Ultrason'$$, 'olumlu: A kendi randevusunu silebiliyor');
select is((select count(*)::int from public.appointments), 1, 'olumlu: silme sonrası bir randevu kaldı');

-- Kısıtlar
select throws_ok(
  $$update public.appointments set title = '   ' where title = 'Kontrol A'$$,
  '23514', null, 'kısıt: boş başlık reddedilir');
select throws_ok(
  $$update public.appointments set status = 'bilinmeyen' where title = 'Kontrol A'$$,
  '23514', null, 'kısıt: bilinmeyen durum reddedilir');
select throws_ok(
  $$update public.appointments set reminder_offset_minutes = 10081 where title = 'Kontrol A'$$,
  '23514', null, 'kısıt: hatırlatma ofseti üst sınır + 1 reddedilir');
select lives_ok(
  $$update public.appointments set reminder_offset_minutes = 10080 where title = 'Kontrol A'$$,
  'kısıt: hatırlatma ofseti üst sınırı kabul edilir');
select throws_ok(
  format($$update public.appointments set notes = %L where title = 'Kontrol A'$$, repeat('x', 2001)),
  '23514', null, 'kısıt: 2001 karakterlik not reddedilir');

-- R9
select tests.clear_authentication();
select throws_ok($$select * from public.appointments$$, '42501', null, 'R9: anon randevu okuyamıyor');
select throws_ok(
  $$insert into public.appointments (pregnancy_id, title, scheduled_at)
    values ('00000000-0000-4000-8000-0000000000a0', 'x', now())$$,
  '42501', null, 'R9: anon randevu ekleyemiyor');
select throws_ok($$delete from public.appointments$$, '42501', null, 'R9: anon randevu silemiyor');

select * from finish();
rollback;
