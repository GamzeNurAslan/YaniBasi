begin;
select plan(32);

select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- Hazırlık (postgres rolüyle). a0/b0 = gebelik, a1/b1 = belirti kaydı.
insert into public.pregnancies (id, user_id, lmp_date) values
  ('00000000-0000-4000-8000-0000000000a0', tests.get_supabase_uid('a'), date '2026-06-01'),
  ('00000000-0000-4000-8000-0000000000b0', tests.get_supabase_uid('b'), date '2026-07-01');
insert into public.symptom_logs (id, user_id, pregnancy_id, logged_at, symptom, severity) values
  ('00000000-0000-4000-8000-0000000000a1', tests.get_supabase_uid('a'),
   '00000000-0000-4000-8000-0000000000a0', timestamptz '2026-10-01 09:00+03', 'nausea', 2),
  ('00000000-0000-4000-8000-0000000000b1', tests.get_supabase_uid('b'),
   '00000000-0000-4000-8000-0000000000b0', timestamptz '2026-10-01 09:00+03', 'fatigue', 3);

-- Yetki ve politika
select table_privs_are('public', 'symptom_logs', 'anon', array[]::text[], 'yetki: anon için hiçbir yetki yok');
select table_privs_are('public', 'symptom_logs', 'authenticated',
  array['SELECT', 'INSERT', 'UPDATE', 'DELETE'], 'yetki: authenticated yalnızca dört işlem');
select policies_are('public', 'symptom_logs', array[
  'symptom_logs_select_own', 'symptom_logs_insert_own',
  'symptom_logs_update_own', 'symptom_logs_delete_own'],
  'politika: işlem başına bir politika');
select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'symptom_logs'
      and (roles <> '{authenticated}' or cmd = 'ALL')),
  0, 'politika: hepsi to authenticated, for all yok');

-- R1
select tests.authenticate_as('a');
select is((select count(*)::int from public.symptom_logs), 1, 'R1: A yalnızca bir kayıt görüyor');
select is((select user_id from public.symptom_logs), tests.get_supabase_uid('a'), 'R1: görünen kayıt A''nın');

-- R2
select tests.authenticate_as('b');
select is((select count(*)::int from public.symptom_logs), 1, 'R2 kontrol: B kendi kaydını görüyor');
select is_empty(
  $$select 1 from public.symptom_logs where id = '00000000-0000-4000-8000-0000000000a1'$$,
  'R2: B, A''nın kaydını okuyamıyor');

-- R3
select is_empty(
  $$update public.symptom_logs set severity = 5
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'R3: B, A''nın kaydını güncelleyemiyor');

-- R4
select is_empty(
  $$delete from public.symptom_logs
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'R4: B, A''nın kaydını silemiyor');

select tests.authenticate_as('a');
select is(
  (select severity from public.symptom_logs where id = '00000000-0000-4000-8000-0000000000a1'),
  2::smallint, 'R2–R4 kontrol: A''nın kaydı duruyor ve değişmedi');

