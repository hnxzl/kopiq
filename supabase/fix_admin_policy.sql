-- =====================================================
-- FIX ADMIN POLICY untuk KopiQ
-- Jalankan SQL ini di Supabase SQL Editor
-- =====================================================

-- OPSI 1: Update role admin di profiles table
-- (Jalankan ini setelah admin@gmail.com sudah register)
UPDATE profiles 
SET role = 'admin' 
WHERE email = 'admin@gmail.com';

-- =====================================================
-- OPSI 2 (Alternatif): Ganti policy untuk check by email
-- Jika opsi 1 tidak work, jalankan ini:
-- =====================================================

-- Drop existing policies
DROP POLICY IF EXISTS "Only admins can insert products" ON products;
DROP POLICY IF EXISTS "Only admins can update products" ON products;
DROP POLICY IF EXISTS "Only admins can delete products" ON products;

-- Create new policies yang check by email
CREATE POLICY "Only admins can insert products" ON products
  FOR INSERT WITH CHECK (
    auth.jwt() ->> 'email' = 'admin@gmail.com'
    OR EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

CREATE POLICY "Only admins can update products" ON products
  FOR UPDATE USING (
    auth.jwt() ->> 'email' = 'admin@gmail.com'
    OR EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

CREATE POLICY "Only admins can delete products" ON products
  FOR DELETE USING (
    auth.jwt() ->> 'email' = 'admin@gmail.com'
    OR EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

-- =====================================================
-- FIX STORAGE POLICY untuk coffee-images bucket
-- =====================================================

-- Drop existing storage policies for coffee-images
DROP POLICY IF EXISTS "Only admins can upload coffee images" ON storage.objects;
DROP POLICY IF EXISTS "Only admins can update coffee images" ON storage.objects;
DROP POLICY IF EXISTS "Only admins can delete coffee images" ON storage.objects;

-- Create new storage policies
CREATE POLICY "Only admins can upload coffee images" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'coffee-images' 
    AND (
      auth.jwt() ->> 'email' = 'admin@gmail.com'
      OR EXISTS (
        SELECT 1 FROM profiles 
        WHERE profiles.id = auth.uid() 
        AND profiles.role = 'admin'
      )
    )
  );

CREATE POLICY "Only admins can update coffee images" ON storage.objects
  FOR UPDATE USING (
    bucket_id = 'coffee-images'
    AND (
      auth.jwt() ->> 'email' = 'admin@gmail.com'
      OR EXISTS (
        SELECT 1 FROM profiles 
        WHERE profiles.id = auth.uid() 
        AND profiles.role = 'admin'
      )
    )
  );

CREATE POLICY "Only admins can delete coffee images" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'coffee-images'
    AND (
      auth.jwt() ->> 'email' = 'admin@gmail.com'
      OR EXISTS (
        SELECT 1 FROM profiles 
        WHERE profiles.id = auth.uid() 
        AND profiles.role = 'admin'
      )
    )
  );

-- Verify admin user
SELECT id, email, role FROM profiles WHERE email = 'admin@gmail.com';
