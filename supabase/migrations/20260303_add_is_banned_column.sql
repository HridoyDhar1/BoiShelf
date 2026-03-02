-- Add is_banned column to user_profiles table
-- This was expected by the auth service

ALTER TABLE public.user_profiles 
ADD COLUMN IF NOT EXISTS is_banned boolean DEFAULT false;

-- Create index for better performance
CREATE INDEX IF NOT EXISTS idx_user_profiles_is_banned ON public.user_profiles(is_banned);
