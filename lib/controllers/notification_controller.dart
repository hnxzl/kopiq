import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import 'auth_controller.dart';

class NotificationController extends GetxController {
  final _supabase = Supabase.instance.client;
  final _notif = NotificationService();

  var isLoading = false.obs;
  var notifications = <NotificationModel>[].obs;
  var unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    final authController = Get.find<AuthController>();
    ever(authController.isLoggedIn, (isLoggedIn) {
      if (isLoggedIn) {
        fetchNotifications();
        _subscribeToNotifications();
      } else {
        notifications.clear();
        unreadCount.value = 0;
      }
    });

    if (authController.isLoggedIn.value) {
      fetchNotifications();
      _subscribeToNotifications();
    }
  }

  void _subscribeToNotifications() {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId == null) return;

    _supabase
        .channel('notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final newNotif = NotificationModel.fromJson(payload.newRecord);
            notifications.insert(0, newNotif);
            unreadCount.value++;
            _showNotificationSnackbar(newNotif);
          },
        )
        .subscribe();
  }

  Future<void> fetchNotifications() async {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId == null) return;

    try {
      isLoading.value = true;

      final response = await _supabase
          .from('notifications')
          .select('''
            *,
            from_user:from_user_id (
              full_name,
              avatar_url
            )
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      final notifList = (response as List)
          .map((json) => NotificationModel.fromJson(json))
          .toList();

      notifications.assignAll(notifList);
      unreadCount.value = notifList.where((n) => !n.isRead).length;
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);

      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        notifications[index] = notifications[index].copyWith(isRead: true);
        unreadCount.value = notifications.where((n) => !n.isRead).length;
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    final userId = Get.find<AuthController>().currentUser.value?.id;
    if (userId == null) return;

    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);

      notifications.value = notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      unreadCount.value = 0;
    } catch (e) {
      debugPrint('Error marking all as read: $e');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _supabase.from('notifications').delete().eq('id', notificationId);

      notifications.removeWhere((n) => n.id == notificationId);
      unreadCount.value = notifications.where((n) => !n.isRead).length;
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  void _showNotificationSnackbar(NotificationModel notif) {
    _notif.showSocialNotification(
      title: _getNotificationTitle(notif.type),
      body: notif.message,
    );
  }

  String _getNotificationTitle(String type) {
    switch (type) {
      case 'like':
        return '❤️ Like Baru';
      case 'comment':
        return '💬 Komentar Baru';
      case 'follow':
        return '👤 Follower Baru';
      case 'order':
        return '📦 Update Pesanan';
      default:
        return '🔔 Notifikasi';
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'like':
        return Icons.favorite;
      case 'comment':
        return Icons.chat_bubble;
      case 'follow':
        return Icons.person_add;
      case 'order':
        return Icons.local_shipping;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'like':
        return Colors.red;
      case 'comment':
        return Colors.blue;
      case 'follow':
        return Colors.green;
      case 'order':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
