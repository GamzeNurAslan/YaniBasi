begin;
select plan(22);

select tests.create_supabase_user('a');
select tests.create_supabase_user('b');

-- Hazırlık (postgres rolüyle). a0/b0 = gebelik, a1/b1 = işaret.
insert into public.pregnancies (id, user_id, lmp_date) values
  ('00000000-0000-4000-8000-0000000000a0', tests.get_supabase_uid('a'), date '2026-06-01'),
  ('00000000-0000-4000-8000-0000000000b0', tests.get_supabase_uid('b'), date '2026-07-01');
insert into public.checklist_progress (id, user_id, pregnancy_id, list_key, item_key) values
  ('00000000-0000-4000-8000-0000000000a1', tests.get_supabase_uid('a'),
   '00000000-0000-4000-8000-0000000000a0', 'hospital_bag', 'kimlik_karti'),
  ('00000000-0000-4000-8000-0000000000b1', tests.get_supabase_uid('b'),
   '00000000-0000-4000-8000-0000000000b0', 'hospital_bag', 'kimlik_karti');

-- Yetki ve politika (UPDATE yok)
select table_privs_are('public', 'checklist_progress', 'anon', array[]::text[], 'yetki: anon için hiçbir yetki yok');
select table_privs_are('public', 'checklist_progress', 'authenticated',
  array['SELECT', 'INSERT', 'DELETE'], 'yetki: authenticated yalnızca select, insert, delete');
select policies_are('public', 'checklist_progress', array[
  'checklist_progress_select_own', 'checklist_progress_insert_own', 'checklist_progress_delete_own'],
  'politika: update politikası yok');
select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'checklist_progress'
      and (roles <> '{authenticated}' or cmd = 'ALL')),
  0, 'politika: hepsi to authenticated, for all yok');

-- R1
select tests.authenticate_as('a');
select is((select count(*)::int from public.checklist_progress), 1, 'R1: A yalnızca bir işaret görüyor');
select is((select user_id from public.checklist_progress), tests.get_supabase_uid('a'), 'R1: görünen işaret A''nın');

-- R2
select tests.authenticate_as('b');
select is((select count(*)::int from public.checklist_progress), 1, 'R2 kontrol: B kendi işaretini görüyor');
select is_empty(
  $$select 1 from public.checklist_progress where id = '00000000-0000-4000-8000-0000000000a1'$$,
  'R2: B, A''nın işaretini okuyamıyor');

-- R4
select is_empty(
  $$delete from public.checklist_progress where id = '00000000-0000-4000-8000-0000000000a1' returning id$$,
  'R4: B, A''nın işaretini silemiyor');
select tests.authenticate_as('a');
select is(
  (select count(*)::int from public.checklist_progress where id = '00000000-0000-4000-8000-0000000000a1'),
  1, 'R2–R4 kontrol: A''nın işareti duruyor');

-- R5
select throws_ok(
  format($$insert into public.checklist_progress (user_id, pregnancy_id, list_key, item_key)
    values (%L, '00000000-0000-4000-8000-0000000000b0', 'hospital_bag', 'seker')$$, tests.get_supabase_uid('b')),
  '42501', null, 'R5: A, B adına işaret ekleyemiyor (FK geçer, with check durdurur)');

-- R7
select throws_ok(
  $$insert into public.checklist_progress (pregnancy_id, list_key, item_key)
    values ('00000000-0000-4000-8000-0000000000b0', 'hospital_bag', 'seker')$$,
  '23503', null, 'R7: A, B''nin gebeliğine işaret ekleyemiyor');

-- UPDATE yok
select throws_ok(
  $$update public.checklist_progress set item_key = 'telefon_sarj'$$,
  '42501', null, 'A, işareti güncelleyemiyor (UPDATE yetkisi yok)');
select throws_ok(
  format($$update public.checklist_progress set user_id = %L$$, tests.get_supabase_uid('b')),
  '42501', null, 'R6: A, işaretin user_id değerini değiştiremiyor (UPDATE yetkisi yok)');

-- Olumlu
select lives_ok(
  $$insert into public.checklist_progress (pregnancy_id, list_key, item_key)
    values ('00000000-0000-4000-8000-0000000000a0', 'hospital_bag', 'seker')$$,
  'olumlu: user_id gönderilmeden işaret eklenir');
select is(
  (select user_id from public.checklist_progress where item_key = 'seker'),
  tests.get_supabase_uid('a'), 'olumlu: user_id = auth.uid() (default)');

-- Kısıtlar
select throws_ok(
  $$insert into public.checklist_progress (pregnancy_id, list_key, item_key)
    values ('00000000-0000-4000-8000-0000000000a0', 'hospital_bag', 'seker')$$,
  '23505', null, 'kısıt: aynı madde iki kez işaretlenemez');
select throws_ok(
  $$insert into public.checklist_progress (pregnancy_id, list_key, item_key)
    values ('00000000-0000-4000-8000-0000000000a0', 'hospital_bag', 'Kimlik Kartı')$$,
  '23514', null, 'kısıt: geçersiz item_key reddedilir');
select throws_ok(
  $$insert into public.checklist_progress (pregnancy_id, list_key, item_key)
    values ('00000000-0000-4000-8000-0000000000a0', 'bilinmeyen_liste', 'seker2')$$,
  '23514', null, 'kısıt: geçersiz list_key reddedilir');

-- Silme (işareti kaldırma)
select lives_ok($$delete from public.checklist_progress where item_key = 'seker'$$, 'olumlu: A kendi işaretini kaldırabiliyor');
select is((select count(*)::int from public.checklist_progress), 1, 'olumlu: kaldırma sonrası bir işaret kaldı');

-- R9
select tests.clear_authentication();
select throws_ok($$select * from public.checklist_progress$$, '42501', null, 'R9: anon işaret okuyamıyor');

select * from finish();
rollback;
