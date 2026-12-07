-- AI subscription bought in the App Store or Google Play ($7.99 / month).
-- Only the verify-purchase Edge Function (service role) writes here, after
-- checking the purchase with Apple or Google. Users can't read or change it.

alter table public.profiles add column premium_until timestamptz;

create table public.store_subscriptions (
  store text not null check (store in ('apple', 'google')),
  -- Apple: originalTransactionId. Google: the purchase token.
  original_id text not null check (char_length(original_id) <= 4096),
  user_id uuid not null references auth.users (id) on delete cascade,
  product_id text not null check (char_length(product_id) <= 200),
  expires_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (store, original_id)
);

create index store_subscriptions_user on public.store_subscriptions (user_id);

alter table public.store_subscriptions enable row level security;
-- No policies: nobody reaches this table through the API.
revoke all on public.store_subscriptions from anon, authenticated;
