import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/coffee_model.dart';
import '../providers/supabase_provider.dart';
import '../services/notification_service.dart';
import 'auth_controller.dart';

class FavoriteController extends GetxController {
  final SupabaseProvider _provider = SupabaseProvider();
  final _notif = NotificationService();

  var isLoading = false.obs;
  var favorites = <CoffeeModel>[].obs;
  var favoriteIds = <String>{}.obs;

  String? get _userId => Get.find<AuthController>().currentUser.value?.id;

  @override
  void onInit() {
    super.onInit();
    ever(Get.find<AuthController>().currentUser, (_) {
      if (_userId != null) {
        fetchFavorites();
      } else {
        favorites.clear();
        favoriteIds.clear();
      }
    });

    _initFavorites();
  }

  Future<void> _initFavorites() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_userId != null && favorites.isEmpty) {
      fetchFavorites();
    }
  }

  Future<void> fetchFavorites() async {
    if (_userId == null) return;

    try {
      isLoading.value = true;
      final items = await _provider.fetchFavorites(_userId!);
      favorites.assignAll(items);
      favoriteIds.assignAll(items.map((p) => p.id));
    } catch (e) {
      debugPrint('Error fetching favorites: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite(CoffeeModel product) async {
    if (_userId == null) {
      _showLoginRequired();
      return;
    }

    try {
      final isFav = isFavorite(product.id);

      if (isFav) {
        await _provider.removeFavorite(_userId!, product.id);
        favorites.removeWhere((p) => p.id == product.id);
        favoriteIds.remove(product.id);

        _notif.showWarning(
          title: 'Dihapus',
          message: '${product.name} dihapus dari favorit',
        );
      } else {
        await _provider.addFavorite(_userId!, product.id);
        favorites.add(product);
        favoriteIds.add(product.id);

        _notif.showSuccess(
          title: 'Ditambahkan ❤️',
          message: '${product.name} ditambahkan ke favorit',
        );
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      _notif.showError(
        title: 'Error',
        message: 'Gagal mengubah status favorit',
      );
    }
  }

  bool isFavorite(String productId) {
    return favoriteIds.contains(productId);
  }

  void _showLoginRequired() {
    _notif.showWarning(
      title: 'Login Diperlukan',
      message: 'Silakan login untuk menyimpan favorit.',
    );
  }
}
