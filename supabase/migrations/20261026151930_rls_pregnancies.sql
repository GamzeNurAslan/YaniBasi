grant select, insert, update on public.pregnancies to authenticated;

create policy pregnancies_select_own on public.pregnancies
  for select to authenticated using ((select auth.uid()) = user_id);
create policy pregnancies_insert_own on public.pregnancies
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy pregnancies_update_own on public.pregnancies
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
-- DELETE yok (MVP): docs/security-and-privacy.md §3.1
