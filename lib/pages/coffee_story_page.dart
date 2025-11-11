import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../utils/color_palette.dart';

class CoffeeStory {
  final String id;
  final String username;
  final String userAvatar;
  final String coffeeImage;
  final String coffeeName;
  final String caption;
  final DateTime timestamp;
  final int likes;
  final int comments;

  CoffeeStory({
    required this.id,
    required this.username,
    required this.userAvatar,
    required this.coffeeImage,
    required this.coffeeName,
    required this.caption,
    required this.timestamp,
    this.likes = 0,
    this.comments = 0,
  });
}

// Dummy coffee stories
final List<CoffeeStory> coffeeStories = [
  CoffeeStory(
    id: '1',
    username: 'Rachel Simanjuntak',
    userAvatar: 'https://i.pravatar.cc/150?img=47',
    coffeeImage: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=500',
    coffeeName: 'Arabica Gayo',
    caption: 'Pagi ini coba Arabica Gayo lagi. Rasa fruity-nya masih konsisten enak.',
    timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    likes: 124,
    comments: 18,
  ),
  CoffeeStory(
    id: '2',
    username: 'Budi Santoso',
    userAvatar: 'https://i.pravatar.cc/150?img=12',
    coffeeImage: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=500',
    coffeeName: 'Toraja Sapan',
    caption: 'Baru nyoba Toraja Sapan. Earthy notes-nya kuat, pas buat yang demen strong coffee.',
    timestamp: DateTime.now().subtract(const Duration(hours: 5)),
    likes: 89,
    comments: 12,
  ),
  CoffeeStory(
    id: '3',
    username: 'Sarah Wijaya',
    userAvatar: 'https://i.pravatar.cc/150?img=25',
    coffeeImage: 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=500',
    coffeeName: 'Bali Kintamani',
    caption: 'Kintamani sore ini. Citrus notes-nya cocok buat break kerja.',
    timestamp: DateTime.now().subtract(const Duration(hours: 8)),
    likes: 156,
    comments: 23,
  ),
  CoffeeStory(
    id: '4',
    username: 'Andi Pratama',
    userAvatar: 'https://i.pravatar.cc/150?img=33',
    coffeeImage: 'https://images.unsplash.com/photo-1511537190424-bbbab87ac5eb?w=500',
    coffeeName: 'Sumatra Mandheling',
    caption: 'Cold brew Mandheling. Body-nya thick, pas buat siang-siang gini.',
    timestamp: DateTime.now().subtract(const Duration(hours: 12)),
    likes: 201,
    comments: 31,
  ),
  CoffeeStory(
    id: '5',
    username: 'Dina Marlina',
    userAvatar: 'https://i.pravatar.cc/150?img=44',
    coffeeImage: 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?w=500',
    coffeeName: 'Papua Wamena',
    caption: 'Papua Wamena limited edition. Floral sama berry notes-nya unik banget.',
    timestamp: DateTime.now().subtract(const Duration(days: 1)),
    likes: 178,
    comments: 27,
  ),
];

class CoffeeStoryPage extends StatelessWidget {
  const CoffeeStoryPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                'Coffee Stories',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(FontAwesomeIcons.plus),
                  onPressed: () {
                    Get.snackbar(
                      'Info',
                      'Fitur posting story belum tersedia',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: ColorPalette.mocha,
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 16,
                    );
                  },
                ),
              ],
            ),

            // Stories List
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final story = coffeeStories[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _StoryCard(story: story),
                    );
                  },
                  childCount: coffeeStories.length,
                ),
              ),
            ),

            // Bottom Spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryCard extends StatefulWidget {
  final CoffeeStory story;

  const _StoryCard({required this.story});

  @override
  State<_StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<_StoryCard> {
  bool isLiked = false;
  int likeCount = 0;

  @override
  void initState() {
    super.initState();
    likeCount = widget.story.likes;
  }

  void toggleLike() {
    setState(() {
      isLiked = !isLiked;
      likeCount = isLiked ? likeCount + 1 : likeCount - 1;
    });
  }

  String getTimeAgo(DateTime time) {
    final difference = DateTime.now().difference(time);
    if (difference.inDays > 0) {
      return '${difference.inDays}h yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}j yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (User info)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(widget.story.userAvatar),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.story.username,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                        ),
                      ),
                      Text(
                        getTimeAgo(widget.story.timestamp),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: ColorPalette.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  FontAwesomeIcons.ellipsis,
                  size: 18,
                  color: ColorPalette.textLight,
                ),
              ],
            ),
          ),

          // Coffee Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(0),
              bottom: Radius.circular(0),
            ),
            child: Image.network(
              widget.story.coffeeImage,
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 300,
                  color: ColorPalette.mocha.withOpacity(0.2),
                  child: const Icon(
                    FontAwesomeIcons.mugHot,
                    size: 60,
                    color: ColorPalette.mocha,
                  ),
                );
              },
            ),
          ),

          // Actions (Like, Comment, Share)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: toggleLike,
                  child: AnimatedScale(
                    scale: isLiked ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isLiked ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart,
                      size: 22,
                      color: isLiked ? ColorPalette.favoriteRed : ColorPalette.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$likeCount',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                  ),
                ),
                const SizedBox(width: 24),
                const Icon(
                  FontAwesomeIcons.comment,
                  size: 22,
                  color: ColorPalette.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  '${widget.story.comments}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                  ),
                ),
                const Spacer(),
                const Icon(
                  FontAwesomeIcons.share,
                  size: 20,
                  color: ColorPalette.textSecondary,
                ),
              ],
            ),
          ),

          // Coffee Name Tag
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: ColorPalette.mocha.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    FontAwesomeIcons.mugHot,
                    size: 12,
                    color: ColorPalette.mocha,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.story.coffeeName,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ColorPalette.mocha,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Caption
          Padding(
            padding: const EdgeInsets.all(16),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: isDark ? ColorPalette.cream : ColorPalette.textSecondary,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: '${widget.story.username} ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: widget.story.caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
