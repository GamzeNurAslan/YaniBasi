begin;
select plan(26);

select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- Hazırlık (postgres rolüyle). a1/b1 = randevu, a2/b2 = soru.
insert into public.pregnancies (id, user_id, lmp_date) values
  ('00000000-0000-4000-8000-0000000000a0', tests.get_supabase_uid('a'), date '2026-06-01'),
  ('00000000-0000-4000-8000-0000000000b0', tests.get_supabase_uid('b'), date '2026-07-01');
insert into public.appointments (id, user_id, pregnancy_id, title, scheduled_at) values
  ('00000000-0000-4000-8000-0000000000a1', tests.get_supabase_uid('a'),
   '00000000-0000-4000-8000-0000000000a0', 'Kontrol A', timestamptz '2026-12-01 10:00+03'),
  ('00000000-0000-4000-8000-0000000000b1', tests.get_supabase_uid('b'),
   '00000000-0000-4000-8000-0000000000b0', 'Kontrol B', timestamptz '2026-12-01 10:00+03');
insert into public.appointment_questions (id, user_id, appointment_id, question) values
  ('00000000-0000-4000-8000-0000000000a2', tests.get_supabase_uid('a'),
   '00000000-0000-4000-8000-0000000000a1', 'Soru A'),
  ('00000000-0000-4000-8000-0000000000b2', tests.get_supabase_uid('b'),
   '00000000-0000-4000-8000-0000000000b1', 'Soru B');

-- Yetki ve politika
select table_privs_are('public', 'appointment_questions', 'anon', array[]::text[], 'yetki: anon için hiçbir yetki yok');
select table_privs_are('public', 'appointment_questions', 'authenticated',
  array['SELECT', 'INSERT', 'UPDATE', 'DELETE'], 'yetki: authenticated yalnızca dört işlem');
select policies_are('public', 'appointment_questions', array[
  'appointment_questions_select_own', 'appointment_questions_insert_own',
  'appointment_questions_update_own', 'appointment_questions_delete_own'], 'politika: işlem başına bir politika');
select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'appointment_questions'
      and (roles <> '{authenticated}' or cmd = 'ALL')),
  0, 'politika: hepsi to authenticated, for all yok');

-- R1
select tests.authenticate_as('a');
select is((select count(*)::int from public.appointment_questions), 1, 'R1: A yalnızca bir soru görüyor');
select is((select user_id from public.appointment_questions), tests.get_supabase_uid('a'), 'R1: görünen soru A''nın');

-- R2
select tests.authenticate_as('b');
select is((select count(*)::int from public.appointment_questions), 1, 'R2 kontrol: B kendi sorusunu görüyor');
select is_empty(
  $$select 1 from public.appointment_questions where id = '00000000-0000-4000-8000-0000000000a2'$$,
  'R2: B, A''nın sorusunu okuyamıyor');

-- R3
select is_empty(
  $$update public.appointment_questions set question = 'Ele geçirildi'
    where id = '00000000-0000-4000-8000-0000000000a2' returning id$$,
  'R3: B, A''nın sorusunu güncelleyemiyor');

-- R4
select is_empty(
  $$delete from public.appointment_questions where id = '00000000-0000-4000-8000-0000000000a2' returning id$$,
  'R4: B, A''nın sorusunu silemiyor');

select tests.authenticate_as('a');
select is(
  (select question from public.appointment_questions where id = '00000000-0000-4000-8000-0000000000a2'),
  'Soru A', 'R2–R4 kontrol: A''nın sorusu duruyor ve değişmedi');

-- R5
select throws_ok(
  format($$insert into public.appointment_questions (user_id, appointment_id, question)
    values (%L, '00000000-0000-4000-8000-0000000000a1', 'x')$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, user_id = B ile kendi randevusuna soru ekleyemiyor (with check)');
select throws_ok(
  format($$insert into public.appointment_questions (user_id, appointment_id, question)
    values (%L, '00000000-0000-4000-8000-0000000000b1', 'x')$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, B adına B''nin randevusuna da ekleyemiyor (FK geçer, with check durdurur)');

-- R6
select throws_ok(
  format($$update public.appointment_questions set user_id = %L
    where id = '00000000-0000-4000-8000-0000000000a2'$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, kendi sorusunun user_id değerini B yapamıyor (with check)');

-- R8
select throws_ok(
  $$insert into public.appointment_questions (appointment_id, question)
    values ('00000000-0000-4000-8000-0000000000b1', 'x')$$,
  '23503', null, 'R8: A, B''nin randevusuna soru ekleyemiyor');
select throws_ok(
  $$update public.appointment_questions set appointment_id = '00000000-0000-4000-8000-0000000000b1'
    where id = '00000000-0000-4000-8000-0000000000a2'$$,
  '23503', null, 'R8: A, sorusunu B''nin randevusuna taşıyamıyor');
select is(
  (select appointment_id from public.appointment_questions where id = '00000000-0000-4000-8000-0000000000a2'),
  '00000000-0000-4000-8000-0000000000a1'::uuid, 'R8 kontrol: soru A''nın randevusunda kaldı');

-- Olumlu
select lives_ok(
  $$insert into public.appointment_questions (appointment_id, question, position)
    values ('00000000-0000-4000-8000-0000000000a1', 'Soru 2', 1)$$,
  'olumlu: user_id gönderilmeden soru eklenir');
select is(
  (select user_id from public.appointment_questions where question = 'Soru 2'),
  tests.get_supabase_uid('a'), 'olumlu: user_id = auth.uid() (default)');
select lives_ok(
  $$update public.appointment_questions set is_asked = true, answer_note = 'Yanıt' where question = 'Soru 2'$$,
  'olumlu: A kendi sorusunu güncelleyebiliyor');

-- Kısıtlar
select throws_ok(
  $$update public.appointment_questions set question = '  ' where question = 'Soru 2'$$,
  '23514', null, 'kısıt: boş soru reddedilir');
select throws_ok(
  format($$update public.appointment_questions set question = %L where question = 'Soru 2'$$, repeat('x', 501)),
  '23514', null, 'kısıt: 501 karakterlik soru reddedilir');

-- Cascade: randevu silinince soruları da silinir
select lives_ok(
  $$delete from public.appointments where id = '00000000-0000-4000-8000-0000000000a1'$$,
  'A kendi randevusunu silebiliyor');
select is((select count(*)::int from public.appointment_questions), 0, 'cascade: randevuyla birlikte soruları silindi');

-- R9
select tests.clear_authentication();
select throws_ok($$select * from public.appointment_questions$$, '42501', null, 'R9: anon soru okuyamıyor');
select throws_ok($$delete from public.appointment_questions$$, '42501', null, 'R9: anon soru silemiyor');

select * from finish();
rollback;
