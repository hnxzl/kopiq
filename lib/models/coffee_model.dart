class CoffeeModel {
  final String id;
  final String name;
  final String origin;
  final String flavor;
  final String acidity;
  final String imageUrl;
  final double price;
  final String description;
  final double rating;
  final int stock;
  final String category;
  final DateTime createdAt;
  final bool isActive;

  CoffeeModel({
    required this.id,
    required this.name,
    required this.origin,
    required this.flavor,
    required this.acidity,
    required this.imageUrl,
    required this.price,
    required this.description,
    this.rating = 4.5,
    this.stock = 100,
    this.category = 'Arabica',
    DateTime? createdAt,
    this.isActive = true,
  }) : createdAt = createdAt ?? DateTime.now();

  factory CoffeeModel.fromJson(Map<String, dynamic> json) {
    return CoffeeModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      origin: json['origin'] ?? '',
      flavor: json['flavor'] ?? '',
      acidity: json['acidity'] ?? 'Medium',
      imageUrl: json['image_url'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      rating: (json['rating'] ?? 4.5).toDouble(),
      stock: json['stock'] ?? 100,
      category: json['category'] ?? 'Arabica',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'origin': origin,
      'flavor': flavor,
      'acidity': acidity,
      'image_url': imageUrl,
      'price': price,
      'description': description,
      'rating': rating,
      'stock': stock,
      'category': category,
      'is_active': isActive,
    };
  }

  CoffeeModel copyWith({
    String? id,
    String? name,
    String? origin,
    String? flavor,
    String? acidity,
    String? imageUrl,
    double? price,
    String? description,
    double? rating,
    int? stock,
    String? category,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return CoffeeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      origin: origin ?? this.origin,
      flavor: flavor ?? this.flavor,
      acidity: acidity ?? this.acidity,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      description: description ?? this.description,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
