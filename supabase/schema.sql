-- =====================================================
-- KopiQ Database Schema untuk Supabase
-- Jalankan SQL ini di Supabase SQL Editor
-- =====================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- DROP EXISTING POLICIES (untuk reset)
-- Hanya drop jika tabel sudah ada
-- =====================================================

-- Drop storage policies (storage.objects selalu ada)
DROP POLICY IF EXISTS "Anyone can view coffee images" ON storage.objects;
DROP POLICY IF EXISTS "Only admins can upload coffee images" ON storage.objects;
DROP POLICY IF EXISTS "Only admins can update coffee images" ON storage.objects;
DROP POLICY IF EXISTS "Only admins can delete coffee images" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can view story images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload story images" ON storage.objects;
DROP POLICY IF EXISTS "Users can update own story images" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own story images" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can view profile images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload profile images" ON storage.objects;
DROP POLICY IF EXISTS "Users can update own profile images" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own profile images" ON storage.objects;

-- Conditional drop policies using DO block
DO $$ 
BEGIN
  -- Drop story_likes policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'story_likes') THEN
    DROP POLICY IF EXISTS "Story likes are viewable by everyone" ON story_likes;
    DROP POLICY IF EXISTS "Authenticated users can like stories" ON story_likes;
    DROP POLICY IF EXISTS "Users can unlike (delete own likes)" ON story_likes;
  END IF;

  -- Drop story_comments policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'story_comments') THEN
    DROP POLICY IF EXISTS "Story comments are viewable by everyone" ON story_comments;
    DROP POLICY IF EXISTS "Authenticated users can comment" ON story_comments;
    DROP POLICY IF EXISTS "Users can delete own comments" ON story_comments;
  END IF;

  -- Drop notifications policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'notifications') THEN
    DROP POLICY IF EXISTS "Users can view own notifications" ON notifications;
    DROP POLICY IF EXISTS "System can create notifications" ON notifications;
    DROP POLICY IF EXISTS "Users can update own notifications" ON notifications;
  END IF;

  -- Drop stories policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'stories') THEN
    DROP POLICY IF EXISTS "Stories are viewable by everyone" ON stories;
    DROP POLICY IF EXISTS "All authenticated users can view own stories" ON stories;
    DROP POLICY IF EXISTS "All authenticated users can create stories" ON stories;
    DROP POLICY IF EXISTS "Users can update own stories" ON stories;
    DROP POLICY IF EXISTS "Users can delete own stories" ON stories;
  END IF;

  -- Drop order_items policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'order_items') THEN
    DROP POLICY IF EXISTS "Users can view own order items" ON order_items;
    DROP POLICY IF EXISTS "Users can insert own order items" ON order_items;
  END IF;

  -- Drop orders policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'orders') THEN
    DROP POLICY IF EXISTS "Users can view own orders" ON orders;
    DROP POLICY IF EXISTS "Users can create own orders" ON orders;
    DROP POLICY IF EXISTS "Only admins can update orders" ON orders;
  END IF;

  -- Drop cart policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'cart') THEN
    DROP POLICY IF EXISTS "Users can view own cart" ON cart;
    DROP POLICY IF EXISTS "Users can add to own cart" ON cart;
    DROP POLICY IF EXISTS "Users can update own cart" ON cart;
    DROP POLICY IF EXISTS "Users can delete from own cart" ON cart;
  END IF;

  -- Drop products policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'products') THEN
    DROP POLICY IF EXISTS "Products are viewable by everyone" ON products;
    DROP POLICY IF EXISTS "Only admins can insert products" ON products;
    DROP POLICY IF EXISTS "Only admins can update products" ON products;
    DROP POLICY IF EXISTS "Only admins can delete products" ON products;
  END IF;

  -- Drop profiles policies
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'profiles') THEN
    DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON profiles;
    DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
    DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;
  END IF;
END $$;

-- =====================================================
-- 1. PROFILES TABLE (User dengan Role)
-- =====================================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  avatar_url TEXT,
  role TEXT DEFAULT 'customer' CHECK (role IN ('admin', 'customer')),
  phone TEXT,
  address TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Policies for profiles
CREATE POLICY "Public profiles are viewable by everyone" ON profiles
  FOR SELECT USING (true);

CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- =====================================================
-- 2. PRODUCTS TABLE (Produk Kopi)
-- =====================================================
CREATE TABLE IF NOT EXISTS products (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  origin TEXT NOT NULL,
  flavor TEXT NOT NULL,
  acidity TEXT DEFAULT 'Medium',
  image_url TEXT NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  description TEXT,
  rating DECIMAL(2,1) DEFAULT 4.5,
  stock INTEGER DEFAULT 100,
  category TEXT DEFAULT 'Arabica',
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE products ENABLE ROW LEVEL SECURITY;

-- Policies for products
CREATE POLICY "Products are viewable by everyone" ON products
  FOR SELECT USING (true);

CREATE POLICY "Only admins can insert products" ON products
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

CREATE POLICY "Only admins can update products" ON products
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

CREATE POLICY "Only admins can delete products" ON products
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

-- =====================================================
-- 3. CART TABLE (Keranjang Belanja)
-- =====================================================
CREATE TABLE IF NOT EXISTS cart (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  product_id UUID REFERENCES products(id) ON DELETE CASCADE NOT NULL,
  quantity INTEGER DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, product_id)
);

-- Enable RLS
ALTER TABLE cart ENABLE ROW LEVEL SECURITY;

-- Policies for cart
CREATE POLICY "Users can view own cart" ON cart
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can add to own cart" ON cart
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own cart" ON cart
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete from own cart" ON cart
  FOR DELETE USING (auth.uid() = user_id);

-- =====================================================
-- 4. ORDERS TABLE (Pesanan)
-- =====================================================
CREATE TABLE IF NOT EXISTS orders (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'shipped', 'delivered', 'cancelled')),
  notes TEXT,
  shipping_address TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Policies for orders
CREATE POLICY "Users can view own orders" ON orders
  FOR SELECT USING (
    auth.uid() = user_id OR
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

CREATE POLICY "Users can create own orders" ON orders
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Only admins can update orders" ON orders
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE profiles.id = auth.uid() 
      AND profiles.role = 'admin'
    )
  );

-- =====================================================
-- 5. ORDER_ITEMS TABLE (Item dalam Pesanan)
-- =====================================================
CREATE TABLE IF NOT EXISTS order_items (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE NOT NULL,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  quantity INTEGER NOT NULL,
  price_at_order DECIMAL(12,2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Policies for order_items
CREATE POLICY "Users can view own order items" ON order_items
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM orders 
      WHERE orders.id = order_items.order_id 
      AND (orders.user_id = auth.uid() OR
           EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role = 'admin'))
    )
  );

CREATE POLICY "Users can insert own order items" ON order_items
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM orders 
      WHERE orders.id = order_items.order_id 
      AND orders.user_id = auth.uid()
    )
  );

-- =====================================================
-- 6. STORIES TABLE (Stories seperti Instagram - User Sharing)
-- =====================================================
CREATE TABLE IF NOT EXISTS stories (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  image_url TEXT NOT NULL,
  caption TEXT,
  expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '24 hours'),
  is_active BOOLEAN DEFAULT true,
  view_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE stories ENABLE ROW LEVEL SECURITY;

-- Policies for stories (ALL authenticated users can create)
CREATE POLICY "Stories are viewable by everyone" ON stories
  FOR SELECT USING (is_active = true AND expires_at > NOW());

CREATE POLICY "All authenticated users can view own stories" ON stories
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "All authenticated users can create stories" ON stories
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own stories" ON stories
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own stories" ON stories
  FOR DELETE USING (auth.uid() = user_id);

