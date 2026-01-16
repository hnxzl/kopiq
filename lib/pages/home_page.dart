import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controllers/coffee_controller.dart';
import '../controllers/supabase_cart_controller.dart';
import '../controllers/story_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/product_controller.dart';
import '../models/story_model.dart';
import '../utils/color_palette.dart';
import '../utils/dummy_data.dart';
import '../widgets/product_card.dart';
import '../widgets/skeleton_loader.dart';
import 'supabase_cart_page.dart';
import 'add_story_page.dart';
import 'story_viewer_page.dart';
import 'notifications_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentBanner = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate loading
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  Widget _buildStoriesRow(bool isDark) {
    final storyController = Get.find<StoryController>();
    final authController = Get.find<AuthController>();

    return Obx(() {
      final groupedStories = storyController.groupedStories;
      final currentUserId = authController.currentUser.value?.id;

      // Pisahkan story sendiri dari story orang lain
      UserStoryGroup? myStoryGroup;
      List<UserStoryGroup> otherStories = [];

      for (var group in groupedStories) {
        if (currentUserId != null && group.userId == currentUserId) {
          myStoryGroup = group;
        } else {
          otherStories.add(group);
        }
      }

      // Jika tidak ada stories dan loading, tampilkan placeholder loading
      if (storyController.isLoading.value && groupedStories.isEmpty) {
        return ListView(
          scrollDirection: Axis.horizontal,
          children: List.generate(
            4,
            (index) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? ColorPalette.cardBackgroundDark
                          : ColorPalette.cream,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 50,
                    height: 12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: isDark
                          ? ColorPalette.cardBackgroundDark
                          : ColorPalette.cream,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // Your Story (pojok kiri) - seperti Instagram
          if (authController.isLoggedIn.value)
            _YourStoryCircle(
              myStoryGroup: myStoryGroup,
              onAddTap: () => Get.to(() => const AddStoryPage()),
              onViewTap: myStoryGroup != null
                  ? () {
                      // Cari index story sendiri di groupedStories
                      final myIndex = groupedStories.indexWhere(
                        (g) => g.userId == currentUserId,
                      );
                      if (myIndex != -1) {
                        Get.to(
                          () => StoryViewerPage(initialGroupIndex: myIndex),
                        );
                      }
                    }
                  : null,
            ),

          // Story orang lain (tanpa story sendiri)
          if (otherStories.isEmpty && myStoryGroup == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  'Belum ada story',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: ColorPalette.textLight,
                  ),
                ),
              ),
            )
          else
            ...otherStories.map((group) {
              // Hitung index asli di groupedStories
              final originalIndex = groupedStories.indexWhere(
                (g) => g.userId == group.userId,
              );
              return _StoryCircle(
                avatarUrl: group.userAvatar,
                name: group.userName,
                storyCount: group.stories.length,
                onTap: () {
                  Get.to(
                    () => StoryViewerPage(initialGroupIndex: originalIndex),
                  );
                },
              );
            }),
          const SizedBox(width: 12),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CoffeeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: isDark
                  ? ColorPalette.backgroundDark
                  : ColorPalette.backgroundLight,
              elevation: 0,
              title: Text(
                'KopiQ',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                ),
              ),
              actions: [
                // Notification Bell
                Obx(() {
                  final authController = Get.find<AuthController>();
                  if (authController.isLoggedIn.value) {
                    return NotificationBadge(
                      child: IconButton(
                        icon: Icon(
                          FontAwesomeIcons.bell,
                          color: isDark
                              ? Colors.white70
                              : ColorPalette.espresso,
                        ),
                        onPressed: () =>
                            Get.to(() => const NotificationsPage()),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),

                // Cart Icon
                IconButton(
                  icon: Stack(
                    children: [
                      const Icon(FontAwesomeIcons.cartShopping),
                      Obx(() {
                        final cartController =
                            Get.find<SupabaseCartController>();
                        if (cartController.totalItems == 0) {
                          return const SizedBox.shrink();
                        }
                        return Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: ColorPalette.favoriteRed,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '${cartController.totalItems}',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  onPressed: () => Get.to(() => const SupabaseCartPage()),
                ),
              ],
            ),

            // Content
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? ColorPalette.cardBackgroundDark
                            : ColorPalette.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? Colors.black38
                                : ColorPalette.shadow,
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari kopi favoritmu...',
                          prefixIcon: Icon(
                            FontAwesomeIcons.magnifyingGlass,
                            size: 18,
                            color: ColorPalette.textLight,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        onChanged: (value) => controller.setSearchQuery(value),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Coffee Stories
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Coffee Stories',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(height: 100, child: _buildStoriesRow(isDark)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Carousel Banner
                  _isLoading
                      ? const CarouselSkeleton()
                      : CarouselSlider(
                          options: CarouselOptions(
                            height: 180,
                            viewportFraction: 0.85,
                            enlargeCenterPage: true,
                            autoPlay: true,
                            autoPlayInterval: const Duration(seconds: 4),
                            autoPlayAnimationDuration: const Duration(
                              milliseconds: 800,
                            ),
                            autoPlayCurve: Curves.easeInOut,
                            onPageChanged: (index, reason) {
                              setState(() => _currentBanner = index);
                            },
                          ),
                          items: carouselBanners.map((imageUrl) {
                            return Builder(
                              builder: (BuildContext context) {
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isDark
                                            ? Colors.black38
                                            : ColorPalette.shadow,
                                        blurRadius: 16,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  color: ColorPalette.mocha
                                                      .withOpacity(0.2),
                                                  child: const Icon(
                                                    FontAwesomeIcons.image,
                                                    size: 40,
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
                                                Colors.black.withOpacity(0.7),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 20,
                                          left: 20,
                                          right: 20,
                                          child: Text(
                                            'Temukan kopi terbaik untuk harimu',
                                            style: GoogleFonts.poppins(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),

                  const SizedBox(height: 16),

                  // Carousel Indicator
                  _isLoading
                      ? const SizedBox.shrink()
                      : Center(
                          child: AnimatedSmoothIndicator(
                            activeIndex: _currentBanner,
                            count: carouselBanners.length,
                            effect: const ExpandingDotsEffect(
                              dotHeight: 8,
                              dotWidth: 8,
                              activeDotColor: ColorPalette.mocha,
                              dotColor: ColorPalette.textLight,
                              expansionFactor: 3,
                            ),
                          ),
                        ),

                  const SizedBox(height: 32),

                  // Section: Rekomendasi Hari Ini
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rekomendasi Hari Ini',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            'Lihat Semua',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: ColorPalette.mocha,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Coffee List (Horizontal) - Data dari Supabase
                  SizedBox(
                    height: 280,
                    child: Obx(() {
                      final productController = Get.find<ProductController>();
                      final products = productController.coffeeList;

                      if (productController.isLoading.value || _isLoading) {
                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: 3,
                          itemBuilder: (context, index) {
                            return Container(
                              width: 180,
                              margin: const EdgeInsets.only(right: 16),
                              child: const CoffeeCardSkeleton(),
                            );
                          },
                        );
                      }

                      if (products.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                FontAwesomeIcons.mugHot,
                                size: 48,
                                color: ColorPalette.mocha.withOpacity(0.5),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Belum ada produk kopi',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: ColorPalette.textLight,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: products.take(5).length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return Container(
                            width: 180,
                            margin: const EdgeInsets.only(right: 16),
                            child: ProductCard(product: product),
                          );
                        },
                      );
                    }),
                  ),

                  const SizedBox(height: 32),

                  // Quick Actions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Jelajahi',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? ColorPalette.latte
                            : ColorPalette.espresso,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: _QuickActionCard(
                            icon: FontAwesomeIcons.seedling,
                            label: 'Jenis Kopi',
                            color: ColorPalette.mocha,
                            onTap: () {
                              // Navigate to Beans tab (index 1)
                              Get.find<CoffeeController>().setCategory('Semua');
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _QuickActionCard(
                            icon: FontAwesomeIcons.fire,
                            label: 'Trending',
                            color: ColorPalette.favoriteRed,
                            onTap: () {
                              // Navigate to Beans with Signature filter
                              Get.find<CoffeeController>().setCategory(
                                'Signature',
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Coffee Tips Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips Kopi Hari Ini',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _TipCard(
                          icon: FontAwesomeIcons.temperatureHigh,
                          title: 'Suhu Air Ideal',
                          description:
                              'Gunakan air dengan suhu 90-96°C untuk hasil ekstraksi terbaik',
                          color: ColorPalette.mocha,
                        ),
                        const SizedBox(height: 12),
                        _TipCard(
                          icon: FontAwesomeIcons.clock,
                          title: 'Waktu Brewing',
                          description:
                              'Pour over: 2-3 menit, French press: 4 menit untuk rasa optimal',
                          color: ColorPalette.favoriteRed,
                        ),
                        const SizedBox(height: 12),
                        _TipCard(
                          icon: FontAwesomeIcons.droplet,
                          title: 'Rasio Kopi & Air',
                          description:
                              'Gunakan rasio 1:15 hingga 1:17 (1g kopi : 15-17ml air)',
                          color: Colors.blue,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? ColorPalette.cardBackgroundDark : ColorPalette.white,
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
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? ColorPalette.latte : ColorPalette.espresso,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryCircle extends StatelessWidget {
  final String? avatarUrl;
  final String name;
  final VoidCallback onTap;
  final int storyCount;

  const _StoryCircle({
    this.avatarUrl,
    required this.name,
    required this.onTap,
    this.storyCount = 1,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [ColorPalette.mocha, ColorPalette.favoriteRed],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ColorPalette.backgroundLight,
                    ),
                    padding: const EdgeInsets.all(3),
                    child: ClipOval(
                      child: avatarUrl != null && avatarUrl!.isNotEmpty
                          ? Image.network(
                              avatarUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildDefaultAvatar();
                              },
                            )
                          : _buildDefaultAvatar(),
                    ),
                  ),
                ),
                // Story count badge
                if (storyCount > 1)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ColorPalette.espresso,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '$storyCount',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 70,
              child: Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: ColorPalette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: ColorPalette.mocha.withOpacity(0.2),
      child: const Center(
        child: Icon(FontAwesomeIcons.user, size: 24, color: ColorPalette.mocha),
      ),
    );
  }
}

/// Widget untuk Your Story (pojok kiri seperti Instagram)
class _YourStoryCircle extends StatelessWidget {
  final UserStoryGroup? myStoryGroup;
  final VoidCallback onAddTap;
  final VoidCallback? onViewTap;

  const _YourStoryCircle({
    required this.myStoryGroup,
    required this.onAddTap,
    this.onViewTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasStory = myStoryGroup != null;

    return GestureDetector(
      onTap: hasStory ? onViewTap : onAddTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Stack(
              children: [
                // Story preview atau placeholder
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: hasStory
                        ? LinearGradient(
                            colors: [
                              ColorPalette.mocha,
                              ColorPalette.favoriteRed,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: hasStory ? null : ColorPalette.latte,
                    border: hasStory
                        ? null
                        : Border.all(
                            color: ColorPalette.mocha.withOpacity(0.5),
                            width: 2,
                          ),
                  ),
                  padding: hasStory ? const EdgeInsets.all(3) : null,
                  child: hasStory
                      ? Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ColorPalette.backgroundLight,
                          ),
                          padding: const EdgeInsets.all(3),
                          child: ClipOval(
                            child:
                                myStoryGroup!.userAvatar != null &&
                                    myStoryGroup!.userAvatar!.isNotEmpty
                                ? Image.network(
                                    myStoryGroup!.userAvatar!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildDefaultAvatar();
                                    },
                                  )
                                : _buildDefaultAvatar(),
                          ),
                        )
                      : Center(child: _buildDefaultAvatar()),
                ),
                // Tombol + di pojok kanan bawah
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: onAddTap,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColorPalette.espresso,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Badge jumlah story
                if (hasStory && myStoryGroup!.stories.length > 1)
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ColorPalette.mocha,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '${myStoryGroup!.stories.length}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 70,
              child: Text(
                'Your Story',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: ColorPalette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: ColorPalette.mocha.withOpacity(0.2),
      child: const Center(
        child: Icon(FontAwesomeIcons.user, size: 24, color: ColorPalette.mocha),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _TipCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : ColorPalette.white,
        borderRadius: BorderRadius.circular(16),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: ColorPalette.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
