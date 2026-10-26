-- M1.2: profiles yetkileri ve RLS politikaları (security-and-privacy §3.1).
-- Tablo kilitli kurulur (create_profiles); izinler burada açılır.
grant select on public.profiles to authenticated;
grant update (display_name, health_data_consent_at, consent_version) on public.profiles to authenticated;

create policy profiles_select_own on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy profiles_update_own on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);
-- INSERT yok: handle_new_user trigger'ı oluşturur. DELETE yok: hesap silinince cascade.
