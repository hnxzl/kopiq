class StoryCommentModel {
  final String id;
  final String storyId;
  final String userId;
  final String? userName;
  final String? userAvatar;
  final String content;
  final DateTime createdAt;

  StoryCommentModel({
    required this.id,
    required this.storyId,
    required this.userId,
    this.userName,
    this.userAvatar,
    required this.content,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory StoryCommentModel.fromJson(Map<String, dynamic> json) {
    return StoryCommentModel(
      id: json['id']?.toString() ?? '',
      storyId: json['story_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['profiles']?['full_name'] ?? json['user_name'],
      userAvatar: json['profiles']?['avatar_url'] ?? json['user_avatar'],
      content: json['content'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'story_id': storyId, 'user_id': userId, 'content': content};
  }

  StoryCommentModel copyWith({
    String? id,
    String? storyId,
    String? userId,
    String? userName,
    String? userAvatar,
    String? content,
    DateTime? createdAt,
  }) {
    return StoryCommentModel(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
