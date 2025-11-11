import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/coffee.dart';
import '../controllers/coffee_controller.dart';
import '../utils/color_palette.dart';
import '../pages/detail_page.dart';

class CoffeeCard extends StatefulWidget {
  final Coffee coffee;
  final bool isGrid;

  const CoffeeCard({
    super.key,
    required this.coffee,
    this.isGrid = true,
  });

  @override
  State<CoffeeCard> createState() => _CoffeeCardState();
}

class _CoffeeCardState extends State<CoffeeCard>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CoffeeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        Get.to(
          () => DetailPage(coffee: widget.coffee),
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 300),
        );
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..scale(_isPressed ? 0.96 : 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? ColorPalette.cardBackgroundDark
                : ColorPalette.cardBackground,
            borderRadius: BorderRadius.circular(24),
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
              // Image with Hero animation and favorite button
              Stack(
                children: [
                  Hero(
                    tag: 'coffee-${widget.coffee.id}-${widget.hashCode}',
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      child: Image.network(
                        widget.coffee.image,
                        height: widget.isGrid ? 140 : 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: widget.isGrid ? 140 : 120,
                            color: ColorPalette.mocha.withOpacity(0.2),
                            child: const Icon(
                              FontAwesomeIcons.mugHot,
                              size: 40,
                              color: ColorPalette.mocha,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Favorite button
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Obx(() {
                      final isFav = controller.isFavorite(widget.coffee);
                      return GestureDetector(
                        onTap: () => controller.toggleFavorite(widget.coffee),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isFav
                                ? ColorPalette.favoriteRed.withOpacity(0.9)
                                : Colors.white.withOpacity(0.9),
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
                            size: 16,
                            color: isFav ? Colors.white : ColorPalette.espresso,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.coffee.name,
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
                              widget.coffee.origin,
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
                      const Spacer(),
                      // Rating
                      Obx(() {
                        final rating = controller.getRating(widget.coffee);
                        return Row(
                          children: [
                            RatingBarIndicator(
                              rating: rating,
                              itemBuilder: (context, index) => const Icon(
                                FontAwesomeIcons.solidStar,
                                color: ColorPalette.rating,
                              ),
                              itemCount: 5,
                              itemSize: 12,
                              direction: Axis.horizontal,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              rating.toStringAsFixed(1),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: ColorPalette.textSecondary,
                              ),
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: 8),
                      // Price
                      Text(
                        'Rp ${widget.coffee.price.toStringAsFixed(0)}',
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
            ],
          ),
        ),
      ),
    );
  }
}
