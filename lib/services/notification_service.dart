import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import '../utils/color_palette.dart';

/// Service untuk local push notifications menggunakan awesome_notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// Initialize awesome notifications
  Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      null, // null = default app icon
      [
        NotificationChannel(
          channelKey: 'kopiq_channel',
          channelName: 'KopiQ Notifications',
          channelDescription: 'Notifikasi dari aplikasi KopiQ',
          defaultColor: ColorPalette.espresso,
          ledColor: ColorPalette.mocha,
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
        NotificationChannel(
          channelKey: 'kopiq_orders',
          channelName: 'Order Updates',
          channelDescription: 'Update status pesanan',
          defaultColor: ColorPalette.espresso,
          ledColor: ColorPalette.mocha,
          importance: NotificationImportance.High,
          channelShowBadge: true,
        ),
        NotificationChannel(
          channelKey: 'kopiq_social',
          channelName: 'Social Notifications',
          channelDescription: 'Like, komentar, dan interaksi sosial',
          defaultColor: ColorPalette.favoriteRed,
          ledColor: ColorPalette.favoriteRed,
          importance: NotificationImportance.Default,
          channelShowBadge: true,
        ),
      ],
      debug: true,
    );

    // Request notification permission
    await requestPermission();
  }

  /// Request notification permission
  Future<bool> requestPermission() async {
    return await AwesomeNotifications().isNotificationAllowed().then((allowed) {
      if (!allowed) {
        return AwesomeNotifications().requestPermissionToSendNotifications();
      }
      return true;
    });
  }

  /// Show general notification
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    String channelKey = 'kopiq_channel',
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: channelKey,
        title: title,
        body: body,
        payload: payload != null ? {'data': payload} : null,
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  /// Show order update notification
  Future<void> showOrderNotification({
    required String title,
    required String body,
    String? orderId,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: 'kopiq_orders',
        title: title,
        body: body,
        payload: orderId != null ? {'orderId': orderId} : null,
        notificationLayout: NotificationLayout.Default,
        category: NotificationCategory.Status,
      ),
    );
  }

  /// Show social notification (like, comment, etc)
  Future<void> showSocialNotification({
    required String title,
    required String body,
    String? storyId,
    String? imageUrl,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: 'kopiq_social',
        title: title,
        body: body,
        payload: storyId != null ? {'storyId': storyId} : null,
        notificationLayout: imageUrl != null
            ? NotificationLayout.BigPicture
            : NotificationLayout.Default,
        bigPicture: imageUrl,
        category: NotificationCategory.Social,
      ),
    );
  }

  /// Show notification with big picture (for stories)
  Future<void> showBigPictureNotification({
    required String title,
    required String body,
    required String imageUrl,
    String? payload,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: 'kopiq_social',
        title: title,
        body: body,
        payload: payload != null ? {'data': payload} : null,
        notificationLayout: NotificationLayout.BigPicture,
        bigPicture: imageUrl,
      ),
    );
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await AwesomeNotifications().cancelAll();
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await AwesomeNotifications().cancel(id);
  }

  // ==================== IN-APP NOTIFICATIONS ====================
  // In-app toast notifications with glassmorphism effect

  /// Show success notification (green tint)
  Future<void> showSuccess({
    required String title,
    required String message,
  }) async {
    _showInAppNotification(
      title: title,
      message: message,
      icon: Icons.check_circle_rounded,
      backgroundColor: const Color(0xFF2E7D32).withOpacity(0.85),
      iconColor: const Color(0xFF81C784),
    );
  }

  /// Show error notification (red tint)
  Future<void> showError({
    required String title,
    required String message,
  }) async {
    _showInAppNotification(
      title: title,
      message: message,
      icon: Icons.error_rounded,
      backgroundColor: const Color(0xFFC62828).withOpacity(0.85),
      iconColor: const Color(0xFFEF9A9A),
    );
  }

  /// Show warning notification (orange tint)
  Future<void> showWarning({
    required String title,
    required String message,
  }) async {
    _showInAppNotification(
      title: title,
      message: message,
      icon: Icons.warning_rounded,
      backgroundColor: const Color(0xFFE65100).withOpacity(0.85),
      iconColor: const Color(0xFFFFCC80),
    );
  }

  /// Show info notification (blue tint)
  Future<void> showInfo({
    required String title,
    required String message,
  }) async {
    _showInAppNotification(
      title: title,
      message: message,
      icon: Icons.info_rounded,
      backgroundColor: ColorPalette.espresso.withOpacity(0.9),
      iconColor: ColorPalette.latte,
    );
  }

  /// Internal method to show in-app notification with glassmorphism
  void _showInAppNotification({
    required String title,
    required String message,
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 16,
      duration: const Duration(seconds: 3),
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
      animationDuration: const Duration(milliseconds: 400),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.25),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  /// Set up notification listeners
  void setListeners({
    required Function(ReceivedNotification) onNotificationCreated,
    required Function(ReceivedNotification) onNotificationDisplayed,
    required Function(ReceivedAction) onActionReceived,
  }) {
    AwesomeNotifications().setListeners(
      onNotificationCreatedMethod: (notification) async {
        onNotificationCreated(notification);
      },
      onNotificationDisplayedMethod: (notification) async {
        onNotificationDisplayed(notification);
      },
      onActionReceivedMethod: (action) async {
        onActionReceived(action);
      },
    );
  }
}
