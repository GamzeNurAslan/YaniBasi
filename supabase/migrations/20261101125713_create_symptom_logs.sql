-- Belirti günlüğü (paket S, Q8). Ayrı tablo: ölçümlerin tür-şekil kısıtına
-- karışmaz. Her satır tek belirti; şiddet belirtiye aittir. Tanı yorumu yok.
-- Anahtar listesi BY3.2 `SymptomType.dbValue` ile birebir aynı.
create table public.symptom_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  pregnancy_id uuid not null,
  logged_at timestamptz not null,
  symptom text not null check (symptom in (
    'nausea', 'vomiting', 'headache', 'back_pain', 'abdominal_pain',
    'fatigue', 'swelling', 'heartburn', 'contractions', 'other'
  )),
  severity smallint not null check (severity between 1 and 5),
  note text check (char_length(note) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint symptom_logs_pregnancy_fk foreign key (pregnancy_id, user_id)
    references public.pregnancies (id, user_id) on delete cascade
);
create index symptom_logs_user_time_idx on public.symptom_logs (user_id, logged_at desc);
-- Bileşik FK ve gebelik silinince cascade için.
create index symptom_logs_pregnancy_idx on public.symptom_logs (pregnancy_id, user_id);
create trigger symptom_logs_set_updated_at before update on public.symptom_logs
  for each row execute function public.set_updated_at();

-- Kilitli başla: politika ve yetki Meyrem'in rls_symptom_logs migration'ında gelir (M3.3).
alter table public.symptom_logs enable row level security;
revoke all on public.symptom_logs from anon, authenticated;
