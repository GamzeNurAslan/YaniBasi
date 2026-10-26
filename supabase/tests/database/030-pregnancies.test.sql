begin;
select plan(18);

select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- Hazırlık: A'nın ve B'nin birer aktif gebeliği (postgres rolüyle)
insert into public.pregnancies (user_id, lmp_date) values
  (tests.get_supabase_uid('a'), date '2026-06-01'),
  (tests.get_supabase_uid('b'), date '2026-07-01');

-- R1
select tests.authenticate_as('a');
select is((select count(*)::int from public.pregnancies), 1, 'R1: A yalnızca kendi gebeliğini görüyor');

-- R2
select tests.authenticate_as('b');
select is_empty(
  format('select 1 from public.pregnancies where user_id = %L', tests.get_supabase_uid('a')),
  'R2: B, A''nın gebeliğini okuyamıyor');

-- R3
select is_empty(
  format('update public.pregnancies set lmp_date = date ''2026-01-01'' where user_id = %L returning id', tests.get_supabase_uid('a')),
  'R3: B, A''nın gebeliğini güncelleyemiyor');
select tests.authenticate_as('a');
select is((select lmp_date from public.pregnancies), date '2026-06-01', 'R3: A''nın tarihi değişmedi');

-- R5
select throws_ok(
  format('insert into public.pregnancies (user_id, lmp_date) values (%L, date ''2025-01-01'')', tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, user_id = B ile gebelik ekleyemiyor');

-- R6
select throws_ok(
  format('update public.pregnancies set user_id = %L where user_id = auth.uid()', tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, kendi kaydının user_id değerini B yapamıyor');

-- R12
select throws_ok(
  $$insert into public.pregnancies (lmp_date) values (date '2026-08-01')$$,
  '23505', null, 'R12: ikinci aktif gebelik eklenemez');

-- R13
select throws_ok($$delete from public.pregnancies$$, '42501', null, 'R13: A gebelik silemiyor');

-- Kısıtlar (aktif kaydı kapatmadan, kısıtlar satır düzeyinde denenir)
select throws_ok(
  $$update public.pregnancies set lmp_date = null, doctor_due_date = null$$,
  '23514', null, 'kısıt: tarihsiz kayıt reddedilir');
select throws_ok(
  $$update public.pregnancies set doctor_due_date = lmp_date$$,
  '23514', null, 'kısıt: doctor_due_date <= lmp_date reddedilir');
select throws_ok(
  $$update public.pregnancies set status = 'completed'$$,
  '23514', null, 'kısıt: completed ve ended_on boş reddedilir');
select throws_ok(
  $$update public.pregnancies set ended_on = date '2026-10-01'$$,
  '23514', null, 'kısıt: active ve ended_on dolu reddedilir');
select throws_ok(
  $$update public.pregnancies set status = 'bilinmeyen', ended_on = date '2026-10-01'$$,
  '23514', null, 'kısıt: bilinmeyen durum reddedilir');

-- Olumlu: gebelik tamamlanınca yeni aktif gebelik eklenebiliyor
select lives_ok(
  $$update public.pregnancies set status = 'completed', ended_on = date '2026-10-01'$$,
  'A, gebeliğini completed yapabiliyor');
select lives_ok(
  $$insert into public.pregnancies (doctor_due_date) values (date '2027-06-01')$$,
  'önceki gebelik bittikten sonra yeni aktif gebelik eklenebiliyor');
select is((select count(*)::int from public.pregnancies), 2, 'A iki kaydını görüyor');
select is(
  (select user_id from public.pregnancies where doctor_due_date = date '2027-06-01'),
  tests.get_supabase_uid('a'),
  'user_id gönderilmeden eklenen kayıt A''ya ait (default auth.uid())');

-- R9
select tests.clear_authentication();
select throws_ok(
  $$select * from public.pregnancies$$,
  '42501', null, 'R9: anon pregnancies okuyamıyor');

select * from finish();
rollback;
