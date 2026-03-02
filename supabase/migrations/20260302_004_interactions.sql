-- BoiShelf Database Schema - User Interactions
-- This migration sets up favorites, reviews, and ratings tables

-- ============================================================
-- FAVORITES TABLE
-- ============================================================
create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  book_id uuid not null references public.books(id) on delete cascade,
  created_at timestamp with time zone default now(),
  unique(user_id, book_id)
);

-- Add indexes
create index if not exists idx_favorites_user_id on public.favorites(user_id);
create index if not exists idx_favorites_book_id on public.favorites(book_id);

-- ============================================================
-- REVIEWS TABLE
-- ============================================================
create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  book_id uuid not null references public.books(id) on delete cascade,
  rating integer check (rating >= 1 and rating <= 5),
  title text,
  comment text,
  helpful_count integer default 0,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  unique(user_id, book_id)
);

-- Add indexes
create index if not exists idx_reviews_user_id on public.reviews(user_id);
create index if not exists idx_reviews_book_id on public.reviews(book_id);
create index if not exists idx_reviews_rating on public.reviews(rating);
create index if not exists idx_reviews_created_at on public.reviews(created_at desc);

-- ============================================================
-- SELLER REVIEWS TABLE
-- ============================================================
create table if not exists public.seller_reviews (
  id uuid primary key default gen_random_uuid(),
  reviewer_id uuid not null references auth.users(id) on delete cascade,
  seller_id uuid not null references auth.users(id) on delete cascade,
  rating integer check (rating >= 1 and rating <= 5),
  comment text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Add indexes
create index if not exists idx_seller_reviews_reviewer_id on public.seller_reviews(reviewer_id);
create index if not exists idx_seller_reviews_seller_id on public.seller_reviews(seller_id);
create index if not exists idx_seller_reviews_rating on public.seller_reviews(rating);

-- ============================================================
-- SEARCH HISTORY TABLE
-- ============================================================
create table if not exists public.search_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  query text not null,
  created_at timestamp with time zone default now()
);

-- Add indexes
create index if not exists idx_search_history_user_id on public.search_history(user_id);
create index if not exists idx_search_history_created_at on public.search_history(created_at desc);

-- ============================================================
-- RLS POLICIES FOR FAVORITES
-- ============================================================
alter table public.favorites enable row level security;

create policy "Users can view favorites" 
  on public.favorites for select using (auth.uid() = user_id or true);

create policy "Users can manage their own favorites" 
  on public.favorites for all using (auth.uid() = user_id);

-- ============================================================
-- RLS POLICIES FOR REVIEWS
-- ============================================================
alter table public.reviews enable row level security;

create policy "Anyone can view reviews" 
  on public.reviews for select using (deleted_at is null);

create policy "Users can create reviews" 
  on public.reviews for insert with check (auth.uid() = user_id);

create policy "Users can update their own reviews" 
  on public.reviews for update using (auth.uid() = user_id);

create policy "Users can delete their own reviews" 
  on public.reviews for delete using (auth.uid() = user_id);

-- ============================================================
-- RLS POLICIES FOR SELLER REVIEWS
-- ============================================================
alter table public.seller_reviews enable row level security;

create policy "Anyone can view seller reviews" 
  on public.seller_reviews for select using (true);

create policy "Users can write reviews" 
  on public.seller_reviews for insert with check (auth.uid() = reviewer_id);

-- ============================================================
-- RLS POLICIES FOR SEARCH HISTORY
-- ============================================================
alter table public.search_history enable row level security;

create policy "Users can view own search history" 
  on public.search_history for select using (auth.uid() = user_id);

create policy "Users can add to search history" 
  on public.search_history for insert with check (auth.uid() = user_id);

-- ============================================================
-- TRIGGERS
-- ============================================================
create trigger update_reviews_updated_at before update on public.reviews
  for each row execute function public.update_updated_at_column();

create trigger update_seller_reviews_updated_at before update on public.seller_reviews
  for each row execute function public.update_updated_at_column();
