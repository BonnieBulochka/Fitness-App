-- Phase 1: accounts, synced personal data and the consent log.
-- Run once in the Supabase dashboard (SQL editor) or with `supabase db push`.

-- ---------------------------------------------------------------- profiles
-- One row per account, created automatically on sign-up.
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text check (char_length(display_name) <= 80),
  -- Set by the server only (RevenueCat webhook in phase 5).
  premium boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "read own profile" on public.profiles
  for select using (id = auth.uid());

create policy "update own profile" on public.profiles
  for update using (id = auth.uid()) with check (id = auth.uid());

-- Users may change their name, never their premium flag.
revoke update on public.profiles from authenticated;
grant update (display_name) on public.profiles to authenticated;

create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, left(coalesce(new.raw_user_meta_data ->> 'display_name', ''), 80));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------- user documents
-- The app's local data, one JSON document per storage key (diary, routines,
-- workout_logs, …). The newest write of a key wins; the app merges lists by
-- item id the first time a device syncs.
create table public.user_documents (
  user_id uuid not null references auth.users (id) on delete cascade,
  key text not null check (key ~ '^[a-z][a-z0-9_]{0,39}$'),
  value jsonb not null check (octet_length(value::text) <= 2000000),
  -- Milliseconds since epoch of the device write that produced this value.
  updated_ms bigint not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, key)
);

alter table public.user_documents enable row level security;

create policy "own documents: read" on public.user_documents
  for select using (user_id = auth.uid());
create policy "own documents: insert" on public.user_documents
  for insert with check (user_id = auth.uid());
create policy "own documents: update" on public.user_documents
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own documents: delete" on public.user_documents
  for delete using (user_id = auth.uid());

create function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger user_documents_touch
  before update on public.user_documents
  for each row execute function public.touch_updated_at();

-- ------------------------------------------------------------ consent log
-- Append-only proof of consent (GDPR Art. 7(1)). Nobody can edit or delete
-- a line through the API. It survives account deletion (Art. 17(3)(e)):
-- the user link is cleared, the subject email stays as the proof.
create table public.consent_events (
  id text primary key check (char_length(id) <= 80),
  user_id uuid references auth.users (id) on delete set null,
  at timestamptz not null,
  purpose text not null check (purpose in ('terms', 'privacy', 'healthData', 'photos', 'aiProcessing', 'marketing')),
  granted boolean not null,
  version text not null check (char_length(version) <= 40),
  source text not null check (char_length(source) <= 80),
  subject text check (char_length(subject) <= 320),
  recorded_at timestamptz not null default now()
);

create index consent_events_user on public.consent_events (user_id, at);

alter table public.consent_events enable row level security;

create policy "own consent: read" on public.consent_events
  for select using (user_id = auth.uid());
create policy "own consent: append" on public.consent_events
  for insert with check (user_id = auth.uid());

revoke update, delete, truncate on public.consent_events from anon, authenticated;
revoke all on public.user_documents from anon;
revoke all on public.profiles from anon;
revoke all on public.consent_events from anon;

-- ---------------------------------------------------------- sync writes
-- Upserts the caller's documents, keeping whichever copy is newer, so a
-- device that was offline can't overwrite a later change from another one.
-- Runs with the caller's rights: row level security still applies.
create function public.put_documents(docs jsonb) returns void
language sql security invoker set search_path = '' as $$
  insert into public.user_documents (user_id, key, value, updated_ms)
  select auth.uid(), d ->> 'key', d -> 'value', (d ->> 'updated_ms')::bigint
  from jsonb_array_elements(docs) as d
  on conflict (user_id, key) do update
    set value = excluded.value, updated_ms = excluded.updated_ms
    where public.user_documents.updated_ms <= excluded.updated_ms;
$$;

revoke execute on function public.put_documents(jsonb) from anon, public;
grant execute on function public.put_documents(jsonb) to authenticated;
