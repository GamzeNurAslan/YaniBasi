create table public.health_measurements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  pregnancy_id uuid not null,
  type text not null check (type in ('weight', 'blood_pressure', 'pulse', 'blood_glucose')),
  measured_at timestamptz not null,
  weight_kg numeric(5,2) check (weight_kg between 20 and 300),
  systolic_mmhg smallint check (systolic_mmhg between 50 and 260),
  diastolic_mmhg smallint check (diastolic_mmhg between 30 and 160),
  pulse_bpm smallint check (pulse_bpm between 30 and 220),
  glucose_mg_dl smallint check (glucose_mg_dl between 20 and 600),
  glucose_context text check (glucose_context in ('fasting', 'after_meal', 'random')),
  note text check (char_length(note) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint health_measurements_pregnancy_fk foreign key (pregnancy_id, user_id)
    references public.pregnancies (id, user_id) on delete cascade,
  constraint health_measurements_shape check (
    (type = 'weight' and weight_kg is not null and systolic_mmhg is null and diastolic_mmhg is null
      and pulse_bpm is null and glucose_mg_dl is null and glucose_context is null)
    or (type = 'blood_pressure' and systolic_mmhg is not null and diastolic_mmhg is not null
      and systolic_mmhg > diastolic_mmhg and weight_kg is null and glucose_mg_dl is null and glucose_context is null)
    or (type = 'pulse' and pulse_bpm is not null and weight_kg is null and systolic_mmhg is null
      and diastolic_mmhg is null and glucose_mg_dl is null and glucose_context is null)
    or (type = 'blood_glucose' and glucose_mg_dl is not null and glucose_context is not null
      and weight_kg is null and systolic_mmhg is null and diastolic_mmhg is null and pulse_bpm is null)
  )
);
create index health_measurements_user_type_time_idx on public.health_measurements (user_id, type, measured_at desc);
create index health_measurements_pregnancy_idx on public.health_measurements (pregnancy_id, user_id);
create trigger health_measurements_set_updated_at before update on public.health_measurements
  for each row execute function public.set_updated_at();

-- Kilitli başla: politika ve yetki Meyrem'in rls_health_measurements migration'ında gelir.
alter table public.health_measurements enable row level security;
revoke all on public.health_measurements from anon, authenticated;
