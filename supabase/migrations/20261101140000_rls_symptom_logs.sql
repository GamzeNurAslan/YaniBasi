grant select, insert, update, delete on public.symptom_logs to authenticated;

create policy symptom_logs_select_own on public.symptom_logs
  for select to authenticated using ((select auth.uid()) = user_id);
create policy symptom_logs_insert_own on public.symptom_logs
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy symptom_logs_update_own on public.symptom_logs
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy symptom_logs_delete_own on public.symptom_logs
  for delete to authenticated using ((select auth.uid()) = user_id);