-- =====================================================
-- 6.1 STORY_LIKES TABLE (Like pada Stories)
-- =====================================================
CREATE TABLE IF NOT EXISTS story_likes (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  story_id UUID REFERENCES stories(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(story_id, user_id)
);

-- Enable RLS
ALTER TABLE story_likes ENABLE ROW LEVEL SECURITY;

-- Policies for story_likes
CREATE POLICY "Story likes are viewable by everyone" ON story_likes
  FOR SELECT USING (true);

CREATE POLICY "Authenticated users can like stories" ON story_likes
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can unlike (delete own likes)" ON story_likes
  FOR DELETE USING (auth.uid() = user_id);

-- =====================================================
-- 6.2 STORY_COMMENTS TABLE (Comments pada Stories)
-- =====================================================
CREATE TABLE IF NOT EXISTS story_comments (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  story_id UUID REFERENCES stories(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE story_comments ENABLE ROW LEVEL SECURITY;

-- Policies for story_comments
CREATE POLICY "Story comments are viewable by everyone" ON story_comments
  FOR SELECT USING (true);

CREATE POLICY "Authenticated users can comment" ON story_comments
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own comments" ON story_comments
  FOR DELETE USING (auth.uid() = user_id);

-- =====================================================
-- 6.3 NOTIFICATIONS TABLE (Notifikasi untuk Like/Comment)
-- =====================================================
CREATE TABLE IF NOT EXISTS notifications (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  from_user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('like', 'comment', 'follow', 'order')),
  reference_id UUID, -- story_id, order_id, etc
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Policies for notifications
CREATE POLICY "Users can view own notifications" ON notifications
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "System can create notifications" ON notifications
  FOR INSERT WITH CHECK (true);

CREATE POLICY "Users can update own notifications" ON notifications
  FOR UPDATE USING (auth.uid() = user_id);

-- =====================================================
-- 7. FUNCTIONS
-- =====================================================

-- Function untuk increment story view count
CREATE OR REPLACE FUNCTION increment_story_view(story_id UUID)
RETURNS void AS $$
BEGIN
  UPDATE stories 
  SET view_count = view_count + 1 
  WHERE id = story_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function untuk create notification saat like story
CREATE OR REPLACE FUNCTION notify_story_like()
RETURNS trigger AS $$
DECLARE
  story_owner_id UUID;
  liker_name TEXT;
BEGIN
  -- Get story owner
  SELECT user_id INTO story_owner_id FROM stories WHERE id = NEW.story_id;
  
  -- Don't notify if user likes their own story
  IF story_owner_id = NEW.user_id THEN
    RETURN NEW;
  END IF;
  
  -- Get liker's name
  SELECT full_name INTO liker_name FROM profiles WHERE id = NEW.user_id;
  
  -- Create notification
  INSERT INTO notifications (user_id, from_user_id, type, reference_id, message)
  VALUES (
    story_owner_id,
    NEW.user_id,
    'like',
    NEW.story_id,
    liker_name || ' menyukai story kamu'
  );
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger for story like notification
DROP TRIGGER IF EXISTS on_story_like ON story_likes;
CREATE TRIGGER on_story_like
  AFTER INSERT ON story_likes
  FOR EACH ROW EXECUTE FUNCTION notify_story_like();

-- Function untuk create notification saat comment story
CREATE OR REPLACE FUNCTION notify_story_comment()
RETURNS trigger AS $$
DECLARE
  story_owner_id UUID;
  commenter_name TEXT;
BEGIN
  -- Get story owner
  SELECT user_id INTO story_owner_id FROM stories WHERE id = NEW.story_id;
  
  -- Don't notify if user comments on their own story
  IF story_owner_id = NEW.user_id THEN
    RETURN NEW;
  END IF;
  
  -- Get commenter's name
  SELECT full_name INTO commenter_name FROM profiles WHERE id = NEW.user_id;
  
  -- Create notification
  INSERT INTO notifications (user_id, from_user_id, type, reference_id, message)
  VALUES (
    story_owner_id,
    NEW.user_id,
    'comment',
    NEW.story_id,
    commenter_name || ' mengomentari story kamu: "' || LEFT(NEW.content, 50) || '"'
  );
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger for story comment notification
DROP TRIGGER IF EXISTS on_story_comment ON story_comments;
CREATE TRIGGER on_story_comment
  AFTER INSERT ON story_comments
  FOR EACH ROW EXECUTE FUNCTION notify_story_comment();

-- Function untuk auto-create profile saat user signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'User'),
    'customer'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger untuk auto-create profile
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- =====================================================
-- 8. SAMPLE DATA (Opsional - untuk testing)
-- =====================================================

-- Insert sample products (uncomment jika perlu)
/*
INSERT INTO products (name, origin, flavor, acidity, image_url, price, description, category) VALUES
('Arabica Gayo Premium', 'Aceh, Indonesia', 'Chocolate, Caramel, Fruity', 'Medium', 'https://placehold.co/400x400/3B2F2F/FFFFFF?text=Arabica+Gayo', 75000, 'Kopi arabica premium dari dataran tinggi Gayo dengan cita rasa cokelat dan karamel yang khas.', 'Arabica'),
('Robusta Lampung', 'Lampung, Indonesia', 'Bold, Earthy, Nutty', 'Low', 'https://placehold.co/400x400/3B2F2F/FFFFFF?text=Robusta+Lampung', 45000, 'Robusta berkualitas tinggi dengan rasa bold dan earthy yang kuat.', 'Robusta'),
('Java Specialty', 'Jawa Timur, Indonesia', 'Sweet, Floral, Citrus', 'High', 'https://placehold.co/400x400/3B2F2F/FFFFFF?text=Java+Specialty', 95000, 'Specialty coffee dari Jawa dengan profil rasa floral dan citrus yang unik.', 'Specialty'),
('Toraja Kalosi', 'Sulawesi, Indonesia', 'Spicy, Herbal, Dark Chocolate', 'Medium', 'https://placehold.co/400x400/3B2F2F/FFFFFF?text=Toraja+Kalosi', 85000, 'Kopi eksotis dari Toraja dengan sentuhan rempah dan dark chocolate.', 'Arabica'),
('Flores Bajawa', 'NTT, Indonesia', 'Sweet, Vanilla, Brown Sugar', 'Low', 'https://placehold.co/400x400/3B2F2F/FFFFFF?text=Flores+Bajawa', 80000, 'Single origin dari Flores dengan rasa manis alami seperti brown sugar.', 'Specialty');
*/

-- =====================================================
-- STORAGE BUCKETS & POLICIES
-- Buat buckets ini di Supabase Storage:
-- 1. coffee-images (public)
-- 2. story-images (public)
-- 3. profile-images (public)
-- =====================================================

-- Buat bucket (jalankan di SQL editor atau melalui Dashboard)
INSERT INTO storage.buckets (id, name, public) 
VALUES ('coffee-images', 'coffee-images', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public) 
VALUES ('story-images', 'story-images', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public) 
VALUES ('profile-images', 'profile-images', true)
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- STORAGE POLICIES: coffee-images bucket
-- Hanya admin yang bisa upload/delete, semua bisa view
-- =====================================================

-- Policy: Semua orang bisa melihat gambar kopi
CREATE POLICY "Anyone can view coffee images"
ON storage.objects FOR SELECT
USING (bucket_id = 'coffee-images');

-- Policy: Hanya admin yang bisa upload gambar kopi
CREATE POLICY "Only admins can upload coffee images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'coffee-images' AND
  EXISTS (
    SELECT 1 FROM profiles 
    WHERE profiles.id = auth.uid() 
    AND profiles.role = 'admin'
  )
);

-- Policy: Hanya admin yang bisa update gambar kopi
CREATE POLICY "Only admins can update coffee images"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'coffee-images' AND
  EXISTS (
    SELECT 1 FROM profiles 
    WHERE profiles.id = auth.uid() 
    AND profiles.role = 'admin'
  )
);

