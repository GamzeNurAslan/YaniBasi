grant select, insert, update, delete on public.health_measurements to authenticated;

create policy health_measurements_select_own on public.health_measurements
  for select to authenticated using ((select auth.uid()) = user_id);
create policy health_measurements_insert_own on public.health_measurements
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy health_measurements_update_own on public.health_measurements
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy health_measurements_delete_own on public.health_measurements
  for delete to authenticated using ((select auth.uid()) = user_id);
