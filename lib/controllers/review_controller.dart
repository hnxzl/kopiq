import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/review_model.dart';
import '../providers/supabase_provider.dart';
import '../services/notification_service.dart';

class ReviewController extends GetxController {
  final SupabaseProvider _provider = SupabaseProvider();
  final _notif = NotificationService();

  var isLoading = false.obs;
  var isSubmitting = false.obs;
  var reviews = <ReviewModel>[].obs;
  var userReview = Rxn<ReviewModel>();
  var ratingSummary = RatingSummary.empty().obs;

  Future<void> fetchReviews(String productId) async {
    try {
      isLoading.value = true;
      final response = await _provider.fetchProductReviews(productId);
      final reviewList = response
          .map((json) => ReviewModel.fromJson(json))
          .toList();

      reviews.assignAll(reviewList);
      ratingSummary.value = RatingSummary.fromReviews(reviewList);

      final userId = _provider.currentUser?.id;
      if (userId != null) {
        final existing = reviewList
            .where((r) => r.userId == userId)
            .firstOrNull;
        userReview.value = existing;
      }
    } catch (e) {
      debugPrint('Error fetching reviews: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> submitReview({
    required String productId,
    required int rating,
    String? comment,
  }) async {
    final userId = _provider.currentUser?.id;
    if (userId == null) {
      _showError('Silakan login terlebih dahulu');
      return false;
    }

    try {
      isSubmitting.value = true;

      await _provider.addReview(
        productId: productId,
        userId: userId,
        rating: rating,
        comment: comment,
      );

      await fetchReviews(productId);

      _notif.showSuccess(
        title: 'Berhasil',
        message: userReview.value != null
            ? 'Review diperbarui!'
            : 'Review ditambahkan!',
      );

      return true;
    } catch (e) {
      debugPrint('Error submitting review: $e');
      _showError('Gagal menyimpan review');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> deleteReview(String reviewId, String productId) async {
    try {
      await _provider.deleteReview(reviewId);
      await fetchReviews(productId);

      _notif.showSuccess(title: 'Berhasil', message: 'Review dihapus');

      return true;
    } catch (e) {
      _showError('Gagal menghapus review');
      return false;
    }
  }

  Future<bool> canReview(String productId) async {
    return _provider.currentUser != null;
  }

  void _showError(String message) {
    _notif.showError(title: 'Error', message: message);
  }
}