-- Policy: Hanya admin yang bisa delete gambar kopi
CREATE POLICY "Only admins can delete coffee images"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'coffee-images' AND
  EXISTS (
    SELECT 1 FROM profiles 
    WHERE profiles.id = auth.uid() 
    AND profiles.role = 'admin'
  )
);

-- =====================================================
-- STORAGE POLICIES: story-images bucket
-- User login bisa upload untuk story mereka, semua bisa view
-- =====================================================

-- Policy: Semua orang bisa melihat gambar story
CREATE POLICY "Anyone can view story images"
ON storage.objects FOR SELECT
USING (bucket_id = 'story-images');

-- Policy: User yang login bisa upload gambar story
CREATE POLICY "Authenticated users can upload story images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'story-images' AND
  auth.role() = 'authenticated'
);

-- Policy: User bisa update gambar story miliknya (berdasarkan path)
-- Path format: {user_id}/{filename}
CREATE POLICY "Users can update own story images"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'story-images' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Policy: User bisa delete gambar story miliknya
CREATE POLICY "Users can delete own story images"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'story-images' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- =====================================================
-- STORAGE POLICIES: profile-images bucket
-- User bisa upload/manage foto profil mereka sendiri
-- =====================================================

-- Policy: Semua orang bisa melihat gambar profil
CREATE POLICY "Anyone can view profile images"
ON storage.objects FOR SELECT
USING (bucket_id = 'profile-images');

-- Policy: User yang login bisa upload gambar profil
CREATE POLICY "Authenticated users can upload profile images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'profile-images' AND
  auth.role() = 'authenticated'
);

-- Policy: User bisa update gambar profil miliknya
-- Path format: {user_id}/{filename}
CREATE POLICY "Users can update own profile images"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'profile-images' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Policy: User bisa delete gambar profil miliknya
CREATE POLICY "Users can delete own profile images"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'profile-images' AND
  auth.uid()::text = (storage.foldername(name))[1]
);
