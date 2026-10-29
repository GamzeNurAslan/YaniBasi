-- Satır güncellenmez (işaretle = insert, kaldır = delete); bu yüzden updated_at ve trigger yok.
create table public.checklist_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  pregnancy_id uuid not null,
  list_key text not null check (list_key in ('hospital_bag')),
  item_key text not null check (item_key ~ '^[a-z0-9_]{1,64}$'),
  completed_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint checklist_progress_pregnancy_fk foreign key (pregnancy_id, user_id)
    references public.pregnancies (id, user_id) on delete cascade,
  constraint checklist_progress_item_unique unique (pregnancy_id, list_key, item_key)
);
alter table public.checklist_progress enable row level security;
revoke all on public.checklist_progress from anon, authenticated;
