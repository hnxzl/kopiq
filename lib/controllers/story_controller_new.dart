import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/story_model.dart';
import '../models/story_comment_model.dart';
import '../services/notification_service.dart';
import 'auth_controller.dart';

class StoryController extends GetxController {
  final _supabase = Supabase.instance.client;
  final _notif = NotificationService();

  var isLoading = false.obs;
  var isUploading = false.obs;
  var stories = <StoryModel>[].obs;
  var groupedStories = <UserStoryGroup>[].obs;
  var myStories = <StoryModel>[].obs;
  var currentGroupIndex = 0.obs;
  var currentStoryIndex = 0.obs;
  var storyComments = <StoryCommentModel>[].obs;
  var isLoadingComments = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStories();
  }

  Future<void> fetchStories() async {
    try {
      isLoading.value = true;

      final currentUserId = Get.find<AuthController>().currentUser.value?.id;

      final response = await _supabase
          .from('stories')
          .select('''
            *,
            profiles (
              full_name,
              avatar_url
            ),
            story_likes (
              user_id
            ),
            story_comments (
              id
            )
          ''')
          .eq('is_active', true)
          .gt('expires_at', DateTime.now().toIso8601String())
          .order('created_at', ascending: false);

      final storyList = (response as List).map((json) {
        final likes = json['story_likes'] as List? ?? [];
        final isLiked =
            currentUserId != null &&
            likes.any((like) => like['user_id'] == currentUserId);

        return StoryModel.fromJson({
          ...json,
          'like_count': likes.length,
          'comment_count': (json['story_comments'] as List?)?.length ?? 0,
          'is_liked': isLiked,
        });
      }).toList();

      stories.assignAll(storyList);
      _groupStoriesByUser(storyList);
    } catch (e) {
      debugPrint('Error fetching stories: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _groupStoriesByUser(List<StoryModel> storyList) {
    final Map<String, List<StoryModel>> userStoriesMap = {};

    for (final story in storyList) {
      if (!userStoriesMap.containsKey(story.userId)) {
        userStoriesMap[story.userId] = [];
      }
      userStoriesMap[story.userId]!.add(story);
    }

    final groups = userStoriesMap.entries.map((entry) {
      final userStories = entry.value;
      userStories.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      final latestStory = userStories.reduce(
        (a, b) => a.createdAt.isAfter(b.createdAt) ? a : b,
      );

      return UserStoryGroup(
        userId: entry.key,
        userName: latestStory.userName ?? 'User',
        userAvatar: latestStory.userAvatar,
        stories: userStories,
        latestStoryTime: latestStory.createdAt,
      );
    }).toList();

    groups.sort((a, b) => b.latestStoryTime.compareTo(a.latestStoryTime));

    groupedStories.assignAll(groups);
  }

  Future<void> fetchMyStories() async {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId == null) return;

    try {
      final response = await _supabase
          .from('stories')
          .select('''
            *,
            profiles (
              full_name,
              avatar_url
            ),
            story_likes (
              user_id
            ),
            story_comments (
              id
            )
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final myStoryList = (response as List).map((json) {
        final likes = json['story_likes'] as List? ?? [];
        return StoryModel.fromJson({
          ...json,
          'like_count': likes.length,
          'comment_count': (json['story_comments'] as List?)?.length ?? 0,
        });
      }).toList();

      myStories.assignAll(myStoryList);
    } catch (e) {
      debugPrint('Error fetching my stories: $e');
    }
  }

  Future<bool> addStory({required File imageFile, String? caption}) async {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId == null) {
      _showLoginRequired();
      return false;
    }

    try {
      isUploading.value = true;

      final fileName = '${userId}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final bytes = await imageFile.readAsBytes();

      await _supabase.storage
          .from('story-images')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      final imageUrl = _supabase.storage
          .from('story-images')
          .getPublicUrl(fileName);

      final response = await _supabase
          .from('stories')
          .insert({
            'user_id': userId,
            'image_url': imageUrl,
            'caption': caption,
            'expires_at': DateTime.now()
                .add(const Duration(hours: 24))
                .toIso8601String(),
          })
          .select('''
            *,
            profiles (
              full_name,
              avatar_url
            )
          ''')
          .single();

      final story = StoryModel.fromJson(response);

      stories.insert(0, story);
      myStories.insert(0, story);

      _groupStoriesByUser(stories);

      _notif.showSuccess(
        title: 'Berhasil! 🎉',
        message: 'Story kamu berhasil diposting!',
      );

      return true;
    } catch (e) {
      debugPrint('Error adding story: $e');
      _showError('Gagal menambahkan story.');
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> toggleLike(String storyId) async {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId == null) {
      _showLoginRequired();
      return;
    }

    try {
      final storyIndex = stories.indexWhere((s) => s.id == storyId);
      if (storyIndex == -1) return;

      final story = stories[storyIndex];
      final isCurrentlyLiked = story.isLiked;

      stories[storyIndex] = story.copyWith(
        isLiked: !isCurrentlyLiked,
        likeCount: isCurrentlyLiked ? story.likeCount - 1 : story.likeCount + 1,
      );

      if (isCurrentlyLiked) {
        await _supabase
            .from('story_likes')
            .delete()
            .eq('story_id', storyId)
            .eq('user_id', userId);
      } else {
        await _supabase.from('story_likes').insert({
          'story_id': storyId,
          'user_id': userId,
        });
      }

      _updateStoryInGroups(stories[storyIndex]);
    } catch (e) {
      debugPrint('Error toggling like: $e');
      fetchStories();
    }
  }

  Future<void> fetchComments(String storyId) async {
    try {
      isLoadingComments.value = true;

      final response = await _supabase
          .from('story_comments')
          .select('''
            *,
            profiles (
              full_name,
              avatar_url
            )
          ''')
          .eq('story_id', storyId)
          .order('created_at', ascending: true);

      final comments = (response as List)
          .map((json) => StoryCommentModel.fromJson(json))
          .toList();

      storyComments.assignAll(comments);
    } catch (e) {
      debugPrint('Error fetching comments: $e');
    } finally {
      isLoadingComments.value = false;
    }
  }

  Future<bool> addComment(String storyId, String content) async {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId == null) {
      _showLoginRequired();
      return false;
    }

    if (content.trim().isEmpty) return false;

    try {
      final response = await _supabase
          .from('story_comments')
          .insert({
            'story_id': storyId,
            'user_id': userId,
            'content': content.trim(),
          })
          .select('''
            *,
            profiles (
              full_name,
              avatar_url
            )
          ''')
          .single();

      final comment = StoryCommentModel.fromJson(response);
      storyComments.add(comment);

      final storyIndex = stories.indexWhere((s) => s.id == storyId);
      if (storyIndex != -1) {
        stories[storyIndex] = stories[storyIndex].copyWith(
          commentCount: stories[storyIndex].commentCount + 1,
        );
        _updateStoryInGroups(stories[storyIndex]);
      }

      return true;
    } catch (e) {
      debugPrint('Error adding comment: $e');
      _showError('Gagal menambahkan komentar.');
      return false;
    }
  }

  Future<void> deleteComment(String commentId, String storyId) async {
    final userId = Get.find<AuthController>().currentUser.value?.id;

    try {
      await _supabase
          .from('story_comments')
          .delete()
          .eq('id', commentId)
          .eq('user_id', userId!);

      storyComments.removeWhere((c) => c.id == commentId);

      final storyIndex = stories.indexWhere((s) => s.id == storyId);
      if (storyIndex != -1) {
        stories[storyIndex] = stories[storyIndex].copyWith(
          commentCount: stories[storyIndex].commentCount - 1,
        );
        _updateStoryInGroups(stories[storyIndex]);
      }
    } catch (e) {
      debugPrint('Error deleting comment: $e');
    }
  }

  Future<bool> deleteStory(String storyId) async {
    final userId = Get.find<AuthController>().currentUser.value?.id;

    final story = stories.firstWhereOrNull((s) => s.id == storyId);
    if (story == null || story.userId != userId) {
      _showError('Anda tidak bisa menghapus story ini.');
      return false;
    }

    try {
      await _supabase.from('stories').delete().eq('id', storyId);

      stories.removeWhere((s) => s.id == storyId);
      myStories.removeWhere((s) => s.id == storyId);
      _groupStoriesByUser(stories);

      _notif.showSuccess(title: 'Berhasil', message: 'Story dihapus.');

      return true;
    } catch (e) {
      _showError('Gagal menghapus story.');
      return false;
    }
  }

  void _updateStoryInGroups(StoryModel updatedStory) {
    for (var i = 0; i < groupedStories.length; i++) {
      final group = groupedStories[i];
      final storyIndex = group.stories.indexWhere(
        (s) => s.id == updatedStory.id,
      );
      if (storyIndex != -1) {
        group.stories[storyIndex] = updatedStory;
        groupedStories[i] = group;
        break;
      }
    }
  }

  Future<void> viewStory(String storyId) async {
    try {
      await _supabase.rpc(
        'increment_story_view',
        params: {'story_id': storyId},
      );
    } catch (e) {
      debugPrint('Error incrementing view: $e');
    }
  }

  void nextStory() {
    final currentGroup = groupedStories[currentGroupIndex.value];
    if (currentStoryIndex.value < currentGroup.stories.length - 1) {
      currentStoryIndex.value++;
    } else if (currentGroupIndex.value < groupedStories.length - 1) {
      currentGroupIndex.value++;
      currentStoryIndex.value = 0;
    }
  }

  void previousStory() {
    if (currentStoryIndex.value > 0) {
      currentStoryIndex.value--;
    } else if (currentGroupIndex.value > 0) {
      currentGroupIndex.value--;
      final prevGroup = groupedStories[currentGroupIndex.value];
      currentStoryIndex.value = prevGroup.stories.length - 1;
    }
  }

  void goToGroup(int groupIndex) {
    if (groupIndex >= 0 && groupIndex < groupedStories.length) {
      currentGroupIndex.value = groupIndex;
      currentStoryIndex.value = 0;
    }
  }

  void resetIndex() {
    currentGroupIndex.value = 0;
    currentStoryIndex.value = 0;
  }

  bool isMyStory(String storyId) {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    final story = stories.firstWhereOrNull((s) => s.id == storyId);
    return story?.userId == userId;
  }

  void _showLoginRequired() {
    _notif.showWarning(
      title: 'Login Diperlukan',
      message: 'Silakan login untuk melakukan aksi ini.',
    );
  }

  void _showError(String message) {
    _notif.showError(title: 'Error', message: message);
  }
}
