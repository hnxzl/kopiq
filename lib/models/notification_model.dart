class NotificationModel {
  final String id;
  final String userId;
  final String? fromUserId;
  final String? fromUserName;
  final String? fromUserAvatar;
  final String type;
  final String? referenceId;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    this.fromUserId,
    this.fromUserName,
    this.fromUserAvatar,
    required this.type,
    this.referenceId,
    required this.message,
    this.isRead = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      fromUserId: json['from_user_id']?.toString(),
      fromUserName: json['from_user']?['full_name'],
      fromUserAvatar: json['from_user']?['avatar_url'],
      type: json['type'] ?? 'like',
      referenceId: json['reference_id']?.toString(),
      message: json['message'] ?? '',
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'from_user_id': fromUserId,
      'type': type,
      'reference_id': referenceId,
      'message': message,
      'is_read': isRead,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? fromUserId,
    String? fromUserName,
    String? fromUserAvatar,
    String? type,
    String? referenceId,
    String? message,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fromUserId: fromUserId ?? this.fromUserId,
      fromUserName: fromUserName ?? this.fromUserName,
      fromUserAvatar: fromUserAvatar ?? this.fromUserAvatar,
      type: type ?? this.type,
      referenceId: referenceId ?? this.referenceId,
      message: message ?? this.message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
