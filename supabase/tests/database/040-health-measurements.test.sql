begin;
select plan(55);

select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- Hazırlık (postgres rolüyle). Sabit id: RLS altında B'nin satırı alt sorguyla okunamaz.
-- a0/b0 = gebelik, a1/b1 = ölçüm.
insert into public.pregnancies (id, user_id, lmp_date) values
  ('00000000-0000-4000-8000-0000000000a0', tests.get_supabase_uid('a'), date '2026-06-01'),
  ('00000000-0000-4000-8000-0000000000b0', tests.get_supabase_uid('b'), date '2026-07-01');
insert into public.health_measurements (id, user_id, pregnancy_id, type, measured_at, weight_kg) values
  ('00000000-0000-4000-8000-0000000000a1', tests.get_supabase_uid('a'),
   '00000000-0000-4000-8000-0000000000a0', 'weight', timestamptz '2026-10-01 09:00+03', 70);
insert into public.health_measurements (id, user_id, pregnancy_id, type, measured_at, pulse_bpm) values
  ('00000000-0000-4000-8000-0000000000b1', tests.get_supabase_uid('b'),
   '00000000-0000-4000-8000-0000000000b0', 'pulse', timestamptz '2026-10-01 09:00+03', 80);

-- Yetki ve politika
select table_privs_are('public', 'health_measurements', 'anon', array[]::text[], 'yetki: anon için hiçbir yetki yok');
select table_privs_are('public', 'health_measurements', 'authenticated',
  array['SELECT', 'INSERT', 'UPDATE', 'DELETE'], 'yetki: authenticated yalnızca dört işlem');
select policies_are('public', 'health_measurements', array[
  'health_measurements_select_own', 'health_measurements_insert_own',
  'health_measurements_update_own', 'health_measurements_delete_own'],
  'politika: işlem başına bir politika');
select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'health_measurements'
      and (roles <> '{authenticated}' or cmd = 'ALL')),
  0, 'politika: hepsi to authenticated, for all yok');

-- R1
select tests.authenticate_as('a');
select is((select count(*)::int from public.health_measurements), 1, 'R1: A yalnızca bir ölçüm görüyor');
select is(
  (select user_id from public.health_measurements), tests.get_supabase_uid('a'),
  'R1: görünen ölçüm A''nın');

-- R2
select tests.authenticate_as('b');
select is((select count(*)::int from public.health_measurements), 1, 'R2 kontrol: B kendi ölçümünü görüyor');
select is_empty(
  $$select 1 from public.health_measurements where id = '00000000-0000-4000-8000-0000000000a1'$$,
  'R2: B, A''nın ölçümünü okuyamıyor');

-- R3
select is_empty(
  $$update public.health_measurements set weight_kg = 99
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'R3: B, A''nın ölçümünü güncelleyemiyor');

-- R4
select is_empty(
  $$delete from public.health_measurements
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'R4: B, A''nın ölçümünü silemiyor');

select tests.authenticate_as('a');
select is(
  (select weight_kg from public.health_measurements where id = '00000000-0000-4000-8000-0000000000a1'),
  70.00::numeric, 'R2–R4 kontrol: A''nın ölçümü duruyor ve değeri değişmedi');

-- R5
select throws_ok(
  format($$insert into public.health_measurements (user_id, pregnancy_id, type, measured_at, pulse_bpm)
    values (%L, '00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 80)$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, user_id = B ile ölçüm ekleyemiyor');
select throws_ok(
  format($$insert into public.health_measurements (user_id, pregnancy_id, type, measured_at, pulse_bpm)
    values (%L, '00000000-0000-4000-8000-0000000000b0', 'pulse', now(), 80)$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, B''nin gebeliğiyle de olsa B adına ekleyemiyor (FK geçer, with check durdurur)');

-- R6
select throws_ok(
  format($$update public.health_measurements set user_id = %L
    where id = '00000000-0000-4000-8000-0000000000a1'$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, kendi ölçümünün user_id değerini B yapamıyor');
select throws_ok(
  format($$update public.health_measurements
    set user_id = %L, pregnancy_id = '00000000-0000-4000-8000-0000000000b0'
    where id = '00000000-0000-4000-8000-0000000000a1'$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, ölçümünü gebeliğiyle birlikte B''ye aktaramıyor (FK geçer, with check durdurur)');

-- R7
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm)
    values ('00000000-0000-4000-8000-0000000000b0', 'pulse', now(), 80)$$,
  '23503', null, 'R7: A, B''nin gebeliğine ölçüm ekleyemiyor');
select throws_ok(
  $$update public.health_measurements set pregnancy_id = '00000000-0000-4000-8000-0000000000b0'
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  '23503', null, 'R7: A, kendi ölçümünü B''nin gebeliğine taşıyamıyor');
select is(
  (select pregnancy_id from public.health_measurements where id = '00000000-0000-4000-8000-0000000000a1'),
  '00000000-0000-4000-8000-0000000000a0'::uuid, 'R7 kontrol: ölçüm A''nın gebeliğinde kaldı');

-- Olumlu: her tür için geçerli satır (user_id gönderilmez)
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71.5)$$,
  'olumlu: kilo');
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 120, 80)$$,
  'olumlu: tansiyon');
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg, pulse_bpm)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 120, 80, 75)$$,
  'olumlu: nabızlı tansiyon');
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 75)$$,
  'olumlu: nabız');
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, glucose_context)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 95, 'fasting')$$,
  'olumlu: kan şekeri');
