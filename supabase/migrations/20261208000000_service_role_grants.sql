-- Newer Supabase projects no longer grant service_role (the key the Edge
-- Functions use) access to new tables either. Without these grants
-- verify-purchase, apple-notifications and coach read no subscription and
-- cannot update premium: every account looked unsubscribed.
grant select, insert, update, delete on public.profiles to service_role;
grant select, insert, update, delete on public.store_subscriptions to service_role;
grant select, insert, update, delete on public.consent_events to service_role;
grant select, insert, update, delete on public.user_documents to service_role;
grant select, insert, update, delete on public.community_recipes to service_role;
grant select, insert, update, delete on public.recipe_reports to service_role;
