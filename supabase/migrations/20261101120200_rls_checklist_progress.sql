-- UPDATE yok: işaretle = insert, kaldır = delete (docs/security-and-privacy.md §3.1)
grant select, insert, delete on public.checklist_progress to authenticated;

create policy checklist_progress_select_own on public.checklist_progress
  for select to authenticated using ((select auth.uid()) = user_id);
create policy checklist_progress_insert_own on public.checklist_progress
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy checklist_progress_delete_own on public.checklist_progress
  for delete to authenticated using ((select auth.uid()) = user_id);