select is(
  (select count(*)::int from public.health_measurements where user_id = tests.get_supabase_uid('a')),
  6, 'olumlu: user_id gönderilmeden eklenen satırlar A''ya ait (default auth.uid())');

-- Sınır değerleri kabul edilir
select lives_ok(
  $$insert into public.health_measurements
      (pregnancy_id, type, measured_at, weight_kg, systolic_mmhg, diastolic_mmhg, pulse_bpm, glucose_mg_dl, glucose_context) values
    ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 20, null, null, null, null, null),
    ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 300, null, null, null, null, null),
    ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), null, 50, 30, null, null, null),
    ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), null, 260, 160, null, null, null),
    ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), null, null, null, 30, null, null),
    ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), null, null, null, 220, null, null),
    ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), null, null, null, null, 20, 'after_meal'),
    ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), null, null, null, null, 600, 'random')$$,
  'aralık: bütün sınır değerleri kabul edilir');
select lives_ok(
  $$update public.health_measurements set note = repeat('n', 500)
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  'not: 500 karakter kabul edilir');

-- Şekil: türüne ait olmayan kolon dolu
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, pulse_bpm)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 70, 80)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: kilo satırında nabız');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg, weight_kg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 120, 80, 70)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: tansiyon satırında kilo');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm, glucose_mg_dl)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 80, 95)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: nabız satırında kan şekeri');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, glucose_context, systolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 95, 'fasting', 120)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: kan şekeri satırında tansiyon');

-- Şekil: zorunlu kolon boş
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now())$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: değersiz kilo');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 120)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: küçük tansiyonsuz tansiyon');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now())$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: değersiz nabız');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 95)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: bağlamsız kan şekeri');

-- Tansiyon sırası
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 90, 90)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: systolic = diastolic');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 80, 90)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_shape"',
  'şekil: systolic < diastolic');

-- Aralık: alt−1 ve üst+1
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 19)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_weight_kg_check"',
  'aralık: weight_kg 19');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 301)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_weight_kg_check"',
  'aralık: weight_kg 301');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 49, 30)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_systolic_mmhg_check"',
  'aralık: systolic_mmhg 49');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 261, 80)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_systolic_mmhg_check"',
  'aralık: systolic_mmhg 261');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 100, 29)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_diastolic_mmhg_check"',
  'aralık: diastolic_mmhg 29');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 200, 161)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_diastolic_mmhg_check"',
  'aralık: diastolic_mmhg 161');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 29)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_pulse_bpm_check"',
  'aralık: pulse_bpm 29');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 221)$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_pulse_bpm_check"',
  'aralık: pulse_bpm 221');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, glucose_context)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 19, 'fasting')$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_glucose_mg_dl_check"',
  'aralık: glucose_mg_dl 19');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, glucose_context)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 601, 'fasting')$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_glucose_mg_dl_check"',
  'aralık: glucose_mg_dl 601');

-- Liste dışı değerler ve not
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, glucose_context)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 95, 'bilinmeyen')$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_glucose_context_check"',
  'kısıt: bilinmeyen glucose_context');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg)
    values ('00000000-0000-4000-8000-0000000000a0', 'bilinmeyen', now(), 70)$$,
  '23514', null, 'kısıt: bilinmeyen tür');
select throws_ok(
  $$update public.health_measurements set note = repeat('n', 501)
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  '23514', 'new row for relation "health_measurements" violates check constraint "health_measurements_note_check"',
  'not: 501 karakter reddedilir');

-- Olumlu: A kendi satırını güncelleyip siliyor
select isnt_empty(
  $$update public.health_measurements set weight_kg = 72
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'olumlu: A kendi ölçümünü güncelleyebiliyor');
select isnt_empty(
  $$delete from public.health_measurements
    where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'olumlu: A kendi ölçümünü silebiliyor');

-- R9
select tests.clear_authentication();
select throws_ok(
  $$select * from public.health_measurements$$,
  '42501', null, 'R9: anon okuyamıyor');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 80)$$,
  '42501', null, 'R9: anon ekleyemiyor');
select throws_ok(
  $$update public.health_measurements set note = 'x'$$,
  '42501', null, 'R9: anon güncelleyemiyor');
select throws_ok(
  $$delete from public.health_measurements$$,
  '42501', null, 'R9: anon silemiyor');

select * from finish();
rollback;
