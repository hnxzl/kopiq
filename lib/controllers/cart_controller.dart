import 'package:get/get.dart';
import '../models/coffee.dart';
import '../services/notification_service.dart';

class CartItem {
  final Coffee coffee;
  int quantity;

  CartItem({required this.coffee, this.quantity = 1});
}

class CartController extends GetxController {
  var cartItems = <CartItem>[].obs;
  final _notif = NotificationService();

  void addToCart(Coffee coffee) {
    final existingIndex = cartItems.indexWhere(
      (item) => item.coffee.id == coffee.id,
    );

    if (existingIndex != -1) {
      cartItems[existingIndex].quantity++;
      cartItems.refresh();

      _notif.showSuccess(
        title: 'Ditambahkan',
        message: '${coffee.name} (${cartItems[existingIndex].quantity}x)',
      );
    } else {
      cartItems.add(CartItem(coffee: coffee, quantity: 1));

      _notif.showSuccess(
        title: 'Berhasil',
        message: '${coffee.name} ditambahkan ke keranjang',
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
    return cartItems.fold(
      0.0,
      (sum, item) => sum + (item.coffee.price * item.quantity),
    );
  }

  bool isInCart(Coffee coffee) {
    return cartItems.any((item) => item.coffee.id == coffee.id);
  }

  int getQuantity(Coffee coffee) {
    final item = cartItems.firstWhereOrNull(
      (item) => item.coffee.id == coffee.id,
    );
    return item?.quantity ?? 0;
  }
}
