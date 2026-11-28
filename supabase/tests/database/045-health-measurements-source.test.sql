-- BT7.H1: ölçüm kaynağı (source) ve Health Connect tekrar kısıtı.
begin;
select plan(21);

select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- Hazırlık (postgres rolüyle). a1 = source belirtilmeden eklenmiş eski tip ölçüm.
insert into public.pregnancies (id, user_id, lmp_date) values
  ('00000000-0000-4000-8000-0000000000a0', tests.get_supabase_uid('a'), date '2026-06-01'),
  ('00000000-0000-4000-8000-0000000000b0', tests.get_supabase_uid('b'), date '2026-07-01');
insert into public.health_measurements (id, user_id, pregnancy_id, type, measured_at, weight_kg) values
  ('00000000-0000-4000-8000-0000000000a1', tests.get_supabase_uid('a'),
   '00000000-0000-4000-8000-0000000000a0', 'weight', timestamptz '2026-10-01 09:00+03', 70);

-- Şema
select col_not_null('public', 'health_measurements', 'source', 'şema: source boş olamaz');
select col_default_is('public', 'health_measurements', 'source', 'manual', 'şema: source varsayılanı manual');
select col_is_null('public', 'health_measurements', 'external_id', 'şema: external_id boş olabilir');

-- Mevcut ve elle girilen kayıtlar
select results_eq(
  $$select source, external_id from public.health_measurements
    where id = '00000000-0000-4000-8000-0000000000a1'$$,
  $$values ('manual'::text, null::text)$$,
  'eski kayıt: manual, external_id yok');

select tests.authenticate_as('a');

-- Olumlu: A bir Health Connect kaydı aktarıyor
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71, 'health_connect', 'hc-1')$$,
  'olumlu: A Health Connect kaydı ekleyebiliyor');

-- Tekrar
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71, 'health_connect', 'hc-1')$$,
  '23505', null, 'tekrar: A aynı Health Connect kaydını ikinci kez ekleyemiyor');
select is(
  (select count(*)::int from public.health_measurements where external_id = 'hc-1'),
  1, 'tekrar: A''da hc-1 tek satır');

-- Kısıtlar
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, source)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71, 'health_connect')$$,
  '23514', null, 'kısıt: Health Connect kaydı external_id olmadan eklenemez');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71, 'hc-2')$$,
  '23514', null, 'kısıt: elle girilen kayıtta external_id olamaz');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71, 'google_fit', 'hc-3')$$,
  '23514', null, 'kısıt: bilinmeyen kaynak');
select throws_ok(
  format($$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71, 'health_connect', %L)$$,
    repeat('x', 201)),
  '23514', null, 'kısıt: external_id 201 karakter reddedilir');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'weight', now(), 71, 'health_connect', '')$$,
  '23514', null, 'kısıt: boş external_id reddedilir');

-- Dört türün hepsi Health Connect kaydı olarak eklenir ve tekrarı reddedilir
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 118, 76, 'health_connect', 'bp:1')$$,
  'dört tür: tansiyon eklenir (nabızsız)');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_pressure', now(), 118, 76, 'health_connect', 'bp:1')$$,
  '23505', null, 'dört tür: tansiyon tekrarı reddedilir');
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, glucose_context, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 92, 'fasting', 'health_connect', 'bg:1')$$,
  'dört tür: kan şekeri eklenir');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, glucose_context, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 92, 'fasting', 'health_connect', 'bg:1')$$,
  '23505', null, 'dört tür: kan şekeri tekrarı reddedilir');
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 72, 'health_connect', 'hr:1')$$,
  'dört tür: nabız eklenir');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, pulse_bpm, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'pulse', now(), 72, 'health_connect', 'hr:1')$$,
  '23505', null, 'dört tür: nabız tekrarı reddedilir');
select throws_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, glucose_mg_dl, source, external_id)
    values ('00000000-0000-4000-8000-0000000000a0', 'blood_glucose', now(), 92, 'health_connect', 'bg:2')$$,
  '23514', null, 'dört tür: Health Connect kan şekeri de bağlamsız eklenemez (tür-şekil kısıtı geçerli)');

-- Kullanıcılar arası: tekrar kısıtı kullanıcı başına, A'nın kaydı B'ye sızmaz
select tests.authenticate_as('b');
select lives_ok(
  $$insert into public.health_measurements (pregnancy_id, type, measured_at, weight_kg, source, external_id)
    values ('00000000-0000-4000-8000-0000000000b0', 'weight', now(), 65, 'health_connect', 'hc-1')$$,
  'kullanıcılar arası: B aynı kimlikli kendi kaydını ekleyebiliyor (A''nın kaydı çakışma üretmiyor)');
select results_eq(
  $$select user_id from public.health_measurements where external_id = 'hc-1'$$,
  $$values (tests.get_supabase_uid('b'))$$,
  'kullanıcılar arası: B hc-1 aradığında yalnızca kendi satırını görüyor');

select * from finish();
rollback;
