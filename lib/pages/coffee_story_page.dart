import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../utils/color_palette.dart';
import '../controllers/story_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/story_model.dart';
import 'add_story_page.dart';
import 'comments_bottom_sheet.dart';
import 'story_viewer_page.dart';

class CoffeeStoryPage extends StatelessWidget {
  const CoffeeStoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storyController = Get.find<StoryController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => storyController.fetchStories(),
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
                  if (authController.isLoggedIn.value)
                    IconButton(
                      icon: const Icon(FontAwesomeIcons.plus),
                      onPressed: () => Get.to(() => const AddStoryPage()),
                    ),
                ],
              ),

              // Stories List
              Obx(() {
                if (storyController.isLoading.value) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (storyController.stories.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FontAwesomeIcons.mugHot,
                            size: 64,
                            color: ColorPalette.mocha.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada story',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? ColorPalette.latte
                                  : ColorPalette.espresso,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Jadilah yang pertama berbagi\npengalaman kopimu!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: ColorPalette.textLight,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (authController.isLoggedIn.value)
                            ElevatedButton.icon(
                              onPressed: () =>
                                  Get.to(() => const AddStoryPage()),
                              icon: const Icon(FontAwesomeIcons.plus, size: 16),
                              label: const Text('Buat Story'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorPalette.mocha,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final story = storyController.stories[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _StoryCard(story: story),
                      );
                    }, childCount: storyController.stories.length),
                  ),
                );
              }),

              // Bottom Spacing
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  final StoryModel story;

  const _StoryCard({required this.story});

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

  void _toggleLike() {
    final storyController = Get.find<StoryController>();
    storyController.toggleLike(story.id);
  }

  void _showComments() {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentsBottomSheet(story: story),
    );
  }

  void _showDeleteConfirmation() {
    final authController = Get.find<AuthController>();
    final storyController = Get.find<StoryController>();

    if (authController.currentUser.value?.id != story.userId) return;

    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Story'),
        content: const Text('Yakin ingin menghapus story ini?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              Get.back();
              await storyController.deleteStory(story.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _viewStory() {
    final storyController = Get.find<StoryController>();
    // Find the group index for this story
    final groupIndex = storyController.groupedStories.indexWhere(
      (g) => g.userId == story.userId,
    );
    if (groupIndex != -1) {
      Get.to(() => StoryViewerPage(initialGroupIndex: groupIndex));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authController = Get.find<AuthController>();
    final storyController = Get.find<StoryController>();
    final isMyStory = authController.currentUser.value?.id == story.userId;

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
                GestureDetector(
                  onTap: _viewStory,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [ColorPalette.mocha, ColorPalette.favoriteRed],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: isDark
                          ? ColorPalette.backgroundDark
                          : Colors.white,
                      backgroundImage: story.userAvatar != null
                          ? NetworkImage(story.userAvatar!)
                          : null,
                      child: story.userAvatar == null
                          ? const Icon(FontAwesomeIcons.user, size: 16)
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _viewStory,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          story.userName ?? 'User',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso,
                          ),
                        ),
                        Text(
                          getTimeAgo(story.createdAt),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: ColorPalette.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isMyStory)
                  PopupMenuButton<String>(
                    icon: Icon(
                      FontAwesomeIcons.ellipsis,
                      size: 18,
                      color: ColorPalette.textLight,
                    ),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _showDeleteConfirmation();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text('Hapus', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Icon(
                    FontAwesomeIcons.ellipsis,
                    size: 18,
                    color: ColorPalette.textLight,
                  ),
              ],
            ),
          ),

          // Story Image (tap to view story) - Instagram style (no crop)
          GestureDetector(
            onTap: _viewStory,
            onDoubleTap: _toggleLike,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 200, maxHeight: 500),
              child: Image.network(
                story.imageUrl,
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 300,
                    color: ColorPalette.mocha.withOpacity(0.2),
                    child: const Center(
                      child: Icon(
                        FontAwesomeIcons.mugHot,
                        size: 60,
                        color: ColorPalette.mocha,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Actions (Like, Comment, Share)
          Obx(() {
            final updatedStory =
                storyController.stories.firstWhereOrNull(
                  (s) => s.id == story.id,
                ) ??
                story;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Like Button
                  GestureDetector(
                    onTap: _toggleLike,
                    child: AnimatedScale(
                      scale: updatedStory.isLiked ? 1.2 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        updatedStory.isLiked
                            ? FontAwesomeIcons.solidHeart
                            : FontAwesomeIcons.heart,
                        size: 22,
                        color: updatedStory.isLiked
                            ? ColorPalette.favoriteRed
                            : ColorPalette.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${updatedStory.likeCount}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? ColorPalette.latte
                          : ColorPalette.espresso,
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Comment Button
                  GestureDetector(
                    onTap: _showComments,
                    child: Row(
                      children: [
                        const Icon(
                          FontAwesomeIcons.comment,
                          size: 20,
                          color: ColorPalette.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${updatedStory.commentCount}',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? ColorPalette.latte
                                : ColorPalette.espresso,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Share Button
                  const Icon(
                    FontAwesomeIcons.share,
                    size: 20,
                    color: ColorPalette.textSecondary,
                  ),
                ],
              ),
            );
          }),

          // Caption
          if (story.caption != null && story.caption!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: isDark
                        ? ColorPalette.cream
                        : ColorPalette.textSecondary,
                    height: 1.5,
                  ),
                  children: [
                    TextSpan(
                      text: '${story.userName ?? 'User'} ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: story.caption),
                  ],
                ),
              ),
            ),

          // Comments Preview (max 2)
          _CommentsPreview(story: story, onTap: _showComments),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// Widget untuk preview komentar (max 2)
class _CommentsPreview extends StatelessWidget {
  final StoryModel story;
  final VoidCallback onTap;

  const _CommentsPreview({required this.story, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final storyController = Get.find<StoryController>();

    return Obx(() {
      final updatedStory =
          storyController.stories.firstWhereOrNull((s) => s.id == story.id) ??
          story;

      if (updatedStory.commentCount == 0) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // View all comments button
            if (updatedStory.commentCount > 2)
              GestureDetector(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Lihat semua ${updatedStory.commentCount} komentar',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: ColorPalette.textLight,
                    ),
                  ),
                ),
              ),

            // Show "Lihat komentar" untuk open comments
            GestureDetector(
              onTap: onTap,
              child: Text(
                updatedStory.commentCount > 0
                    ? 'Lihat ${updatedStory.commentCount} komentar'
                    : 'Tambah komentar...',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: ColorPalette.textLight,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
