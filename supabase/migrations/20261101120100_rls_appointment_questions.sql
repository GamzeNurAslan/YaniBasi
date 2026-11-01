grant select, insert, update, delete on public.appointment_questions to authenticated;

create policy appointment_questions_select_own on public.appointment_questions
  for select to authenticated using ((select auth.uid()) = user_id);
create policy appointment_questions_insert_own on public.appointment_questions
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy appointment_questions_update_own on public.appointment_questions
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy appointment_questions_delete_own on public.appointment_questions
  for delete to authenticated using ((select auth.uid()) = user_id);
