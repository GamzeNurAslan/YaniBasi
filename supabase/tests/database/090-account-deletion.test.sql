begin;
select plan(16);

-- R15: hesap silinince bütün alt kayıtlar silinir (cascade). B'nin satırları durur.
select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- A'nın kimliğini sakla; silindikten sonra yardımcı onu bulamaz.
create temp table _ids as select tests.get_supabase_uid('a') as a, tests.get_supabase_uid('b') as b;
grant select on _ids to public;

-- Hazırlık (postgres rolüyle): her tablo için A'ya ve B'ye birer satır.
insert into public.pregnancies (id, user_id, lmp_date) values
  ('00000000-0000-4000-8000-0000000000a0', (select a from _ids), date '2026-06-01'),
  ('00000000-0000-4000-8000-0000000000b0', (select b from _ids), date '2026-07-01');
insert into public.health_measurements (user_id, pregnancy_id, type, measured_at, weight_kg) values
  ((select a from _ids), '00000000-0000-4000-8000-0000000000a0', 'weight', timestamptz '2026-10-01 09:00+03', 70),
  ((select b from _ids), '00000000-0000-4000-8000-0000000000b0', 'weight', timestamptz '2026-10-01 09:00+03', 60);
insert into public.symptom_logs (user_id, pregnancy_id, logged_at, symptom, severity) values
  ((select a from _ids), '00000000-0000-4000-8000-0000000000a0', timestamptz '2026-10-01 09:00+03', 'nausea', 2),
  ((select b from _ids), '00000000-0000-4000-8000-0000000000b0', timestamptz '2026-10-01 09:00+03', 'fatigue', 3);
insert into public.appointments (id, user_id, pregnancy_id, title, scheduled_at) values
  ('00000000-0000-4000-8000-0000000000a1', (select a from _ids),
   '00000000-0000-4000-8000-0000000000a0', 'Kontrol A', timestamptz '2026-12-01 10:00+03'),
  ('00000000-0000-4000-8000-0000000000b1', (select b from _ids),
   '00000000-0000-4000-8000-0000000000b0', 'Kontrol B', timestamptz '2026-12-01 10:00+03');
insert into public.appointment_questions (user_id, appointment_id, question) values
  ((select a from _ids), '00000000-0000-4000-8000-0000000000a1', 'Soru A'),
  ((select b from _ids), '00000000-0000-4000-8000-0000000000b1', 'Soru B');
insert into public.checklist_progress (user_id, pregnancy_id, list_key, item_key) values
  ((select a from _ids), '00000000-0000-4000-8000-0000000000a0', 'hospital_bag', 'kimlik_karti'),
  ((select b from _ids), '00000000-0000-4000-8000-0000000000b0', 'hospital_bag', 'kimlik_karti');

-- Silmeden önce A'nın her tabloda satırı var (testin boş geçmemesi için).
select is((select count(*)::int from public.profiles where id = (select a from _ids)), 1, 'R15 öncesi: A profili var');
select is((select count(*)::int from public.pregnancies where user_id = (select a from _ids)), 1, 'R15 öncesi: A gebeliği var');
select is((select count(*)::int from public.health_measurements where user_id = (select a from _ids)), 1, 'R15 öncesi: A ölçümü var');
select is((select count(*)::int from public.symptom_logs where user_id = (select a from _ids)), 1, 'R15 öncesi: A belirtisi var');
select is((select count(*)::int from public.appointments where user_id = (select a from _ids)), 1, 'R15 öncesi: A randevusu var');
select is((select count(*)::int from public.appointment_questions where user_id = (select a from _ids)), 1, 'R15 öncesi: A sorusu var');
select is((select count(*)::int from public.checklist_progress where user_id = (select a from _ids)), 1, 'R15 öncesi: A işareti var');

-- Hesap silme (test rolü postgres)
delete from auth.users where id = (select a from _ids);

select is((select count(*)::int from auth.users where id = (select a from _ids)), 0, 'R15: A hesabı silindi');
select is((select count(*)::int from public.profiles where id = (select a from _ids)), 0, 'R15: A profili silindi');
select is((select count(*)::int from public.pregnancies where user_id = (select a from _ids)), 0, 'R15: A gebelikleri silindi');
select is((select count(*)::int from public.health_measurements where user_id = (select a from _ids)), 0, 'R15: A ölçümleri silindi');
select is((select count(*)::int from public.symptom_logs where user_id = (select a from _ids)), 0, 'R15: A belirtileri silindi');
select is((select count(*)::int from public.appointments where user_id = (select a from _ids)), 0, 'R15: A randevuları silindi');
select is((select count(*)::int from public.appointment_questions where user_id = (select a from _ids)), 0, 'R15: A soruları silindi');
select is((select count(*)::int from public.checklist_progress where user_id = (select a from _ids)), 0, 'R15: A işaretleri silindi');

-- B'nin hiçbir satırı etkilenmedi: 7 tablo x 1 satır.
select is(
  (select (select count(*) from public.profiles where id = (select b from _ids))
        + (select count(*) from public.pregnancies where user_id = (select b from _ids))
        + (select count(*) from public.health_measurements where user_id = (select b from _ids))
        + (select count(*) from public.symptom_logs where user_id = (select b from _ids))
        + (select count(*) from public.appointments where user_id = (select b from _ids))
        + (select count(*) from public.appointment_questions where user_id = (select b from _ids))
        + (select count(*) from public.checklist_progress where user_id = (select b from _ids)))::int,
  7, 'R15: B''nin satırları (7 tablo) duruyor');

select * from finish();
rollback;
