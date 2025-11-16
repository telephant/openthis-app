-- OAuth Migration for Google Sign-In Support
-- This extends the existing Supabase auth system to handle OAuth providers

-- The existing auth.users table automatically handles OAuth users
-- We need to extend our profiles table to handle OAuth-specific data

-- Add OAuth-related fields to profiles table
ALTER TABLE profiles 
ADD COLUMN provider TEXT DEFAULT 'email',
ADD COLUMN provider_id TEXT,
ADD COLUMN avatar_url_external TEXT;

-- Update the handle_new_user function to handle OAuth users
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  -- Extract provider information from raw_app_meta_data
  INSERT INTO public.profiles (
    id, 
    full_name, 
    provider,
    provider_id,
    avatar_url_external
  )
  VALUES (
    new.id, 
    COALESCE(
      new.raw_user_meta_data->>'full_name',
      new.raw_user_meta_data->>'name',
      split_part(new.email, '@', 1)
    ),
    COALESCE(new.raw_app_meta_data->>'provider', 'email'),
    new.raw_app_meta_data->>'sub',
    new.raw_user_meta_data->>'avatar_url'
  );
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Add index for faster provider lookups
CREATE INDEX IF NOT EXISTS idx_profiles_provider ON profiles(provider);
CREATE INDEX IF NOT EXISTS idx_profiles_provider_id ON profiles(provider, provider_id);

-- Add constraint to ensure provider_id is unique per provider
ALTER TABLE profiles 
ADD CONSTRAINT profiles_provider_id_unique 
UNIQUE (provider, provider_id);

-- Update RLS policies to work with OAuth users
-- (existing policies should continue to work as they use auth.uid())

-- Optional: Create a view for easy OAuth user identification
CREATE OR REPLACE VIEW oauth_users AS
SELECT 
  p.*,
  u.email,
  u.created_at as auth_created_at,
  u.last_sign_in_at,
  CASE 
    WHEN p.provider = 'email' THEN false 
    ELSE true 
  END as is_oauth_user
FROM profiles p
JOIN auth.users u ON p.id = u.id;

-- Grant select permission on the view
GRANT SELECT ON oauth_users TO authenticated;