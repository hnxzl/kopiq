import 'package:flutter/material.dart';
import 'color_palette.dart';

/// Shimmer effect widget untuk skeleton loading
class ShimmerWidget extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final BoxShape shape;

  const ShimmerWidget.rectangular({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  }) : shape = BoxShape.rectangle;

  const ShimmerWidget.circular({
    super.key,
    required this.width,
    required this.height,
  }) : borderRadius = 0,
       shape = BoxShape.circle;

  @override
  State<ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.shape,
            borderRadius: widget.shape == BoxShape.rectangle
                ? BorderRadius.circular(widget.borderRadius)
                : null,
            gradient: LinearGradient(
              begin: Alignment(_animation.value, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton untuk product card
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image skeleton
          const ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: ShimmerWidget.rectangular(
              width: double.infinity,
              height: 140,
              borderRadius: 0,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title skeleton
                const ShimmerWidget.rectangular(width: 120, height: 16),
                const SizedBox(height: 8),
                // Subtitle skeleton
                const ShimmerWidget.rectangular(width: 80, height: 12),
                const SizedBox(height: 12),
                // Price and rating row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    ShimmerWidget.rectangular(width: 70, height: 16),
                    ShimmerWidget.rectangular(width: 40, height: 16),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton untuk story card
class StoryCardSkeleton extends StatelessWidget {
  const StoryCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header skeleton
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const ShimmerWidget.circular(width: 40, height: 40),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerWidget.rectangular(width: 100, height: 14),
                    SizedBox(height: 4),
                    ShimmerWidget.rectangular(width: 60, height: 10),
                  ],
                ),
              ],
            ),
          ),
          // Image skeleton
          const ShimmerWidget.rectangular(
            width: double.infinity,
            height: 300,
            borderRadius: 0,
          ),
          // Actions skeleton
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    ShimmerWidget.rectangular(width: 30, height: 30),
                    SizedBox(width: 16),
                    ShimmerWidget.rectangular(width: 30, height: 30),
                  ],
                ),
                const SizedBox(height: 12),
                const ShimmerWidget.rectangular(width: 200, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton untuk order item
class OrderItemSkeleton extends StatelessWidget {
  const OrderItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerWidget.rectangular(width: 80, height: 14),
              ShimmerWidget.rectangular(
                width: 60,
                height: 20,
                borderRadius: 10,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const ShimmerWidget.rectangular(
                width: 60,
                height: 60,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerWidget.rectangular(width: 150, height: 14),
                    SizedBox(height: 8),
                    ShimmerWidget.rectangular(width: 100, height: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerWidget.rectangular(width: 100, height: 12),
              ShimmerWidget.rectangular(width: 80, height: 16),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton untuk cart item
class CartItemSkeleton extends StatelessWidget {
  const CartItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const ShimmerWidget.rectangular(
            width: 80,
            height: 80,
            borderRadius: 12,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerWidget.rectangular(width: 140, height: 16),
                SizedBox(height: 8),
                ShimmerWidget.rectangular(width: 80, height: 12),
                SizedBox(height: 12),
                ShimmerWidget.rectangular(width: 100, height: 18),
              ],
            ),
          ),
          Column(
            children: const [
              ShimmerWidget.rectangular(width: 30, height: 30, borderRadius: 8),
              SizedBox(height: 8),
              ShimmerWidget.rectangular(width: 24, height: 20),
              SizedBox(height: 8),
              ShimmerWidget.rectangular(width: 30, height: 30, borderRadius: 8),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton untuk list item generik
class ListItemSkeleton extends StatelessWidget {
  final bool showImage;
  final bool showSubtitle;
  final bool showTrailing;

  const ListItemSkeleton({
    super.key,
    this.showImage = true,
    this.showSubtitle = true,
    this.showTrailing = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (showImage) ...[
            const ShimmerWidget.circular(width: 48, height: 48),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerWidget.rectangular(width: 150, height: 14),
                if (showSubtitle) ...[
                  const SizedBox(height: 8),
                  const ShimmerWidget.rectangular(width: 100, height: 12),
                ],
              ],
            ),
          ),
          if (showTrailing)
            const ShimmerWidget.rectangular(
              width: 60,
              height: 30,
              borderRadius: 8,
            ),
        ],
      ),
    );
  }
}

/// Skeleton untuk detail page header
class DetailHeaderSkeleton extends StatelessWidget {
  const DetailHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image
        const ShimmerWidget.rectangular(
          width: double.infinity,
          height: 300,
          borderRadius: 0,
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const ShimmerWidget.rectangular(width: 200, height: 24),
              const SizedBox(height: 8),
              // Subtitle
              const ShimmerWidget.rectangular(width: 120, height: 14),
              const SizedBox(height: 16),
              // Rating
              Row(
                children: const [
                  ShimmerWidget.rectangular(width: 100, height: 20),
                  SizedBox(width: 8),
                  ShimmerWidget.rectangular(width: 60, height: 14),
                ],
              ),
              const SizedBox(height: 20),
              // Price
              const ShimmerWidget.rectangular(width: 150, height: 28),
              const SizedBox(height: 20),
              // Description title
              const ShimmerWidget.rectangular(width: 100, height: 18),
              const SizedBox(height: 12),
              // Description lines
              const ShimmerWidget.rectangular(
                width: double.infinity,
                height: 14,
              ),
              const SizedBox(height: 8),
              const ShimmerWidget.rectangular(
                width: double.infinity,
                height: 14,
              ),
              const SizedBox(height: 8),
              const ShimmerWidget.rectangular(width: 200, height: 14),
            ],
          ),
        ),
      ],
    );
  }
}

/// Grid skeleton untuk products
class ProductGridSkeleton extends StatelessWidget {
  final int itemCount;

  const ProductGridSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const ProductCardSkeleton(),
    );
  }
}

/// List skeleton untuk stories
class StoryListSkeleton extends StatelessWidget {
  final int itemCount;

  const StoryListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) => const StoryCardSkeleton(),
    );
  }
}
