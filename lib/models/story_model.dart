class StoryModel {
  final String id;
  final String userId;
  final String? userName;
  final String? userAvatar;
  final String imageUrl;
  final String? caption;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool isActive;
  final int viewCount;
  final int likeCount;
  final int commentCount;
  final bool isLiked;

  StoryModel({
    required this.id,
    required this.userId,
    this.userName,
    this.userAvatar,
    required this.imageUrl,
    this.caption,
    DateTime? createdAt,
    DateTime? expiresAt,
    this.isActive = true,
    this.viewCount = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
  }) : createdAt = createdAt ?? DateTime.now(),
       expiresAt = expiresAt ?? DateTime.now().add(const Duration(hours: 24));

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['profiles']?['full_name'] ?? json['user_name'],
      userAvatar: json['profiles']?['avatar_url'] ?? json['user_avatar'],
      imageUrl: json['image_url'] ?? '',
      caption: json['caption'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'])
          : DateTime.now().add(const Duration(hours: 24)),
      isActive: json['is_active'] ?? true,
      viewCount: json['view_count'] ?? 0,
      likeCount: json['like_count'] ?? json['story_likes']?.length ?? 0,
      commentCount:
          json['comment_count'] ?? json['story_comments']?.length ?? 0,
      isLiked: json['is_liked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'image_url': imageUrl,
      'caption': caption,
      'expires_at': expiresAt.toIso8601String(),
      'is_active': isActive,
    };
  }

  StoryModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? imageUrl,
    String? caption,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isActive,
    int? viewCount,
    int? likeCount,
    int? commentCount,
    bool? isLiked,
  }) {
    return StoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      imageUrl: imageUrl ?? this.imageUrl,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

class UserStoryGroup {
  final String userId;
  final String userName;
  final String? userAvatar;
  final List<StoryModel> stories;
  final DateTime latestStoryTime;
  final bool hasUnseenStories;

  UserStoryGroup({
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.stories,
    DateTime? latestStoryTime,
    this.hasUnseenStories = true,
  }) : latestStoryTime = latestStoryTime ?? DateTime.now();

  StoryModel? get latestStory => stories.isNotEmpty ? stories.first : null;

  List<StoryModel> get sortedStories {
    final sorted = List<StoryModel>.from(stories);
    sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt)); // oldest first
    return sorted;
  }
}
