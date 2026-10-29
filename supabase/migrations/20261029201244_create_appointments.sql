create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  pregnancy_id uuid not null,
  title text not null check (char_length(btrim(title)) between 1 and 120),
  scheduled_at timestamptz not null,
  doctor_name text check (char_length(doctor_name) <= 120),
  location text check (char_length(location) <= 200),
  notes text check (char_length(notes) <= 2000),
  status text not null default 'planned' check (status in ('planned', 'completed', 'cancelled')),
  reminder_offset_minutes smallint check (reminder_offset_minutes between 0 and 10080),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint appointments_pregnancy_fk foreign key (pregnancy_id, user_id)
    references public.pregnancies (id, user_id) on delete cascade,
  constraint appointments_id_user_unique unique (id, user_id)
);
create index appointments_user_scheduled_idx on public.appointments (user_id, scheduled_at);
create trigger appointments_set_updated_at before update on public.appointments
  for each row execute function public.set_updated_at();
alter table public.appointments enable row level security;
revoke all on public.appointments from anon, authenticated;
