import 'coffee_model.dart';

class CartModel {
  final String id;
  final String userId;
  final String productId;
  final int quantity;
  final DateTime createdAt;
  final CoffeeModel? product;

  CartModel({
    required this.id,
    required this.userId,
    required this.productId,
    this.quantity = 1,
    DateTime? createdAt,
    this.product,
  }) : createdAt = createdAt ?? DateTime.now();

  double get subtotal => (product?.price ?? 0) * quantity;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      quantity: json['quantity'] ?? 1,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      product: json['products'] != null
          ? CoffeeModel.fromJson(json['products'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'user_id': userId, 'product_id': productId, 'quantity': quantity};
  }

  CartModel copyWith({
    String? id,
    String? userId,
    String? productId,
    int? quantity,
    DateTime? createdAt,
    CoffeeModel? product,
  }) {
    return CartModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      product: product ?? this.product,
    );
  }
}
