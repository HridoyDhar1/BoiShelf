-- BoiShelf Database Schema - Books Table
-- This migration sets up the books/products table

-- ============================================================
-- BOOKS TABLE
-- ============================================================
create table if not exists public.books (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  book_name text not null,
  description text,
  price decimal(10, 2) not null,
  currency text default 'USD',
  category text not null,
  condition text not null,
  location text,
  image_urls text[] default '{}',
  is_sold boolean default false,
  seller_name text,
  seller_image text,
  seller_rating float,
  total_views integer default 0,
  total_favorites integer default 0,
  isbn text,
  author text,
  publication_year integer,
  language text,
  pages integer,
  published_at timestamp with time zone default now(),
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone
);

-- Add indexes for books
create index if not exists idx_books_seller_id on public.books(seller_id);
create index if not exists idx_books_category on public.books(category);
create index if not exists idx_books_is_sold on public.books(is_sold);
create index if not exists idx_books_location on public.books(location);
create index if not exists idx_books_created_at on public.books(created_at desc);
create index if not exists idx_books_price on public.books(price);

-- ============================================================
-- BOOK IMAGES TABLE
-- ============================================================
create table if not exists public.book_images (
  id uuid primary key default gen_random_uuid(),
  book_id uuid not null references public.books(id) on delete cascade,
  image_url text not null,
  image_order integer default 0,
  created_at timestamp with time zone default now()
);

-- Add indexes
create index if not exists idx_book_images_book_id on public.book_images(book_id);

-- ============================================================
-- RLS POLICIES FOR BOOKS
-- ============================================================
alter table public.books enable row level security;

create policy "Anyone can view published books" 
  on public.books for select using (deleted_at is null);

create policy "Sellers can insert their own books" 
  on public.books for insert with check (auth.uid() = seller_id);

create policy "Sellers can update their own books" 
  on public.books for update using (auth.uid() = seller_id);

create policy "Sellers can delete their own books" 
  on public.books for delete using (auth.uid() = seller_id);

-- ============================================================
-- RLS POLICIES FOR BOOK IMAGES
-- ============================================================
alter table public.book_images enable row level security;

create policy "Anyone can view book images" 
  on public.book_images for select using (true);

create policy "Sellers can manage images of their books" 
  on public.book_images for all using (
    exists(
      select 1 from public.books 
      where books.id = book_images.book_id 
      and books.seller_id = auth.uid()
    )
  );

-- ============================================================
-- TRIGGER FOR BOOKS UPDATED_AT
-- ============================================================
create trigger update_books_updated_at before update on public.books
  for each row execute function public.update_updated_at_column();
