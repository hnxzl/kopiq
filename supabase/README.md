# KopiQ - Setup Supabase

## 📋 Langkah-langkah Setup Supabase

### 1. Buat Project Supabase

1. Buka [supabase.com](https://supabase.com) dan login/register
2. Klik "New Project"
3. Isi nama project: `kopiq`
4. Pilih region terdekat (Singapore recommended)
5. Set database password (simpan baik-baik!)
6. Klik "Create new project"

### 2. Konfigurasi API Keys

1. Di Supabase Dashboard, pergi ke **Settings > API**
2. Copy **Project URL** dan **anon/public key**
3. Buka file `lib/config/supabase_config.dart`
4. Ganti nilai-nilai berikut:

```dart
static const String supabaseUrl = 'https://YOUR_PROJECT_ID.supabase.co';
static const String supabaseAnonKey = 'YOUR_ANON_KEY';
```

### 3. Buat Database Schema

1. Di Supabase Dashboard, pergi ke **SQL Editor**
2. Klik "New Query"
3. Copy seluruh isi file `supabase/schema.sql`
4. Paste ke SQL Editor
5. Klik "Run" untuk execute

### 4. Buat Storage Buckets

1. Di Supabase Dashboard, pergi ke **Storage**
2. Klik "Create a new bucket"
3. Buat 3 buckets:
   - `coffee-images` (centang "Public bucket")
   - `story-images` (centang "Public bucket")
   - `profile-images` (centang "Public bucket")

### 5. Konfigurasi Storage Policies

Untuk setiap bucket, tambahkan policy:

**Policy untuk SELECT (view):**

```sql
CREATE POLICY "Public Access" ON storage.objects
FOR SELECT USING (bucket_id = 'coffee-images');
```

**Policy untuk INSERT (upload) - hanya authenticated users:**

```sql
CREATE POLICY "Authenticated can upload" ON storage.objects
FOR INSERT WITH CHECK (
  bucket_id = 'coffee-images' AND
  auth.role() = 'authenticated'
);
```

**Policy untuk DELETE:**

```sql
CREATE POLICY "Authenticated can delete" ON storage.objects
FOR DELETE USING (
  bucket_id = 'coffee-images' AND
  auth.role() = 'authenticated'
);
```

Ulangi untuk bucket lainnya.

### 6. Buat Akun Admin

Setelah database ter-setup:

1. Register user baru melalui aplikasi
2. Di Supabase Dashboard, pergi ke **Table Editor > profiles**
3. Cari user yang baru dibuat
4. Edit kolom `role` menjadi `admin`
5. Save

### 7. Test Koneksi

Jalankan aplikasi:

```bash
flutter pub get
flutter run
```

---

## 📁 Struktur File Baru

```
lib/
├── config/
│   └── supabase_config.dart     # Konfigurasi Supabase
├── controllers/
│   ├── auth_controller.dart     # Autentikasi & user management
│   ├── product_controller.dart  # CRUD produk dengan Supabase
│   ├── supabase_cart_controller.dart  # Keranjang dengan Supabase
│   ├── story_controller.dart    # Stories management
│   └── order_controller.dart    # Orders management (Admin)
├── models/
│   ├── coffee_model.dart        # Model produk dengan fromJson/toJson
│   ├── user_model.dart          # Model user dengan role
│   ├── cart_model.dart          # Model keranjang
│   ├── order_model.dart         # Model pesanan
│   └── story_model.dart         # Model story
├── providers/
│   └── supabase_provider.dart   # SDK Supabase wrapper
├── pages/
│   ├── auth/
│   │   ├── login_page.dart
│   │   └── register_page.dart
│   ├── admin/
│   │   ├── admin_dashboard_page.dart
│   │   ├── add_product_page.dart
│   │   └── add_story_page.dart
│   ├── story_viewer_page.dart
│   ├── supabase_cart_page.dart
│   └── order_history_page.dart
└── main.dart                    # Entry point dengan Supabase init
```

---

## 🔐 Role System

### Customer

- Lihat produk
- Lihat stories dari semua user
- **Buat story sendiri untuk sharing pengalaman**
- Tambah ke keranjang
- Checkout & order
- Lihat riwayat pesanan

### Admin

- Semua fitur customer
- Tambah/edit/hapus produk
- Upload gambar produk ke Storage
- Kelola semua pesanan
- Update status pesanan

---

## 📸 Stories Feature (Instagram-style)

Stories adalah fitur untuk **SEMUA USER** (bukan hanya admin) untuk sharing pengalaman kopi mereka:

- User bisa upload foto dengan caption
- Story aktif selama 24 jam
- Tampil di homepage dengan circle avatar
- Tap untuk view fullscreen dengan progress bar
- Bisa delete story sendiri

---

## 🛒 Alur Kerja Aplikasi

### Customer Flow:

1. Register/Login
2. Browse produk di Home
3. Lihat story dari admin
4. Tambah produk ke keranjang
5. Checkout dengan alamat
6. Lihat status pesanan

### Admin Flow:

1. Login sebagai admin
2. Dashboard dengan statistik
3. Tambah produk baru + upload gambar
4. Buat story promosi
5. Kelola pesanan masuk
6. Update status pengiriman

---

## 🔧 Troubleshooting

### Error: "Invalid API Key"

- Pastikan API key di `supabase_config.dart` sudah benar
- Gunakan **anon/public key**, bukan service_role key

### Error: "Permission denied"

- Pastikan RLS policies sudah dibuat
- Check apakah user sudah login

### Gambar tidak tampil

- Pastikan bucket sudah dibuat dan public
- Check URL gambar di database

### Login gagal

- Pastikan email sudah dikonfirmasi
- Check password (minimal 6 karakter)

---

## 📱 Dependencies

```yaml
dependencies:
  get: ^4.6.6 # State management
  supabase_flutter: ^2.8.4 # Backend
  image_picker: ^1.1.2 # Upload gambar
  cached_network_image: ^3.4.1 # Cache gambar
  intl: ^0.20.2 # Format currency
  uuid: ^4.5.1 # Generate unique IDs
```

---

## 📞 Support

Jika ada masalah, cek:

1. Supabase Dashboard Logs
2. Flutter console output
3. Network tab di browser (untuk web)
