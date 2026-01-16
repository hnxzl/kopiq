import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/coffee_model.dart';
import '../providers/supabase_provider.dart';
import '../services/notification_service.dart';

class ProductController extends GetxController {
  final SupabaseProvider _provider = SupabaseProvider();
  final _notif = NotificationService();

  var isLoading = false.obs;
  var isUploading = false.obs;
  var coffeeList = <CoffeeModel>[].obs;
  var filteredList = <CoffeeModel>[].obs;
  var selectedCategory = 'Semua'.obs;
  var searchQuery = ''.obs;
  var favorites = <String>[].obs;

  final categories = ['Semua', 'Arabica', 'Robusta', 'Specialty', 'Signature'];

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading.value = true;
      final products = await _provider.fetchProducts();
      coffeeList.assignAll(products);
      _applyFilters();
    } catch (e) {
      debugPrint('Error fetching products: $e');
      _showError('Gagal memuat produk. Periksa koneksi Anda.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchByCategory(String category) async {
    if (category == 'Semua') {
      await fetchProducts();
      return;
    }

    try {
      isLoading.value = true;
      final products = await _provider.fetchProductsByCategory(category);
      coffeeList.assignAll(products);
      _applyFilters();
    } catch (e) {
      _showError('Gagal memuat produk.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addProduct({
    required String name,
    required String origin,
    required String flavor,
    required String acidity,
    required double price,
    required String description,
    required String category,
    required File imageFile,
    int stock = 100,
  }) async {
    try {
      isUploading.value = true;

      debugPrint('=== PRODUCT CONTROLLER: ADD PRODUCT ===');
      debugPrint('Starting upload process...');

      debugPrint('Uploading image...');
      final imageUrl = await _provider.uploadProductImage(imageFile);
      debugPrint('Image uploaded: $imageUrl');

      final product = CoffeeModel(
        id: '',
        name: name,
        origin: origin,
        flavor: flavor,
        acidity: acidity,
        imageUrl: imageUrl,
        price: price,
        description: description,
        category: category,
        stock: stock,
      );

      debugPrint('Product model created: ${product.toJson()}');

      debugPrint('Saving to database...');
      await _provider.addProduct(product);
      debugPrint('Product saved successfully!');

      await fetchProducts();

      _notif.showSuccess(
        title: 'Berhasil',
        message: 'Produk "$name" berhasil ditambahkan!',
      );

      return true;
    } catch (e, stackTrace) {
      debugPrint('=== ADD PRODUCT ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $stackTrace');
      _showError('Gagal menambahkan produk: ${e.toString()}');
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  Future<bool> updateProduct({
    required CoffeeModel product,
    File? newImageFile,
  }) async {
    try {
      isUploading.value = true;

      CoffeeModel updatedProduct = product;

      if (newImageFile != null) {
        final imageUrl = await _provider.uploadProductImage(newImageFile);
        updatedProduct = product.copyWith(imageUrl: imageUrl);
      }

      await _provider.updateProduct(updatedProduct);

      fetchProducts();

      _notif.showSuccess(
        title: 'Berhasil',
        message: 'Produk berhasil diperbarui!',
      );

      isUploading.value = false;
      return true;
    } catch (e) {
      debugPrint('Error updating product: $e');
      _showError('Gagal memperbarui produk.');
      isUploading.value = false;
      return false;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    try {
      isLoading.value = true;
      await _provider.deleteProduct(productId);
      await fetchProducts();

      _notif.showSuccess(
        title: 'Berhasil',
        message: 'Produk berhasil dihapus!',
      );

      return true;
    } catch (e) {
      _showError('Gagal menghapus produk.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    _applyFilters();
  }

  void _applyFilters() {
    List<CoffeeModel> result = coffeeList.toList();

    if (selectedCategory.value != 'Semua') {
      result = result.where((coffee) {
        if (selectedCategory.value == 'Specialty') {
          return coffee.price > 50000;
        } else if (selectedCategory.value == 'Signature') {
          return coffee.rating >= 4.7;
        }
        return coffee.category.toLowerCase() ==
            selectedCategory.value.toLowerCase();
      }).toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result.where((coffee) {
        return coffee.name.toLowerCase().contains(query) ||
            coffee.origin.toLowerCase().contains(query) ||
            coffee.description.toLowerCase().contains(query);
      }).toList();
    }

    filteredList.assignAll(result);
  }

  void toggleFavorite(String productId) {
    if (favorites.contains(productId)) {
      favorites.remove(productId);
    } else {
      favorites.add(productId);
    }
  }

  bool isFavorite(String productId) {
    return favorites.contains(productId);
  }

  List<CoffeeModel> get favoriteProducts {
    return coffeeList.where((c) => favorites.contains(c.id)).toList();
  }

  void _showError(String message) {
    _notif.showError(title: 'Error', message: message);
  }
}
