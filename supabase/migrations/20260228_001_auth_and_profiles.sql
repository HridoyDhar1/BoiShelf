-- BoiShelf Database Schema - Auth & User Profiles
-- This migration sets up user authentication and profile tables

-- Enable required extensions
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ============================================================
-- USER PROFILES TABLE
-- ============================================================
create table if not exists public.user_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  name text not null,
  email text not null unique,
  phone text,
  gender text,
  birth text,
  image_url text,
  location text,
  bio text,
  is_seller boolean default false,
  seller_rating float default 0,
  total_sales integer default 0,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone
);

-- Add indexes for user profiles
create index if not exists idx_user_profiles_user_id on public.user_profiles(user_id);
create index if not exists idx_user_profiles_email on public.user_profiles(email);
create index if not exists idx_user_profiles_is_seller on public.user_profiles(is_seller);

-- ============================================================
-- SELLER PROFILES TABLE
-- ============================================================
create table if not exists public.seller_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  shop_name text not null,
  shop_description text,
  shop_image_url text,
  verification_status text default 'pending',
  verified_at timestamp with time zone,
  rating float default 0,
  total_sales integer default 0,
  response_time_hours integer default 24,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Add indexes
create index if not exists idx_seller_profiles_user_id on public.seller_profiles(user_id);
create index if not exists idx_seller_profiles_verification_status on public.seller_profiles(verification_status);

-- ============================================================
-- RLS POLICIES FOR USER PROFILES
-- ============================================================
alter table public.user_profiles enable row level security;

create policy "Users can view any profile" 
  on public.user_profiles for select using (true);

create policy "Users can update their own profile" 
  on public.user_profiles for update using (auth.uid() = user_id);

create policy "Users can insert their own profile" 
  on public.user_profiles for insert with check (auth.uid() = user_id);

-- ============================================================
-- RLS POLICIES FOR SELLER PROFILES
-- ============================================================
alter table public.seller_profiles enable row level security;

create policy "Anyone can view seller profiles" 
  on public.seller_profiles for select using (true);

create policy "Users can update their own seller profile" 
  on public.seller_profiles for update using (auth.uid() = user_id);

create policy "Sellers can insert their own profile" 
  on public.seller_profiles for insert with check (auth.uid() = user_id);

-- ============================================================
-- TRIGGER FOR UPDATED_AT
-- ============================================================
create or replace function public.update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger update_user_profiles_updated_at before update on public.user_profiles
  for each row execute function public.update_updated_at_column();

create trigger update_seller_profiles_updated_at before update on public.seller_profiles
  for each row execute function public.update_updated_at_column();
