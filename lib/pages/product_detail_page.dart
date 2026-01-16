import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/coffee_model.dart';
import '../models/review_model.dart';
import '../controllers/product_controller.dart';
import '../controllers/supabase_cart_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/review_controller.dart';
import '../services/notification_service.dart';
import '../utils/color_palette.dart';
import '../utils/skeleton_loading.dart';
import '../widgets/review_widgets.dart';

final _notifDetail = NotificationService();

/// Detail page untuk produk dari Supabase (CoffeeModel)
class ProductDetailPage extends StatefulWidget {
  final CoffeeModel product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final reviewController = Get.put(ReviewController());
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    reviewController.fetchReviews(widget.product.id);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productController = Get.find<ProductController>();
    final cartController = Get.find<SupabaseCartController>();
    final authController = Get.find<AuthController>();
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: isDark
          ? ColorPalette.backgroundDark
          : ColorPalette.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            backgroundColor: isDark
                ? ColorPalette.backgroundDark
                : ColorPalette.backgroundLight,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? ColorPalette.cardBackgroundDark
                        : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: isDark ? Colors.white : ColorPalette.espresso,
                  ),
                ),
              ),
            ),
            actions: [
              // Favorite button
              Padding(
                padding: const EdgeInsets.all(8),
                child: Obx(() {
                  final isFav = productController.isFavorite(widget.product.id);
                  return GestureDetector(
                    onTap: () =>
                        productController.toggleFavorite(widget.product.id),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isFav
                            ? ColorPalette.favoriteRed
                            : (isDark
                                  ? ColorPalette.cardBackgroundDark
                                  : Colors.white),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        size: 20,
                        color: isFav
                            ? Colors.white
                            : (isDark ? Colors.white : ColorPalette.espresso),
                      ),
                    ),
                  );
                }),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product-${widget.product.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: widget.product.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: isDark
                            ? ColorPalette.cardBackgroundDark
                            : Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: isDark
                            ? ColorPalette.cardBackgroundDark
                            : Colors.grey[200],
                        child: const Icon(Icons.coffee, size: 80),
                      ),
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
                                .withOpacity(0.9),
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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: ColorPalette.espresso.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.product.category,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: ColorPalette.espresso,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Name and Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.product.name,
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : ColorPalette.espresso,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: ColorPalette.textLight,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  widget.product.origin,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: ColorPalette.textLight,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            currencyFormat.format(widget.product.price),
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: ColorPalette.mocha,
                            ),
                          ),
                          Text(
                            'Stok: ${widget.product.stock}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: widget.product.stock > 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Rating from reviews
                  Obx(() {
                    final summary = reviewController.ratingSummary.value;
                    return Row(
                      children: [
                        StarRating(rating: summary.averageRating, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '(${summary.totalReviews} ulasan)',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: ColorPalette.textLight,
                          ),
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 24),

                  // Flavor info
                  _buildInfoSection(
                    isDark: isDark,
                    title: 'Profil Rasa',
                    children: [
                      _buildInfoItem(
                        Icons.local_cafe,
                        'Flavor',
                        widget.product.flavor,
                      ),
                      _buildInfoItem(
                        Icons.bolt,
                        'Acidity',
                        widget.product.acidity,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Description
                  Text(
                    'Deskripsi',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : ColorPalette.espresso,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.black87,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Reviews Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ulasan Pembeli',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : ColorPalette.espresso,
                        ),
                      ),
                      if (authController.isLoggedIn.value)
                        TextButton.icon(
                          onPressed: () => _showWriteReviewSheet(),
                          icon: Icon(
                            Icons.edit,
                            size: 18,
                            color: ColorPalette.mocha,
                          ),
                          label: Text(
                            'Tulis Ulasan',
                            style: GoogleFonts.poppins(
                              color: ColorPalette.mocha,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Rating Summary
                  Obx(() {
                    if (reviewController.isLoading.value) {
                      return const ShimmerWidget.rectangular(
                        width: double.infinity,
                        height: 120,
                        borderRadius: 16,
                      );
                    }
                    return RatingSummaryWidget(
                      summary: reviewController.ratingSummary.value,
                    );
                  }),

                  const SizedBox(height: 20),

                  // Reviews List
                  Obx(() {
                    if (reviewController.isLoading.value) {
                      return Column(
                        children: List.generate(
                          3,
                          (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ShimmerWidget.rectangular(
                              width: double.infinity,
                              height: 100,
                              borderRadius: 12,
                            ),
                          ),
                        ),
                      );
                    }

                    if (reviewController.reviews.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: isDark
                              ? ColorPalette.cardBackgroundDark
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.rate_review_outlined,
                              size: 48,
                              color: ColorPalette.textLight,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Belum ada ulasan',
                              style: GoogleFonts.poppins(
                                color: ColorPalette.textLight,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Jadilah yang pertama memberikan ulasan!',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: ColorPalette.textLight,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final userId = authController.currentUser.value?.id;
                    return Column(
                      children: reviewController.reviews.map((review) {
                        final isOwn = review.userId == userId;
                        return ReviewItemWidget(
                          review: review,
                          isOwnReview: isOwn,
                          onEdit: isOwn
                              ? () => _showWriteReviewSheet(
                                  existingReview: review,
                                )
                              : null,
                          onDelete: isOwn
                              ? () => _confirmDeleteReview(review.id)
                              : null,
                        );
                      }).toList(),
                    );
                  }),

                  // Space for bottom bar
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? ColorPalette.cardBackgroundDark : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Quantity selector
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? ColorPalette.backgroundDark
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (_quantity > 1) {
                          setState(() => _quantity--);
                        }
                      },
                      icon: Icon(
                        Icons.remove,
                        color: isDark ? Colors.white : ColorPalette.espresso,
                      ),
                    ),
                    Text(
                      '$_quantity',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : ColorPalette.espresso,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        if (_quantity < widget.product.stock) {
                          setState(() => _quantity++);
                        }
                      },
                      icon: Icon(
                        Icons.add,
                        color: isDark ? Colors.white : ColorPalette.espresso,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Add to cart button
              Expanded(
                child: Obx(
                  () => ElevatedButton(
                    onPressed:
                        cartController.isLoading.value ||
                            widget.product.stock == 0
                        ? null
                        : () async {
                            if (!authController.isLoggedIn.value) {
                              _notifDetail.showWarning(
                                title: 'Login Diperlukan',
                                message:
                                    'Silakan login untuk menambahkan ke keranjang',
                              );
                              return;
                            }
                            await cartController.addToCart(
                              widget.product,
                              quantity: _quantity,
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorPalette.espresso,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: cartController.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.shopping_cart_outlined),
                              const SizedBox(width: 8),
                              Text(
                                widget.product.stock == 0
                                    ? 'Stok Habis'
                                    : 'Tambah ke Keranjang',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection({
    required bool isDark,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : ColorPalette.espresso,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: children.map((child) => Expanded(child: child)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, size: 20, color: ColorPalette.mocha),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: ColorPalette.textLight,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : ColorPalette.espresso,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showWriteReviewSheet({ReviewModel? existingReview}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WriteReviewBottomSheet(
        productId: widget.product.id,
        existingReview: existingReview,
      ),
    );
  }

  void _confirmDeleteReview(String reviewId) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Hapus Ulasan',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus ulasan ini?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(color: ColorPalette.textLight),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              reviewController.deleteReview(reviewId, widget.product.id);
            },
            child: Text('Hapus', style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
