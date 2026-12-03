-- Run in the Supabase SQL editor. Each patient and session belongs to its
-- authenticated doctor. Never use a service-role key in this browser app.
create extension if not exists pgcrypto;

create table if not exists public.patients (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  patient_code text not null,
  name text not null default '',
  phone text not null default '',
  age integer,
  gender text not null default '',
  address text not null default '',
  diagnosis text not null default '',
  treatment text not null default '',
  first_visit date,
  last_visit date,
  next_appointment date,
  sessions integer not null default 0,
  status text not null default 'Active' check (status in ('Active','Completed','On Hold')),
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(owner_id, patient_code)
);

create table if not exists public.treatment_sessions (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  session_date date not null default current_date,
  treatment text not null default '',
  progress text not null default '',
  notes text not null default '',
  created_at timestamptz not null default now()
);

alter table public.patients enable row level security;
alter table public.treatment_sessions enable row level security;

drop policy if exists "Doctors manage their patients" on public.patients;
create policy "Doctors manage their patients" on public.patients
  for all to authenticated using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

drop policy if exists "Doctors manage their session notes" on public.treatment_sessions;
create policy "Doctors manage their session notes" on public.treatment_sessions
  for all to authenticated using (owner_id = (select auth.uid()))
  with check (
    owner_id = (select auth.uid()) and exists (
      select 1 from public.patients p where p.id = patient_id and p.owner_id = (select auth.uid())
    )
  );

create index if not exists patients_owner_updated_idx on public.patients(owner_id, updated_at desc);
create index if not exists sessions_patient_date_idx on public.treatment_sessions(patient_id, session_date desc);

-- Enable Realtime for live updates across signed-in devices.
do $$ begin
  alter publication supabase_realtime add table public.patients;
exception when duplicate_object then null;
when undefined_object then null;
end $$;

grant select, insert, update, delete on public.patients to authenticated;
grant select, insert, update, delete on public.treatment_sessions to authenticated;
