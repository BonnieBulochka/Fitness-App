-- Community recipes: recipes users choose to share, visible to everyone who
-- uses the app (guests included). Only the author can change or delete theirs.
-- Three reports from different users hide a recipe until it is reviewed.

create table public.community_recipes (
  id text primary key check (char_length(id) <= 80),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  author text not null check (char_length(author) between 1 and 80),
  recipe jsonb not null check (pg_column_size(recipe) <= 20000),
  photo_url text check (char_length(photo_url) <= 500),
  hidden boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index community_recipes_recent on public.community_recipes (created_at desc) where not hidden;

alter table public.community_recipes enable row level security;

create policy "community recipes: read" on public.community_recipes
  for select using (not hidden or user_id = auth.uid());
create policy "community recipes: share" on public.community_recipes
  for insert with check (user_id = auth.uid());
create policy "community recipes: edit own" on public.community_recipes
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "community recipes: delete own" on public.community_recipes
  for delete using (user_id = auth.uid());

grant select on public.community_recipes to anon, authenticated;
grant insert (id, user_id, author, recipe, photo_url) on public.community_recipes to authenticated;
-- Authors edit the recipe, never the moderation flag.
grant update (author, recipe, photo_url, updated_at) on public.community_recipes to authenticated;
grant delete on public.community_recipes to authenticated;

-- Reports: anyone signed in can report; nobody reads them through the API.
create table public.recipe_reports (
  id bigint generated always as identity primary key,
  recipe_id text not null references public.community_recipes (id) on delete cascade,
  reporter uuid not null default auth.uid() references auth.users (id) on delete cascade,
  reason text not null default '' check (char_length(reason) <= 500),
  created_at timestamptz not null default now(),
  unique (recipe_id, reporter)
);

alter table public.recipe_reports enable row level security;
create policy "reports: add" on public.recipe_reports for insert with check (reporter = auth.uid());
grant insert (recipe_id, reason) on public.recipe_reports to authenticated;

create function public.hide_reported_recipe() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.recipe_reports where recipe_id = new.recipe_id) >= 3 then
    update public.community_recipes set hidden = true where id = new.recipe_id;
  end if;
  return new;
end $$;

create trigger recipe_reports_hide
  after insert on public.recipe_reports
  for each row execute function public.hide_reported_recipe();

revoke truncate on public.community_recipes, public.recipe_reports from anon, authenticated;

-- Pictures of shared recipes: public to read, each user writes only into
-- their own folder (<user id>/<recipe id>.jpg), at most 2 MB, JPEG only.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('recipe-photos', 'recipe-photos', true, 2097152, array['image/jpeg'])
on conflict (id) do nothing;

create policy "recipe photos: upload own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'recipe-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "recipe photos: replace own" on storage.objects
  for update to authenticated
  using (bucket_id = 'recipe-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "recipe photos: delete own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'recipe-photos' and (storage.foldername(name))[1] = auth.uid()::text);
