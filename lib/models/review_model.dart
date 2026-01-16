class ReviewModel {
  final String id;
  final String productId;
  final String userId;
  final String? userName;
  final String? userAvatar;
  final int rating; // 1-5
  final String? comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    this.userName,
    this.userAvatar,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>?;

    return ReviewModel(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? '',
      userId: json['user_id'] ?? '',
      userName: profile?['full_name'] ?? json['user_name'],
      userAvatar: profile?['avatar_url'] ?? json['user_avatar'],
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
    };
  }

  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes} menit lalu';
    } else if (diff.inDays < 1) {
      return '${diff.inHours} jam lalu';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} hari lalu';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }
}

class RatingSummary {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution;

  RatingSummary({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  factory RatingSummary.empty() {
    return RatingSummary(
      averageRating: 0,
      totalReviews: 0,
      ratingDistribution: {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
    );
  }

  factory RatingSummary.fromReviews(List<ReviewModel> reviews) {
    if (reviews.isEmpty) {
      return RatingSummary.empty();
    }

    final totalRating = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    final avg = totalRating / reviews.length;

    final distribution = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (var review in reviews) {
      distribution[review.rating] = (distribution[review.rating] ?? 0) + 1;
    }

    return RatingSummary(
      averageRating: avg,
      totalReviews: reviews.length,
      ratingDistribution: distribution,
    );
  }

  double getPercentage(int star) {
    if (totalReviews == 0) return 0;
    return (ratingDistribution[star] ?? 0) / totalReviews * 100;
  }
}
