import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/coffee.dart';

class CartItem {
  final Coffee coffee;
  int quantity;

  CartItem({required this.coffee, this.quantity = 1});
}

class CartController extends GetxController {
  var cartItems = <CartItem>[].obs;

  void addToCart(Coffee coffee) {
    // Check if item already exists
    final existingIndex = cartItems.indexWhere((item) => item.coffee.id == coffee.id);
    
    if (existingIndex != -1) {
      // Increase quantity
      cartItems[existingIndex].quantity++;
      cartItems.refresh();
      
      Get.snackbar(
        'Ditambahkan',
        '${coffee.name} (${cartItems[existingIndex].quantity}x)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF81C784),
        colorText: const Color(0xFFFFFFFF),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
        duration: const Duration(seconds: 2),
      );
    } else {
      // Add new item
      cartItems.add(CartItem(coffee: coffee, quantity: 1));
      
      Get.snackbar(
        'Berhasil',
        '${coffee.name} ditambahkan ke keranjang',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF81C784),
        colorText: const Color(0xFFFFFFFF),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void removeFromCart(Coffee coffee) {
    cartItems.removeWhere((item) => item.coffee.id == coffee.id);
  }

  void clearCart() {
    cartItems.clear();
  }

  int get totalItems {
    return cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return cartItems.fold(0.0, (sum, item) => sum + (item.coffee.price * item.quantity));
  }

  bool isInCart(Coffee coffee) {
    return cartItems.any((item) => item.coffee.id == coffee.id);
  }

  int getQuantity(Coffee coffee) {
    final item = cartItems.firstWhereOrNull((item) => item.coffee.id == coffee.id);
    return item?.quantity ?? 0;
  }
}
