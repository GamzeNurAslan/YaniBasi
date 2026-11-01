-- Sentetik demo verisi (BT7.2). Gerçek kişi verisi YOK; adlar, e-postalar ve
-- ölçümler uydurmadır. Yalnızca YEREL `supabase db reset` içindir; bulutta
-- çalıştırılmaz (bulut demo hesapları uygulamadan kayıtla açılır, bkz. README).
-- Tarihler göreli: Ayşe her reset'te 24+0 haftadadır. Saatler UTC (TR = UTC+3).
--
-- Hesaplar (yerel şifre): ayse.demo@example.com / Demo1234!
--                         elif.demo@example.com / Demo1234!

-- Kullanıcılar: profiles satırını `on_auth_user_created` trigger'ı açar.
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new, recovery_token
) values
  ('00000000-0000-0000-0000-000000000000', 'a11ce000-0000-4000-8000-000000000001',
   'authenticated', 'authenticated', 'ayse.demo@example.com',
   extensions.crypt('Demo1234!', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}', '{"display_name":"Ayşe"}',
   now(), now(), '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', 'e11f0000-0000-4000-8000-000000000002',
   'authenticated', 'authenticated', 'elif.demo@example.com',
   extensions.crypt('Demo1234!', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}', '{"display_name":"Elif"}',
   now(), now(), '', '', '', '');

insert into auth.identities (
  id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
) values
  ('a11ce000-0000-4000-8000-0000000000a1', 'a11ce000-0000-4000-8000-000000000001',
   'a11ce000-0000-4000-8000-000000000001',
   '{"sub":"a11ce000-0000-4000-8000-000000000001","email":"ayse.demo@example.com","email_verified":true}',
   'email', now(), now(), now()),
  ('e11f0000-0000-4000-8000-0000000000e1', 'e11f0000-0000-4000-8000-000000000002',
   'e11f0000-0000-4000-8000-000000000002',
   '{"sub":"e11f0000-0000-4000-8000-000000000002","email":"elif.demo@example.com","email_verified":true}',
   'email', now(), now(), now());

-- Rıza: sürüm uygulamadaki `currentConsentVersion` ile aynı olmalı (demo_seed_sync_test).
update public.profiles
set health_data_consent_at = now() - interval '20 days', consent_version = '2026-10-v1'
where id in ('a11ce000-0000-4000-8000-000000000001', 'e11f0000-0000-4000-8000-000000000002');

-- Gebelikler: Ayşe 24+0 hafta, Elif 10+0 hafta (SAT'tan).
insert into public.pregnancies (id, user_id, lmp_date) values
  ('a11ce000-0000-4000-8000-0000000000b1', 'a11ce000-0000-4000-8000-000000000001', current_date - 168),
  ('e11f0000-0000-4000-8000-0000000000b2', 'e11f0000-0000-4000-8000-000000000002', current_date - 70);

-- Ayşe: son 10 haftada haftalık kilo (62,0 → 66,5 kg) ve 3 tansiyon.
insert into public.health_measurements (user_id, pregnancy_id, type, measured_at, weight_kg, note)
select 'a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'weight',
       date_trunc('day', now()) - make_interval(weeks => 9 - w) + interval '6 hours',
       62.0 + w * 0.5,
       case when w = 9 then 'Sabah, kahvaltıdan önce' end
from generate_series(0, 9) as w;

insert into public.health_measurements (user_id, pregnancy_id, type, measured_at, systolic_mmhg, diastolic_mmhg, pulse_bpm) values
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'blood_pressure',
   date_trunc('day', now()) - interval '14 days' + interval '7 hours', 112, 72, 78),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'blood_pressure',
   date_trunc('day', now()) - interval '7 days' + interval '7 hours', 115, 74, null),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'blood_pressure',
   date_trunc('day', now()) - interval '1 day' + interval '7 hours', 110, 70, 80);

-- Ayşe: bir geçmiş (tamamlandı) ve bir yaklaşan randevu; 14:00 TR = 11:00 UTC.
insert into public.appointments (id, user_id, pregnancy_id, title, scheduled_at, doctor_name, location, notes, status, reminder_offset_minutes) values
  ('a11ce000-0000-4000-8000-0000000000c1', 'a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1',
   'Ayrıntılı ultrason', date_trunc('day', now()) - interval '28 days' + interval '11 hours',
   'Dr. Deniz Örnek', 'Örnek Hastanesi, 2. kat', null, 'completed', null),
  ('a11ce000-0000-4000-8000-0000000000c2', 'a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1',
   '24. hafta kontrolü', date_trunc('day', now()) + interval '7 days' + interval '11 hours',
   'Dr. Deniz Örnek', 'Örnek Hastanesi, 2. kat', 'Şeker yükleme testi konuşulacak.', 'planned', 1440);

insert into public.appointment_questions (user_id, appointment_id, question, answer_note, is_asked, position) values
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000c1',
   'Bebeğin gelişimi haftasına uygun mu?', 'Gelişim haftasına uygun dendi.', true, 0),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000c2',
   'Şeker yükleme testine aç mı gitmeliyim?', null, false, 0),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000c2',
   'Demir takviyesine devam etmeli miyim?', null, false, 1);

-- Ayşe: hastane çantasında birkaç işaret (anahtarlar şablonda olmalı; demo_seed_sync_test).
insert into public.checklist_progress (user_id, pregnancy_id, list_key, item_key) values
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'hospital_bag', 'kimlik_karti'),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'hospital_bag', 'gebelik_takip_dosyasi'),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'hospital_bag', 'sabahlik'),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'hospital_bag', 'terlik'),
  ('a11ce000-0000-4000-8000-000000000001', 'a11ce000-0000-4000-8000-0000000000b1', 'hospital_bag', 'bebek_zibin');

-- Elif: iki hesabın ayrı olduğunu göstermek için küçük bir veri.
insert into public.health_measurements (user_id, pregnancy_id, type, measured_at, weight_kg) values
  ('e11f0000-0000-4000-8000-000000000002', 'e11f0000-0000-4000-8000-0000000000b2', 'weight',
   date_trunc('day', now()) - interval '7 days' + interval '6 hours', 58.0),
  ('e11f0000-0000-4000-8000-000000000002', 'e11f0000-0000-4000-8000-0000000000b2', 'weight',
   date_trunc('day', now()) - interval '1 day' + interval '6 hours', 58.4);