-- R5
select throws_ok(
  format($$insert into public.symptom_logs (user_id, pregnancy_id, logged_at, symptom, severity)
    values (%L, '00000000-0000-4000-8000-0000000000a0', now(), 'nausea', 2)$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, user_id = B ile kayıt ekleyemiyor');
select throws_ok(
  format($$insert into public.symptom_logs (user_id, pregnancy_id, logged_at, symptom, severity)
    values (%L, '00000000-0000-4000-8000-0000000000b0', now(), 'nausea', 2)$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, B''nin gebeliğiyle de olsa B adına ekleyemiyor (FK geçer, with check durdurur)');

-- R6
select throws_ok(
  format($$update public.symptom_logs set user_id = %L
    where id = '00000000-0000-4000-8000-0000000000a1'$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, kendi kaydının user_id değerini B yapamıyor');
select throws_ok(
  format($$update public.symptom_logs
    set user_id = %L, pregnancy_id = '00000000-0000-4000-8000-0000000000b0'
    where id = '00000000-0000-4000-8000-0000000000a1'$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, kaydını gebeliğiyle birlikte B''ye aktaramıyor (FK geçer, with check durdurur)');

-- R7
select throws_ok(
  $$insert into public.symptom_logs (pregnancy_id, logged_at, symptom, severity)
    values ('00000000-0000-4000-8000-0000000000b0', now(), 'nausea', 2)$$,
  '23503', null, 'R7: A, B''nin gebeliğine kayıt ekleyemiyor');
select throws_ok(
  $$update public.symptom_logs set pregnancy_id = '00000000-0000-4000-8000-0000000000b0'
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  '23503', null, 'R7: A, kendi kaydını B''nin gebeliğine taşıyamıyor');
select is(
  (select pregnancy_id from public.symptom_logs where id = '00000000-0000-4000-8000-0000000000a1'),
  '00000000-0000-4000-8000-0000000000a0'::uuid, 'R7 kontrol: kayıt A''nın gebeliğinde kaldı');

-- Olumlu
select lives_ok(
  $$insert into public.symptom_logs (pregnancy_id, logged_at, symptom, severity, note)
    values ('00000000-0000-4000-8000-0000000000a0', now(), 'headache', 1, 'hafif')$$,
  'olumlu: user_id gönderilmeden kayıt');
select is(
  (select count(*)::int from public.symptom_logs where user_id = tests.get_supabase_uid('a')),
  2, 'olumlu: eklenen kayıt A''ya ait (default auth.uid())');
select lives_ok(
  $$insert into public.symptom_logs (pregnancy_id, logged_at, symptom, severity)
    select '00000000-0000-4000-8000-0000000000a0', now(), s, 5
    from unnest(array['nausea','vomiting','headache','back_pain','abdominal_pain',
      'fatigue','swelling','heartburn','contractions','other']) as s$$,
  'kısıt: listedeki 10 belirtinin hepsi ve severity 5 kabul edilir');
select lives_ok(
  $$update public.symptom_logs set note = repeat('n', 500)
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  'not: 500 karakter kabul edilir');

-- Kısıtlar
select throws_ok(
  $$insert into public.symptom_logs (pregnancy_id, logged_at, symptom, severity)
    values ('00000000-0000-4000-8000-0000000000a0', now(), 'nausea', 0)$$,
  '23514', 'new row for relation "symptom_logs" violates check constraint "symptom_logs_severity_check"',
  'kısıt: severity 0');
select throws_ok(
  $$insert into public.symptom_logs (pregnancy_id, logged_at, symptom, severity)
    values ('00000000-0000-4000-8000-0000000000a0', now(), 'nausea', 6)$$,
  '23514', 'new row for relation "symptom_logs" violates check constraint "symptom_logs_severity_check"',
  'kısıt: severity 6');
select throws_ok(
  $$insert into public.symptom_logs (pregnancy_id, logged_at, symptom, severity)
    values ('00000000-0000-4000-8000-0000000000a0', now(), 'bilinmeyen', 3)$$,
  '23514', 'new row for relation "symptom_logs" violates check constraint "symptom_logs_symptom_check"',
  'kısıt: listede olmayan symptom');
select throws_ok(
  $$update public.symptom_logs set note = repeat('n', 501)
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  '23514', 'new row for relation "symptom_logs" violates check constraint "symptom_logs_note_check"',
  'not: 501 karakter reddedilir');

-- Olumlu: A kendi kaydını güncelleyip siliyor
select isnt_empty(
  $$update public.symptom_logs set severity = 4
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'olumlu: A kendi kaydını güncelleyebiliyor');
select isnt_empty(
  $$delete from public.symptom_logs
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'olumlu: A kendi kaydını silebiliyor');

-- R9
select tests.clear_authentication();
select throws_ok($$select * from public.symptom_logs$$, '42501', null, 'R9: anon okuyamıyor');
select throws_ok(
  $$insert into public.symptom_logs (pregnancy_id, logged_at, symptom, severity)
    values ('00000000-0000-4000-8000-0000000000a0', now(), 'nausea', 2)$$,
  '42501', null, 'R9: anon ekleyemiyor');
select throws_ok($$update public.symptom_logs set note = 'x'$$, '42501', null, 'R9: anon güncelleyemiyor');
select throws_ok($$delete from public.symptom_logs$$, '42501', null, 'R9: anon silemiyor');

select * from finish();
rollback;
