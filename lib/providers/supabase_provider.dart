import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/coffee_model.dart';
import '../models/user_model.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../models/story_model.dart';

/// Provider untuk koneksi langsung ke SDK Supabase
/// Memisahkan logic database dari controller
class SupabaseProvider {
  final SupabaseClient _client = Supabase.instance.client;

  SupabaseClient get client => _client;

  // ==================== AUTH ====================

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Check if user logged in
  bool get isLoggedIn => currentUser != null;

  /// Sign up dengan email dan password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );

    // Create profile entry
    if (response.user != null) {
      await _client.from('profiles').insert({
        'id': response.user!.id,
        'email': email,
        'full_name': fullName,
        'role': 'customer',
      });
    }

    return response;
  }

  /// Sign in dengan email dan password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Get user profile
  Future<UserModel?> getUserProfile(String userId) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return UserModel.fromJson(response);
  }

  /// Update user profile
  Future<void> updateUserProfile(UserModel user) async {
    await _client.from('profiles').update(user.toJson()).eq('id', user.id);
  }

  // ==================== PRODUCTS ====================

  /// Fetch semua produk aktif
  Future<List<CoffeeModel>> fetchProducts() async {
    final response = await _client
        .from('products')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => CoffeeModel.fromJson(json))
        .toList();
  }

  /// Fetch produk by ID
  Future<CoffeeModel?> fetchProductById(String id) async {
    final response = await _client
        .from('products')
        .select()
        .eq('id', id)
        .single();
    return CoffeeModel.fromJson(response);
  }

  /// Fetch produk by category
  Future<List<CoffeeModel>> fetchProductsByCategory(String category) async {
    final response = await _client
        .from('products')
        .select()
        .eq('category', category)
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => CoffeeModel.fromJson(json))
        .toList();
  }

  /// Tambah produk baru (Admin only)
  Future<CoffeeModel> addProduct(CoffeeModel product) async {
    final response = await _client
        .from('products')
        .insert(product.toJson())
        .select()
        .single();
    return CoffeeModel.fromJson(response);
  }

  /// Update produk (Admin only)
  Future<void> updateProduct(CoffeeModel product) async {
    await _client
        .from('products')
        .update(product.toJson())
        .eq('id', product.id);
  }

  /// Hapus produk (soft delete - Admin only)
  Future<void> deleteProduct(String id) async {
    await _client.from('products').update({'is_active': false}).eq('id', id);
  }

  /// Hard delete produk (Admin only)
  Future<void> hardDeleteProduct(String id) async {
    await _client.from('products').delete().eq('id', id);
  }

  /// Update stock produk
  Future<void> updateProductStock(String productId, int newStock) async {
    await _client
        .from('products')
        .update({'stock': newStock})
        .eq('id', productId);
  }

  /// Decrease stock (for checkout)
  Future<void> decreaseStock(String productId, int quantity) async {
    final product = await fetchProductById(productId);
    if (product != null) {
      final newStock = product.stock - quantity;
      await updateProductStock(productId, newStock < 0 ? 0 : newStock);
    }
  }

  // ==================== FAVORITES ====================

  /// Fetch user favorites
  Future<List<CoffeeModel>> fetchFavorites(String userId) async {
    final response = await _client
        .from('favorites')
        .select('*, products(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .where((json) => json['products'] != null)
        .map((json) => CoffeeModel.fromJson(json['products']))
        .toList();
  }

  /// Add to favorites
  Future<void> addFavorite(String userId, String productId) async {
    await _client.from('favorites').insert({
      'user_id': userId,
      'product_id': productId,
    });
  }

  /// Remove from favorites
  Future<void> removeFavorite(String userId, String productId) async {
    await _client
        .from('favorites')
        .delete()
        .eq('user_id', userId)
        .eq('product_id', productId);
  }

  /// Check if product is favorite
  Future<bool> isFavorite(String userId, String productId) async {
    final response = await _client
        .from('favorites')
        .select()
        .eq('user_id', userId)
        .eq('product_id', productId)
        .maybeSingle();
    return response != null;
  }

  // ==================== STORAGE ====================

  /// Upload gambar ke bucket
  Future<String> uploadImage({
    required File file,
    required String bucket,
    String? fileName,
  }) async {
    final name = fileName ?? '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = name;

    await _client.storage
        .from(bucket)
        .upload(
          path,
          file,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );

    return _client.storage.from(bucket).getPublicUrl(path);
  }

  /// Upload gambar produk
  Future<String> uploadProductImage(File file) async {
    return uploadImage(file: file, bucket: SupabaseConfig.coffeeBucket);
  }

  /// Upload gambar story
  Future<String> uploadStoryImage(File file) async {
    return uploadImage(file: file, bucket: SupabaseConfig.storyBucket);
  }

  /// Upload profile picture
  Future<String> uploadProfileImage(File file, String userId) async {
    return uploadImage(
      file: file,
      bucket: SupabaseConfig.profileBucket,
      fileName: '$userId.jpg',
    );
  }

  /// Delete image from bucket
  Future<void> deleteImage(String bucket, String path) async {
    await _client.storage.from(bucket).remove([path]);
  }

  // ==================== CART ====================

  /// Fetch cart items untuk user
  Future<List<CartModel>> fetchCartItems(String userId) async {
    final response = await _client
        .from('cart')
        .select('*, products(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => CartModel.fromJson(json)).toList();
  }

  /// Add item ke cart
  Future<void> addToCart({
    required String userId,
    required String productId,
    int quantity = 1,
  }) async {
    // Check if already exists
    final existing = await _client
        .from('cart')
        .select()
        .eq('user_id', userId)
        .eq('product_id', productId)
        .maybeSingle();

    if (existing != null) {
      // Update quantity
      await _client
          .from('cart')
          .update({'quantity': existing['quantity'] + quantity})
          .eq('id', existing['id']);
    } else {
      // Insert new
      await _client.from('cart').insert({
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
      });
    }
  }

  /// Update cart item quantity
  Future<void> updateCartQuantity(String cartId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(cartId);
    } else {
      await _client
          .from('cart')
          .update({'quantity': quantity})
          .eq('id', cartId);
    }
  }

  /// Remove item dari cart
  Future<void> removeFromCart(String cartId) async {
    await _client.from('cart').delete().eq('id', cartId);
  }

  /// Clear cart untuk user
  Future<void> clearCart(String userId) async {
    await _client.from('cart').delete().eq('user_id', userId);
  }

  // ==================== ORDERS ====================

  /// Fetch orders untuk user
  Future<List<OrderModel>> fetchUserOrders(String userId) async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*, products(*))')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => OrderModel.fromJson(json)).toList();
  }

  /// Fetch semua orders (Admin only)
  Future<List<OrderModel>> fetchAllOrders() async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*, products(*))')
        .order('created_at', ascending: false);

    return (response as List).map((json) => OrderModel.fromJson(json)).toList();
  }

  /// Create order dari cart (Checkout)
  Future<OrderModel> checkout({
    required String userId,
    required List<CartModel> cartItems,
    required double totalAmount,
    String? notes,
    String? shippingAddress,
  }) async {
    // Create order
    final orderResponse = await _client
        .from('orders')
        .insert({
          'user_id': userId,
          'total_amount': totalAmount,
          'status': 'pending',
          'notes': notes,
          'shipping_address': shippingAddress,
        })
        .select()
        .single();

    final orderId = orderResponse['id'];

    // Create order items dan kurangi stok
    for (final item in cartItems) {
      await _client.from('order_items').insert({
        'order_id': orderId,
        'product_id': item.productId,
        'quantity': item.quantity,
        'price_at_order': item.product?.price ?? 0,
      });

      // Kurangi stok produk
      await decreaseStock(item.productId, item.quantity);
    }

    // Clear cart
    await clearCart(userId);

    // Fetch complete order
    final completeOrder = await _client
        .from('orders')
        .select('*, order_items(*, products(*))')
        .eq('id', orderId)
        .single();

    return OrderModel.fromJson(completeOrder);
  }

  /// Update order status (Admin only)
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _client
        .from('orders')
        .update({
          'status': status.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', orderId);
  }

  // ==================== STORIES ====================

  /// Fetch active stories
  Future<List<StoryModel>> fetchStories() async {
    final response = await _client
        .from('stories')
        .select('*, profiles(full_name, avatar_url)')
        .eq('is_active', true)
        .gt('expires_at', DateTime.now().toIso8601String())
        .order('created_at', ascending: false);

    return (response as List).map((json) => StoryModel.fromJson(json)).toList();
  }

  /// Fetch user's own stories
  Future<List<StoryModel>> fetchUserStories(String userId) async {
    final response = await _client
        .from('stories')
        .select('*, profiles(full_name, avatar_url)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => StoryModel.fromJson(json)).toList();
  }

  /// Add new story (All authenticated users can create)
  Future<StoryModel> addStory({
    required String userId,
    required String imageUrl,
    String? caption,
  }) async {
    final response = await _client
        .from('stories')
        .insert({
          'user_id': userId,
          'image_url': imageUrl,
          'caption': caption,
          'expires_at': DateTime.now()
              .add(const Duration(hours: 24))
              .toIso8601String(),
          'is_active': true,
        })
        .select('*, profiles(full_name, avatar_url)')
        .single();

    return StoryModel.fromJson(response);
  }

  /// Delete story (only owner can delete)
  Future<void> deleteStory(String storyId) async {
    await _client.from('stories').delete().eq('id', storyId);
  }

  /// Increment story view count
  Future<void> incrementStoryView(String storyId) async {
    await _client.rpc('increment_story_view', params: {'story_id': storyId});
  }

  /// Like/Unlike story
  Future<void> toggleStoryLike(String storyId, String visUserId) async {
    final existing = await _client
        .from('story_likes')
        .select()
        .eq('story_id', storyId)
        .eq('user_id', visUserId)
        .maybeSingle();

    if (existing != null) {
      await _client.from('story_likes').delete().eq('id', existing['id']);
    } else {
      await _client.from('story_likes').insert({
        'story_id': storyId,
        'user_id': visUserId,
      });
    }
  }

  /// Check if user liked story
  Future<bool> hasLikedStory(String storyId, String userId) async {
    final existing = await _client
        .from('story_likes')
        .select()
        .eq('story_id', storyId)
        .eq('user_id', userId)
        .maybeSingle();
    return existing != null;
  }

  // ==================== REVIEWS ====================

  /// Fetch reviews for a product
  Future<List<Map<String, dynamic>>> fetchProductReviews(
    String productId,
  ) async {
    final response = await _client
        .from('reviews')
        .select('*, profiles(full_name, avatar_url)')
        .eq('product_id', productId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  /// Add or update review
  Future<void> addReview({
    required String productId,
    required String userId,
    required int rating,
    String? comment,
  }) async {
    await _client.from('reviews').upsert({
      'product_id': productId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'product_id, user_id');
  }

  /// Get user's review for a product
  Future<Map<String, dynamic>?> getUserReview(
    String productId,
    String userId,
  ) async {
    final response = await _client
        .from('reviews')
        .select()
        .eq('product_id', productId)
        .eq('user_id', userId)
        .maybeSingle();
    return response;
  }

  /// Delete review
  Future<void> deleteReview(String reviewId) async {
    await _client.from('reviews').delete().eq('id', reviewId);
  }

  /// Get average rating for a product
  Future<double> getProductAverageRating(String productId) async {
    final response = await _client
        .from('reviews')
        .select('rating')
        .eq('product_id', productId);

    if (response.isEmpty) return 0;

    final ratings = (response as List).map((r) => r['rating'] as int);
    return ratings.reduce((a, b) => a + b) / ratings.length;
  }
}
