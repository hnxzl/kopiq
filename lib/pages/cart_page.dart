import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controllers/cart_controller.dart';
import '../utils/color_palette.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark
                    ? ColorPalette.backgroundDark
                    : ColorPalette.backgroundLight,
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black38 : ColorPalette.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? ColorPalette.cardBackgroundDark
                            : ColorPalette.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        FontAwesomeIcons.arrowLeft,
                        size: 20,
                        color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Keranjang',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                    ),
                  ),
                  const Spacer(),
                  Obx(() {
                    if (cartController.cartItems.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return GestureDetector(
                      onTap: () {
                        Get.defaultDialog(
                          title: 'Hapus Semua',
                          titleStyle: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                          middleText: 'Yakin ingin mengosongkan keranjang?',
                          middleTextStyle: GoogleFonts.inter(
                            fontSize: 14,
                          ),
                          textCancel: 'Batal',
                          textConfirm: 'Hapus',
                          confirmTextColor: Colors.white,
                          buttonColor: ColorPalette.favoriteRed,
                          onConfirm: () {
                            cartController.clearCart();
                            Get.back();
                          },
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: ColorPalette.favoriteRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          FontAwesomeIcons.trash,
                          size: 18,
                          color: ColorPalette.favoriteRed,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Cart Content
            Expanded(
              child: Obx(() {
                if (cartController.cartItems.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: ColorPalette.mocha.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            FontAwesomeIcons.cartShopping,
                            size: 60,
                            color: ColorPalette.mocha,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Keranjang Kosong',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Yuk tambahkan kopi favoritmu!',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: ColorPalette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => Get.back(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorPalette.mocha,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Mulai Belanja',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: cartController.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartController.cartItems[index];
                    return _CartItemCard(
                      item: item,
                      cartController: cartController,
                      isDark: isDark,
                    );
                  },
                );
              }),
            ),

            // Bottom Summary
            Obx(() {
              if (cartController.cartItems.isEmpty) {
                return const SizedBox.shrink();
              }

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark
                      ? ColorPalette.cardBackgroundDark
                      : ColorPalette.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black38 : ColorPalette.shadow,
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Item',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: ColorPalette.textSecondary,
                          ),
                        ),
                        Text(
                          '${cartController.totalItems} item',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Harga',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                          ),
                        ),
                        Text(
                          'Rp ${cartController.totalPrice.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: ColorPalette.mocha,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.snackbar(
                            'Info',
                            'Fitur checkout belum tersedia',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: ColorPalette.mocha,
                            colorText: Colors.white,
                            margin: const EdgeInsets.all(16),
                            borderRadius: 16,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorPalette.mocha,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              FontAwesomeIcons.creditCard,
                              size: 18,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Checkout',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final CartController cartController;
  final bool isDark;

  const _CartItemCard({
    required this.item,
    required this.cartController,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : ColorPalette.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : ColorPalette.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Coffee Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              item.coffee.image,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 80,
                  height: 80,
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
          const SizedBox(width: 16),

          // Coffee Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.coffee.name,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      FontAwesomeIcons.locationDot,
                      size: 12,
                      color: ColorPalette.textLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.coffee.origin,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: ColorPalette.textLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Rp ${item.coffee.price.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ColorPalette.mocha,
                  ),
                ),
              ],
            ),
          ),

          // Quantity Controls
          Column(
            children: [
              GestureDetector(
                onTap: () => cartController.addToCart(item.coffee),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ColorPalette.mocha.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    FontAwesomeIcons.plus,
                    size: 12,
                    color: ColorPalette.mocha,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${item.quantity}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  if (item.quantity > 1) {
                    cartController.removeFromCart(item.coffee);
                  } else {
                    Get.defaultDialog(
                      title: 'Hapus Item',
                      titleStyle: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                      ),
                      middleText: 'Hapus ${item.coffee.name} dari keranjang?',
                      middleTextStyle: GoogleFonts.inter(
                        fontSize: 14,
                      ),
                      textCancel: 'Batal',
                      textConfirm: 'Hapus',
                      confirmTextColor: Colors.white,
                      buttonColor: ColorPalette.favoriteRed,
                      onConfirm: () {
                        cartController.removeFromCart(item.coffee);
                        Get.back();
                      },
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ColorPalette.favoriteRed.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    item.quantity > 1
                        ? FontAwesomeIcons.minus
                        : FontAwesomeIcons.trash,
                    size: 12,
                    color: ColorPalette.favoriteRed,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
