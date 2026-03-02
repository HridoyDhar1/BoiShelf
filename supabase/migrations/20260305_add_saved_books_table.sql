-- BoiShelf Database Schema - Saved Books/Bookmarks
-- This migration adds the saved_books table for user bookmarks

-- ============================================================
-- SAVED BOOKS TABLE (User Bookmarks)
-- ============================================================
create table if not exists public.saved_books (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  book_id text not null,
  book_name text,
  saved_at timestamp with time zone default now(),
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  
  -- Ensure unique combination of user and book
  unique(user_id, book_id)
);

-- Add indexes for performance
create index if not exists idx_saved_books_user_id on public.saved_books(user_id);
create index if not exists idx_saved_books_book_id on public.saved_books(book_id);
create index if not exists idx_saved_books_user_book on public.saved_books(user_id, book_id);
create index if not exists idx_saved_books_created_at on public.saved_books(created_at desc);

-- ============================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================

-- Enable RLS on saved_books table
alter table public.saved_books enable row level security;

-- Policy: Users can only view their own saved books
create policy "Users can view their own saved books"
  on public.saved_books
  for select
  using (auth.uid() = user_id);

-- Policy: Users can insert their own saved books
create policy "Users can insert their own saved books"
  on public.saved_books
  for insert
  with check (auth.uid() = user_id);

-- Policy: Users can update their own saved books
create policy "Users can update their own saved books"
  on public.saved_books
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Policy: Users can delete their own saved books
create policy "Users can delete their own saved books"
  on public.saved_books
  for delete
  using (auth.uid() = user_id);
