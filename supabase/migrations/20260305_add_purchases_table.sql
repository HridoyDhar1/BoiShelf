-- BoiShelf Database Schema - Purchases/Orders
-- This migration adds the purchases table for tracking book orders

-- ============================================================
-- PURCHASES TABLE (Order Records)
-- ============================================================
create table if not exists public.purchases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  book_id text not null,
  book_name text,
  seller_id uuid references auth.users(id) on delete set null,
  quantity integer default 1,
  price_per_unit decimal(10, 2),
  total_amount decimal(10, 2),
  payment_method text,
  status text default 'pending', -- pending, completed, cancelled, shipped
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  delivered_at timestamp with time zone
);

-- Add indexes for performance
create index if not exists idx_purchases_user_id on public.purchases(user_id);
create index if not exists idx_purchases_seller_id on public.purchases(seller_id);
create index if not exists idx_purchases_book_id on public.purchases(book_id);
create index if not exists idx_purchases_status on public.purchases(status);
create index if not exists idx_purchases_created_at on public.purchases(created_at desc);

-- ============================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================

-- Enable RLS on purchases table
alter table public.purchases enable row level security;

-- Policy: Users can only view their own purchases
create policy "Users can view their own purchases"
  on public.purchases
  for select
  using (auth.uid() = user_id);

-- Policy: Users can insert their own purchases
create policy "Users can insert their own purchases"
  on public.purchases
  for insert
  with check (auth.uid() = user_id);

-- Policy: Sellers can view purchases of their books
create policy "Sellers can view purchases of their books"
  on public.purchases
  for select
  using (auth.uid() = seller_id);

-- Policy: Admin can view all purchases (if needed)
-- create policy "Admins can view all purchases"
--   on public.purchases
--   for select
--   using (
--     exists (
--       select 1 from public.user_profiles
--       where user_profiles.user_id = auth.uid()
--       and user_profiles.is_admin = true
--     )
--   );
