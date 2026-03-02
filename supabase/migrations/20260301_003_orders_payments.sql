-- BoiShelf Database Schema - Orders & Transactions
-- This migration sets up orders and transaction tables

-- ============================================================
-- ORDERS TABLE
-- ============================================================
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  buyer_id uuid not null references auth.users(id) on delete cascade,
  seller_id uuid not null references auth.users(id) on delete cascade,
  book_id uuid not null references public.books(id) on delete restrict,
  quantity integer default 1 not null,
  total_amount decimal(10, 2) not null,
  currency text default 'USD',
  status text default 'pending',
  payment_method text,
  delivery_address text,
  delivery_city text,
  delivery_state text,
  delivery_zip text,
  delivery_country text,
  shipping_cost decimal(10, 2) default 0,
  estimated_delivery timestamp with time zone,
  actual_delivery timestamp with time zone,
  notes text,
  buyer_rating float,
  buyer_review text,
  seller_rating float,
  seller_review text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone
);

-- Add indexes
create index if not exists idx_orders_buyer_id on public.orders(buyer_id);
create index if not exists idx_orders_seller_id on public.orders(seller_id);
create index if not exists idx_orders_book_id on public.orders(book_id);
create index if not exists idx_orders_status on public.orders(status);
create index if not exists idx_orders_created_at on public.orders(created_at desc);

-- ============================================================
-- ORDER HISTORY TABLE
-- ============================================================
create table if not exists public.order_history (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  status text not null,
  comment text,
  created_at timestamp with time zone default now()
);

-- Add indexes
create index if not exists idx_order_history_order_id on public.order_history(order_id);

-- ============================================================
-- PAYMENTS TABLE
-- ============================================================
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  amount decimal(10, 2) not null,
  currency text default 'USD',
  payment_method text not null,
  payment_status text default 'pending',
  transaction_id text,
  payment_provider text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Add indexes
create index if not exists idx_payments_order_id on public.payments(order_id);
create index if not exists idx_payments_payment_status on public.payments(payment_status);

-- ============================================================
-- RLS POLICIES FOR ORDERS
-- ============================================================
alter table public.orders enable row level security;

create policy "Users can view their own orders" 
  on public.orders for select using (auth.uid() = buyer_id or auth.uid() = seller_id);

create policy "Buyers can create orders" 
  on public.orders for insert with check (auth.uid() = buyer_id);

create policy "Buyers can update their own orders" 
  on public.orders for update using (auth.uid() = buyer_id or auth.uid() = seller_id);

-- ============================================================
-- RLS POLICIES FOR PAYMENTS
-- ============================================================
alter table public.payments enable row level security;

create policy "Users can view payments for their orders" 
  on public.payments for select using (
    exists(
      select 1 from public.orders 
      where orders.id = payments.order_id 
      and (orders.buyer_id = auth.uid() or orders.seller_id = auth.uid())
    )
  );

-- ============================================================
-- TRIGGER FOR ORDERS UPDATED_AT
-- ============================================================
create trigger update_orders_updated_at before update on public.orders
  for each row execute function public.update_updated_at_column();

create trigger update_payments_updated_at before update on public.payments
  for each row execute function public.update_updated_at_column();
