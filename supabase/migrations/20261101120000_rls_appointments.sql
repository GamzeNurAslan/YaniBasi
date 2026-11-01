grant select, insert, update, delete on public.appointments to authenticated;

create policy appointments_select_own on public.appointments
  for select to authenticated using ((select auth.uid()) = user_id);
create policy appointments_insert_own on public.appointments
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy appointments_update_own on public.appointments
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy appointments_delete_own on public.appointments
  for delete to authenticated using ((select auth.uid()) = user_id);
