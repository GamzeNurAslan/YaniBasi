create table public.pregnancies (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  lmp_date date,
  doctor_due_date date,
  status text not null default 'active' check (status in ('active', 'completed', 'ended')),
  ended_on date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint pregnancies_has_a_date check (lmp_date is not null or doctor_due_date is not null),
  constraint pregnancies_due_after_lmp check (lmp_date is null or doctor_due_date is null or doctor_due_date > lmp_date),
  constraint pregnancies_ended_on_matches_status check ((status = 'active') = (ended_on is null)),
  constraint pregnancies_id_user_unique unique (id, user_id)
);
create unique index pregnancies_one_active_per_user on public.pregnancies (user_id) where status = 'active';
create index pregnancies_user_created_idx on public.pregnancies (user_id, created_at desc);
create trigger pregnancies_set_updated_at before update on public.pregnancies
  for each row execute function public.set_updated_at();

-- Kilitli başla: politika ve yetki Meyrem'in migration'ında gelir.
alter table public.pregnancies enable row level security;
revoke all on public.pregnancies from anon, authenticated;
