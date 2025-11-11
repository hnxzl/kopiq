import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/coffee.dart';
import '../controllers/coffee_controller.dart';
import '../controllers/cart_controller.dart';
import '../utils/color_palette.dart';
import 'cart_page.dart';

class DetailPage extends StatelessWidget {
  final Coffee coffee;

  const DetailPage({super.key, required this.coffee});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CoffeeController>();
    final cartController = Get.find<CartController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Sliver App Bar with Hero Image
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            backgroundColor: isDark
                ? ColorPalette.backgroundDark
                : ColorPalette.backgroundLight,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? ColorPalette.cardBackgroundDark
                        : ColorPalette.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    FontAwesomeIcons.chevronLeft,
                    size: 18,
                    color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Obx(() {
                  final isFav = controller.isFavorite(coffee);
                  return GestureDetector(
                    onTap: () => controller.toggleFavorite(coffee),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isFav
                            ? ColorPalette.favoriteRed
                            : (isDark
                                ? ColorPalette.cardBackgroundDark
                                : ColorPalette.white),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isFav
                            ? FontAwesomeIcons.solidHeart
                            : FontAwesomeIcons.heart,
                        size: 20,
                        color: isFav
                            ? ColorPalette.white
                            : (isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso),
                      ),
                    ),
                  );
                }),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'coffee-${coffee.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      coffee.image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: ColorPalette.mocha.withOpacity(0.2),
                          child: const Icon(
                            FontAwesomeIcons.mugHot,
                            size: 80,
                            color: ColorPalette.mocha,
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            (isDark
                                    ? ColorPalette.backgroundDark
                                    : ColorPalette.backgroundLight)
                                .withOpacity(0.8),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Origin
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              coffee.name,
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? ColorPalette.latte
                                    : ColorPalette.espresso,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  FontAwesomeIcons.locationDot,
                                  size: 14,
                                  color: ColorPalette.textLight,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  coffee.origin,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: ColorPalette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Price
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: ColorPalette.mocha.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Rp ${coffee.price.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: ColorPalette.mocha,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Rating
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? ColorPalette.cardBackgroundDark
                          : ColorPalette.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: isDark ? Colors.black38 : ColorPalette.shadow,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Berikan Rating',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Obx(() {
                          final rating = controller.getRating(coffee);
                          return Row(
                            children: [
                              RatingBar.builder(
                                initialRating: rating,
                                minRating: 1,
                                direction: Axis.horizontal,
                                allowHalfRating: true,
                                itemCount: 5,
                                itemSize: 32,
                                itemPadding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                itemBuilder: (context, _) => const Icon(
                                  FontAwesomeIcons.solidStar,
                                  color: ColorPalette.rating,
                                ),
                                onRatingUpdate: (newRating) {
                                  controller.setRating(coffee, newRating);
                                },
                              ),
                              const SizedBox(width: 12),
                              Text(
                                rating.toStringAsFixed(1),
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: ColorPalette.rating,
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Characteristics
                  Text(
                    'Karakteristik',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? ColorPalette.latte
                          : ColorPalette.espresso,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _CharacteristicCard(
                          icon: FontAwesomeIcons.leaf,
                          label: 'Rasa',
                          value: coffee.flavor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _CharacteristicCard(
                          icon: FontAwesomeIcons.droplet,
                          label: 'Keasaman',
                          value: coffee.acidity,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Description
                  Text(
                    'Deskripsi',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? ColorPalette.latte
                          : ColorPalette.espresso,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? ColorPalette.cardBackgroundDark
                          : ColorPalette.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: isDark ? Colors.black38 : ColorPalette.shadow,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      coffee.description,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        height: 1.7,
                        color: isDark
                            ? ColorPalette.cream
                            : ColorPalette.textSecondary,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.toggleFavorite(coffee),
                          icon: Obx(() {
                            final isFav = controller.isFavorite(coffee);
                            return Icon(
                              isFav
                                  ? FontAwesomeIcons.solidHeart
                                  : FontAwesomeIcons.heart,
                              size: 18,
                            );
                          }),
                          label: const Text('Favorit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? ColorPalette.cardBackgroundDark
                                : ColorPalette.cream,
                            foregroundColor: isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: Obx(() {
                          final inCart = cartController.isInCart(coffee);
                          final quantity = cartController.getQuantity(coffee);
                          
                          return ElevatedButton.icon(
                            onPressed: () => cartController.addToCart(coffee),
                            icon: Icon(
                              inCart ? FontAwesomeIcons.cartPlus : FontAwesomeIcons.cartShopping,
                              size: 18,
                            ),
                            label: Text(
                              inCart ? 'Di Keranjang ($quantity)' : 'Tambah ke Keranjang'
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              backgroundColor: inCart 
                                ? ColorPalette.successGreen 
                                : ColorPalette.mocha,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  
                  // View Cart Button
                  Obx(() {
                    if (cartController.totalItems == 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Get.to(() => const CartPage()),
                          icon: const Icon(FontAwesomeIcons.bagShopping, size: 16),
                          label: Text('Lihat Keranjang (${cartController.totalItems} item)'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(
                              color: ColorPalette.mocha.withOpacity(0.5),
                              width: 1.5,
                            ),
                            foregroundColor: ColorPalette.mocha,
                          ),
                        ),
                      ),
                    );
                  }),
                  
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacteristicCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _CharacteristicCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? ColorPalette.cardBackgroundDark
            : ColorPalette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : ColorPalette.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 24,
            color: ColorPalette.mocha,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: ColorPalette.textLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? ColorPalette.latte : ColorPalette.espresso,
            ),
          ),
        ],
      ),
    );
  }
}
