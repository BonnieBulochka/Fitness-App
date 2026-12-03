-- Table rights for signed-in users.
-- Newer Supabase projects no longer grant the API roles access to new tables
-- automatically, so sync failed with 42501 (permission denied). Row level
-- security still limits every user to their own rows.

grant select, insert, update, delete on public.user_documents to authenticated;

-- Append-only: read and add, never edit or delete.
grant select, insert on public.consent_events to authenticated;

-- Read your profile; only the name can be changed.
grant select on public.profiles to authenticated;
grant update (display_name) on public.profiles to authenticated;

-- Nobody empties tables through the API.
revoke truncate on public.user_documents, public.consent_events, public.profiles from anon, authenticated;
