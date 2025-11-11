class Coffee {
  final String id;
  final String name;
  final String origin;
  final String flavor;
  final String acidity;
  final String image;
  final double price;
  final String description;
  final double defaultRating;

  Coffee({
    required this.id,
    required this.name,
    required this.origin,
    required this.flavor,
    required this.acidity,
    required this.image,
    required this.price,
    required this.description,
    this.defaultRating = 4.5,
  });
}
