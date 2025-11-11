import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controllers/coffee_controller.dart';
import '../utils/color_palette.dart';
import 'detail_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CoffeeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Kopi Favorit',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                ),
              ),
            ),
            
            // Content
            Expanded(
              child: Obx(() {
                if (controller.favorites.isEmpty) {
                  return _EmptyFavorites();
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: controller.favorites.length,
                  itemBuilder: (context, index) {
                    final coffee = controller.favorites[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _FavoriteCard(coffee: coffee),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: ColorPalette.mocha.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              FontAwesomeIcons.heartCrack,
              size: 50,
              color: ColorPalette.mocha,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Belum ada kopi favorit',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? ColorPalette.latte : ColorPalette.espresso,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Mulai eksplorasi dan tandai kopi favoritmu',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: ColorPalette.textLight,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final dynamic coffee;

  const _FavoriteCard({required this.coffee});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CoffeeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => Get.to(
        () => DetailPage(coffee: coffee),
        transition: Transition.fadeIn,
      ),
      child: Container(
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
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: Image.network(
                coffee.image,
                width: 100,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 120,
                    color: ColorPalette.mocha.withOpacity(0.2),
                    child: const Icon(
                      FontAwesomeIcons.mugHot,
                      size: 30,
                      color: ColorPalette.mocha,
                    ),
                  );
                },
              ),
            ),
            
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coffee.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? ColorPalette.latte
                            : ColorPalette.espresso,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          FontAwesomeIcons.locationDot,
                          size: 10,
                          color: ColorPalette.textLight,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            coffee.origin,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: ColorPalette.textLight,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      coffee.flavor,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: ColorPalette.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rp ${coffee.price.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ColorPalette.mocha,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Remove button
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => controller.toggleFavorite(coffee),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ColorPalette.favoriteRed.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    FontAwesomeIcons.solidHeart,
                    size: 18,
                    color: ColorPalette.favoriteRed,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
