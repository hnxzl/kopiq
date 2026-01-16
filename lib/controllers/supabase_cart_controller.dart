import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/cart_model.dart';
import '../models/coffee_model.dart';
import '../models/order_model.dart';
import '../providers/supabase_provider.dart';
import '../services/notification_service.dart';
import 'auth_controller.dart';

class SupabaseCartController extends GetxController {
  final SupabaseProvider _provider = SupabaseProvider();
  final _notif = NotificationService();

  var isLoading = false.obs;
  var cartItems = <CartModel>[].obs;
  var orders = <OrderModel>[].obs;

  String? get _userId => Get.find<AuthController>().currentUser.value?.id;

  @override
  void onInit() {
    super.onInit();
    ever(Get.find<AuthController>().currentUser, (_) {
      if (_userId != null) {
        fetchCart();
        fetchOrders();
      } else {
        cartItems.clear();
        orders.clear();
      }
    });

    _initCart();
  }

  Future<void> _initCart() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_userId != null && cartItems.isEmpty) {
      fetchCart();
      fetchOrders();
    }
  }

  Future<void> fetchCart() async {
    if (_userId == null) return;

    try {
      isLoading.value = true;
      final items = await _provider.fetchCartItems(_userId!);
      cartItems.assignAll(items);
    } catch (e) {
      debugPrint('Error fetching cart: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addToCart(CoffeeModel product, {int quantity = 1}) async {
    if (_userId == null) {
      _showLoginRequired();
      return;
    }

    try {
      isLoading.value = true;
      await _provider.addToCart(
        userId: _userId!,
        productId: product.id,
        quantity: quantity,
      );
      await fetchCart();

      _notif.showSuccess(
        title: 'Berhasil',
        message: '${product.name} ditambahkan ke keranjang',
      );
    } catch (e) {
      _showError('Gagal menambahkan ke keranjang.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateQuantity(String cartId, int quantity) async {
    try {
      final index = cartItems.indexWhere((item) => item.id == cartId);
      if (index != -1) {
        cartItems[index] = cartItems[index].copyWith(quantity: quantity);
        cartItems.refresh();
      }

      await _provider.updateCartQuantity(cartId, quantity);
    } catch (e) {
      await fetchCart();
      _showError('Gagal mengubah jumlah.');
    }
  }

  Future<void> increaseQuantity(CartModel item) async {
    await updateQuantity(item.id, item.quantity + 1);
  }

  Future<void> decreaseQuantity(CartModel item) async {
    if (item.quantity > 1) {
      await updateQuantity(item.id, item.quantity - 1);
    } else {
      await removeFromCart(item.id);
    }
  }

  Future<void> removeFromCart(String cartId) async {
    final removedItem = cartItems.firstWhereOrNull((item) => item.id == cartId);
    final removedIndex = cartItems.indexWhere((item) => item.id == cartId);

    try {
      cartItems.removeWhere((item) => item.id == cartId);

      await _provider.removeFromCart(cartId);

      _notif.showWarning(
        title: 'Dihapus',
        message: 'Item dihapus dari keranjang',
      );
    } catch (e) {
      if (removedItem != null && removedIndex != -1) {
        cartItems.insert(removedIndex, removedItem);
      }
      _showError('Gagal menghapus item.');
    }
  }

  Future<void> clearCart() async {
    if (_userId == null) return;

    try {
      await _provider.clearCart(_userId!);
      cartItems.clear();
    } catch (e) {
      _showError('Gagal mengosongkan keranjang.');
    }
  }

  Future<bool> checkout({String? notes, String? shippingAddress}) async {
    if (_userId == null) {
      _showLoginRequired();
      return false;
    }

    if (cartItems.isEmpty) {
      _showError('Keranjang kosong!');
      return false;
    }

    try {
      isLoading.value = true;

      final order = await _provider.checkout(
        userId: _userId!,
        cartItems: cartItems.toList(),
        totalAmount: totalPrice,
        notes: notes,
        shippingAddress: shippingAddress,
      );

      cartItems.clear();
      orders.insert(0, order);

      _notif.showSuccess(
        title: 'Berhasil! 🎉',
        message: 'Pesanan Anda sedang diproses.',
      );

      return true;
    } catch (e) {
      debugPrint('Checkout error: $e');
      _showError('Gagal melakukan checkout.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchOrders() async {
    if (_userId == null) return;

    try {
      final userOrders = await _provider.fetchUserOrders(_userId!);
      orders.assignAll(userOrders);
    } catch (e) {
      debugPrint('Error fetching orders: $e');
    }
  }

  int get totalItems {
    return cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return cartItems.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  bool isInCart(String productId) {
    return cartItems.any((item) => item.productId == productId);
  }

  int getQuantity(String productId) {
    final item = cartItems.firstWhereOrNull((i) => i.productId == productId);
    return item?.quantity ?? 0;
  }

  void _showLoginRequired() {
    _notif.showWarning(
      title: 'Login Diperlukan',
      message: 'Silakan login terlebih dahulu.',
    );
  }

  void _showError(String message) {
    _notif.showError(title: 'Error', message: message);
  }
}
