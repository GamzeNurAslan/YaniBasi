create table public.appointment_questions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  appointment_id uuid not null,
  question text not null check (char_length(btrim(question)) between 1 and 500),
  answer_note text check (char_length(answer_note) <= 2000),
  is_asked boolean not null default false,
  position smallint not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint appointment_questions_appointment_fk foreign key (appointment_id, user_id)
    references public.appointments (id, user_id) on delete cascade
);
create index appointment_questions_appointment_position_idx on public.appointment_questions (appointment_id, position);
create trigger appointment_questions_set_updated_at before update on public.appointment_questions
  for each row execute function public.set_updated_at();
alter table public.appointment_questions enable row level security;
revoke all on public.appointment_questions from anon, authenticated;
