import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../controllers/story_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/story_model.dart';
import '../utils/color_palette.dart';
import 'comments_bottom_sheet.dart';

/// Halaman untuk melihat Stories (seperti Instagram)
/// Mendukung grouped stories per user
class StoryViewerPage extends StatefulWidget {
  final int initialGroupIndex;

  const StoryViewerPage({super.key, this.initialGroupIndex = 0});

  @override
  State<StoryViewerPage> createState() => _StoryViewerPageState();
}

class _StoryViewerPageState extends State<StoryViewerPage>
    with SingleTickerProviderStateMixin {
  late PageController _groupPageController;
  late AnimationController _progressController;
  int _currentGroupIndex = 0;
  int _currentStoryIndex = 0;
  bool _isPaused = false;
  bool _isDeleting = false;

  StoryController get _storyController => Get.find<StoryController>();
  AuthController get _authController => Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _currentGroupIndex = widget.initialGroupIndex;
    _groupPageController = PageController(
      initialPage: widget.initialGroupIndex,
    );
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });

    _progressController.forward();
  }

  @override
  void dispose() {
    _groupPageController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  List<UserStoryGroup> get _groups => _storyController.groupedStories;

  UserStoryGroup get _currentGroup => _groups[_currentGroupIndex];

  StoryModel get _currentStory => _currentGroup.stories[_currentStoryIndex];

  void _nextStory() {
    // Cek apakah masih ada story di group ini
    if (_currentStoryIndex < _currentGroup.stories.length - 1) {
      setState(() {
        _currentStoryIndex++;
      });
      _progressController.reset();
      _progressController.forward();
    } else {
      // Pindah ke group berikutnya
      if (_currentGroupIndex < _groups.length - 1) {
        _groupPageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        Get.back();
      }
    }
  }

  void _previousStory() {
    // Cek apakah bisa mundur di group ini
    if (_currentStoryIndex > 0) {
      setState(() {
        _currentStoryIndex--;
      });
      _progressController.reset();
      _progressController.forward();
    } else {
      // Pindah ke group sebelumnya
      if (_currentGroupIndex > 0) {
        _groupPageController.previousPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _onGroupPageChanged(int index) {
    setState(() {
      _currentGroupIndex = index;
      _currentStoryIndex = 0;
    });
    _progressController.reset();
    _progressController.forward();
  }

  void _pauseStory() {
    if (!_isPaused) {
      _progressController.stop();
      setState(() {
        _isPaused = true;
      });
    }
  }

  void _resumeStory() {
    if (_isPaused) {
      _progressController.forward();
      setState(() {
        _isPaused = false;
      });
    }
  }

  void _toggleLike() {
    _storyController.toggleLike(_currentStory.id);
  }

  void _showComments() {
    _pauseStory();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentsBottomSheet(story: _currentStory),
    ).whenComplete(() {
      _resumeStory();
    });
  }

  bool get _isMyStory {
    final currentUserId = _authController.currentUser.value?.id;
    return currentUserId != null && _currentStory.userId == currentUserId;
  }

  void _showDeleteConfirmation() {
    if (_isDeleting) return; // Prevent double-click

    _pauseStory();
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Story'),
        content: const Text('Yakin ingin menghapus story ini?'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _resumeStory();
            },
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              if (_isDeleting) return;

              setState(() => _isDeleting = true);
              Get.back(); // Close dialog first

              final storyIdToDelete = _currentStory.id;
              final success = await _storyController.deleteStory(
                storyIdToDelete,
              );

              if (!mounted) return;
              setState(() => _isDeleting = false);

              if (success) {
                // Story deleted - close viewer completely
                Get.back();
              } else {
                _resumeStory();
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
      barrierDismissible: false, // Can't dismiss by tapping outside
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (_storyController.groupedStories.isEmpty) {
          return const Center(
            child: Text(
              'Tidak ada story',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return GestureDetector(
          onTapUp: (details) {
            final screenWidth = MediaQuery.of(context).size.width;
            if (details.globalPosition.dx < screenWidth / 3) {
              _previousStory();
            } else if (details.globalPosition.dx > screenWidth * 2 / 3) {
              _nextStory();
            }
          },
          onLongPressStart: (_) => _pauseStory(),
          onLongPressEnd: (_) => _resumeStory(),
          child: PageView.builder(
            controller: _groupPageController,
            onPageChanged: _onGroupPageChanged,
            itemCount: _groups.length,
            itemBuilder: (context, groupIndex) {
              return _buildStoryView(groupIndex);
            },
          ),
        );
      }),
    );
  }

  Widget _buildStoryView(int groupIndex) {
    final group = _groups[groupIndex];
    final isCurrentGroup = groupIndex == _currentGroupIndex;
    final storyIndex = isCurrentGroup ? _currentStoryIndex : 0;
    final story = group.stories[storyIndex];

    return Stack(
      fit: StackFit.expand,
      children: [
        // Background
        Container(color: Colors.black),

        // Story Image (Instagram style - no crop)
        Center(
          child: CachedNetworkImage(
            imageUrl: story.imageUrl,
            fit: BoxFit.contain,
            placeholder: (context, url) => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            errorWidget: (context, url, error) => const Center(
              child: Icon(Icons.error, color: Colors.white, size: 48),
            ),
          ),
        ),

        // Gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.6),
                Colors.transparent,
                Colors.transparent,
                Colors.black.withOpacity(0.6),
              ],
              stops: const [0.0, 0.2, 0.8, 1.0],
            ),
          ),
        ),

        // Progress Indicators
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 8,
          right: 8,
          child: Row(
            children: List.generate(group.stories.length, (index) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: isCurrentGroup && index == _currentStoryIndex
                        ? AnimatedBuilder(
                            animation: _progressController,
                            builder: (context, child) {
                              return LinearProgressIndicator(
                                value: _progressController.value,
                                backgroundColor: Colors.white30,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              );
                            },
                          )
                        : LinearProgressIndicator(
                            value: isCurrentGroup && index < _currentStoryIndex
                                ? 1.0
                                : 0.0,
                            backgroundColor: Colors.white30,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                  ),
                ),
              );
            }),
          ),
        ),

        // Header (User info & Close button)
        Positioned(
          top: MediaQuery.of(context).padding.top + 20,
          left: 16,
          right: 16,
          child: _buildHeader(story, group),
        ),

        // Caption
        if (story.caption != null && story.caption!.isNotEmpty)
          Positioned(
            bottom: 120,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                story.caption!,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
              ),
            ),
          ),

        // Bottom Actions (Like, Comment)
        Positioned(
          bottom: 40,
          left: 16,
          right: 16,
          child: _buildBottomActions(story),
        ),
      ],
    );
  }

  Widget _buildHeader(StoryModel story, UserStoryGroup group) {
    return Row(
      children: [
        // Avatar
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            image: group.userAvatar != null
                ? DecorationImage(
                    image: CachedNetworkImageProvider(group.userAvatar!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: group.userAvatar == null
              ? const Icon(Icons.person, color: Colors.white, size: 24)
              : null,
        ),
        const SizedBox(width: 12),

        // Name & Time
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.userName,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                _getTimeAgo(story.createdAt),
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),

        // Story count indicator
        if (_currentGroup.stories.length > 1)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_currentStoryIndex + 1}/${_currentGroup.stories.length}',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
            ),
          ),

        const SizedBox(width: 4),

        // More options (only for own story)
        if (_isMyStory)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: Colors.white,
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
                    Icon(Icons.delete_outline, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Hapus Story', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          )
        else
          const SizedBox(width: 8),

        // Close button
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ],
    );
  }

  Widget _buildBottomActions(StoryModel story) {
    return Obx(() {
      // Find updated story from controller
      final updatedStory =
          _storyController.stories.firstWhereOrNull((s) => s.id == story.id) ??
          story;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Like Button
          GestureDetector(
            onTap: _toggleLike,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    updatedStory.isLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: updatedStory.isLiked ? Colors.red : Colors.white,
                    size: 24,
                  ),
                  if (updatedStory.likeCount > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '${updatedStory.likeCount}',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Comment Button
          GestureDetector(
            onTap: _showComments,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white,
                    size: 24,
                  ),
                  if (updatedStory.commentCount > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '${updatedStory.commentCount}',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}j lalu';
    } else {
      return '${difference.inDays}h lalu';
    }
  }
}

/// Widget untuk menampilkan preview stories di homepage (grouped)
class StoryPreviewWidget extends StatelessWidget {
  const StoryPreviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final storyController = Get.find<StoryController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (storyController.isLoading.value) {
        return SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 5,
            itemBuilder: (context, index) {
              return Container(
                width: 70,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? ColorPalette.cardBackgroundDark
                            : Colors.grey.shade200,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 50,
                      height: 10,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: isDark
                            ? ColorPalette.cardBackgroundDark
                            : Colors.grey.shade200,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }

      if (storyController.groupedStories.isEmpty) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: storyController.groupedStories.length,
          itemBuilder: (context, index) {
            final group = storyController.groupedStories[index];
            return GestureDetector(
              onTap: () => Get.to(
                () => StoryViewerPage(initialGroupIndex: index),
                transition: Transition.fadeIn,
              ),
              child: Container(
                width: 70,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [ColorPalette.espresso, ColorPalette.mocha],
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? ColorPalette.backgroundDark
                              : Colors.white,
                        ),
                        padding: const EdgeInsets.all(2),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: group.stories.first.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Container(color: Colors.grey.shade300),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.coffee),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (group.stories.length > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color: ColorPalette.espresso,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${group.stories.length}',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Flexible(
                          child: Text(
                            group.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.white70
                                  : ColorPalette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
