# Supabase Database Setup Guide

## 🔍 Current Situation

Your backend has logic that expects these database tables:
- ✅ `auth.users` (built-in Supabase table)
- ❌ `profiles` (custom table - MISSING)
- ❌ `_health_check` (health check table - MISSING)

## 📋 Required SQL Scripts to Run

You need to run these SQL scripts in your Supabase SQL Editor to create the missing tables and functions.

### **Step 1: Create the profiles table and basic setup**

```sql
-- Create profiles table
CREATE TABLE profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  full_name TEXT,
  bio TEXT,
  phone_number TEXT,
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Enable Row Level Security (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Create function to handle new user creation
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name)
  VALUES (new.id, new.raw_user_meta_data->>'full_name');
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger for new user creation
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION public.set_current_timestamp_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = TIMEZONE('utc'::text, NOW());
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION set_current_timestamp_updated_at();
```

### **Step 2: Add OAuth support to profiles table**

```sql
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
```

### **Step 3: Create health check table**

```sql
-- Create health check table for monitoring
CREATE TABLE _health_check (
  id SERIAL PRIMARY KEY,
  status TEXT DEFAULT 'healthy',
  checked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert initial health check record
INSERT INTO _health_check (status) VALUES ('healthy');

-- This table doesn't need RLS as it's just for health monitoring
```

### **Step 4: Create avatar storage bucket**

```sql
-- Create avatars bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', true);

-- Create storage policies
CREATE POLICY "Avatar images are publicly accessible"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'avatars');

CREATE POLICY "Users can upload own avatar"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can update own avatar"
  ON storage.objects FOR UPDATE
  USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can delete own avatar"
  ON storage.objects FOR DELETE
  USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
```

## 🚀 How to Apply These Scripts

1. **Go to your Supabase Dashboard**
   - Open [supabase.com](https://supabase.com)
   - Select your project

2. **Open SQL Editor**
   - Click on "SQL Editor" in the sidebar
   - Click "New Query"

3. **Run Each Step**
   - Copy and paste **Step 1** SQL, click "Run"
   - Copy and paste **Step 2** SQL, click "Run"  
   - Copy and paste **Step 3** SQL, click "Run"
   - Copy and paste **Step 4** SQL, click "Run"

4. **Verify Tables Created**
   - Go to "Table Editor" in sidebar
   - You should see `profiles` and `_health_check` tables

## ✅ After Running the Scripts

Your backend will have all the required database tables and your API endpoints will work properly:

- `/api/health/detailed` ✅ (uses `_health_check` table)
- `/api/users/profile` ✅ (uses `profiles` table)
- `/api/auth/google` ✅ (creates users with OAuth provider info)

## 🔧 Alternative: Auto-Setup Script

I can also create a single combined script if you prefer to run everything at once. Let me know if you'd like that option!