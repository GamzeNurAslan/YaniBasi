begin;
select plan(19);

select tests.create_supabase_user('a', null, null, '{"display_name":"  Ayşe  "}'::jsonb);
select tests.create_supabase_user('b');
select tests.create_supabase_user('long', null, null, jsonb_build_object('display_name', repeat('u', 60)));

-- Trigger (handle_new_user)
select is((select display_name from public.profiles where id = tests.get_supabase_uid('a')), 'Ayşe',
  'trigger: A için profil oluştu ve ad kırpıldı');
select is((select char_length(display_name) from public.profiles where id = tests.get_supabase_uid('long')), 50,
  'trigger: 60 karakterlik ad 50 karaktere kısaldı');
select is((select display_name from public.profiles where id = tests.get_supabase_uid('b')), null,
  'trigger: metadata yoksa ad null');

-- R1
select tests.authenticate_as('a');
select is((select count(*)::int from public.profiles), 1, 'R1: A yalnızca kendi profilini görüyor');

-- R2
select tests.authenticate_as('b');
select is_empty(
  format('select 1 from public.profiles where id = %L', tests.get_supabase_uid('a')),
  'R2: B, A''nın profilini okuyamıyor');

-- R3
select is_empty(
  format('update public.profiles set display_name = ''x'' where id = %L returning id', tests.get_supabase_uid('a')),
  'R3: B, A''nın profilini güncelleyemiyor');
select tests.authenticate_as('a');
select is((select display_name from public.profiles), 'Ayşe', 'R3: A''nın adı değişmedi');

-- R10
select throws_ok(
  $$update public.profiles set id = gen_random_uuid() where id = auth.uid()$$,
  '42501', null, 'R10: id değiştirilemez');
select throws_ok(
  $$update public.profiles set created_at = now() where id = auth.uid()$$,
  '42501', null, 'R10: created_at değiştirilemez');

-- R11
select throws_ok(
  $$insert into public.profiles (id) values (gen_random_uuid())$$,
  '42501', null, 'R11: istemci profil ekleyemez');
select throws_ok(
  $$delete from public.profiles$$,
  '42501', null, 'R11: istemci profil silemez');

-- Kısıtlar
select throws_ok(
  format('update public.profiles set display_name = %L where id = auth.uid()', repeat('u', 51)),
  '23514', null, 'kısıt: 51 karakterlik ad reddedilir');
select throws_ok(
  $$update public.profiles set display_name = '   ' where id = auth.uid()$$,
  '23514', null, 'kısıt: boşluktan oluşan ad reddedilir');
select throws_ok(
  $$update public.profiles set health_data_consent_at = now() where id = auth.uid()$$,
  '23514', null, 'kısıt: rıza zamanı sürümsüz yazılamaz (profiles_consent_pair)');

-- Olumlu
select lives_ok(
  $$update public.profiles
      set display_name = 'Yeni Ad', health_data_consent_at = now(), consent_version = '2026-10-v1'
    where id = auth.uid()$$,
  'A kendi adını ve rıza alanlarını güncelleyebiliyor');
select is((select display_name || '/' || consent_version from public.profiles), 'Yeni Ad/2026-10-v1',
  'güncelleme kaydedildi');

-- R9 ve yetki kontrolü
select tests.clear_authentication();
select throws_ok(
  $$select * from public.profiles$$,
  '42501', null, 'R9: anon profilleri okuyamıyor');
select ok(not has_table_privilege('anon', 'public.profiles', 'select, insert, update, delete'),
  'anon için hiçbir tablo yetkisi yok');
select ok(not has_table_privilege('authenticated', 'public.profiles', 'insert, delete'),
  'authenticated için insert/delete yetkisi yok');

select * from finish();
rollback;
