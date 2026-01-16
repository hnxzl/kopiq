import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/notification_controller.dart';
import '../models/notification_model.dart';
import '../utils/color_palette.dart';

/// Halaman Notifikasi
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notificationController = Get.find<NotificationController>();

    return Scaffold(
      backgroundColor: isDark
          ? ColorPalette.backgroundDark
          : ColorPalette.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Notifikasi',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : ColorPalette.espresso,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : ColorPalette.espresso,
          ),
          onPressed: () => Get.back(),
        ),
        actions: [
          // Mark all as read
          Obx(() {
            if (notificationController.unreadCount.value > 0) {
              return TextButton(
                onPressed: () => notificationController.markAllAsRead(),
                child: Text(
                  'Baca Semua',
                  style: GoogleFonts.poppins(
                    color: ColorPalette.espresso,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => notificationController.fetchNotifications(),
        child: Obx(() {
          if (notificationController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (notificationController.notifications.isEmpty) {
            return _buildEmptyState(isDark);
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: notificationController.notifications.length,
            itemBuilder: (context, index) {
              final notification = notificationController.notifications[index];
              return _buildNotificationItem(
                context,
                notification,
                notificationController,
                isDark,
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Belum ada notifikasi',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Notifikasi akan muncul di sini',
            style: GoogleFonts.poppins(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(
    BuildContext context,
    NotificationModel notification,
    NotificationController controller,
    bool isDark,
  ) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => controller.deleteNotification(notification.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: InkWell(
        onTap: () {
          controller.markAsRead(notification.id);
          // Navigate based on notification type
          _handleNotificationTap(notification);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: notification.isRead
                ? Colors.transparent
                : (isDark
                      ? ColorPalette.espresso.withOpacity(0.1)
                      : ColorPalette.espresso.withOpacity(0.05)),
            border: Border(
              bottom: BorderSide(
                color: isDark ? Colors.white10 : Colors.grey.shade200,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon / Avatar
              _buildNotificationIcon(notification, isDark),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title (from user name or type)
                    Text(
                      _getNotificationTitle(notification),
                      style: GoogleFonts.poppins(
                        fontWeight: notification.isRead
                            ? FontWeight.w500
                            : FontWeight.w600,
                        fontSize: 14,
                        color: isDark ? Colors.white : ColorPalette.espresso,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Message
                    Text(
                      notification.message,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: isDark ? Colors.white70 : Colors.grey.shade700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Time
                    Text(
                      _getTimeAgo(notification.createdAt),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              // Unread indicator
              if (!notification.isRead)
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: ColorPalette.espresso,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationModel notification, bool isDark) {
    IconData icon;
    Color backgroundColor;
    Color iconColor;

    switch (notification.type) {
      case 'story_like':
        icon = Icons.favorite;
        backgroundColor = Colors.red.withOpacity(0.1);
        iconColor = Colors.red;
        break;
      case 'story_comment':
        icon = Icons.chat_bubble;
        backgroundColor = Colors.blue.withOpacity(0.1);
        iconColor = Colors.blue;
        break;
      case 'order_status':
        icon = Icons.shopping_bag;
        backgroundColor = Colors.green.withOpacity(0.1);
        iconColor = Colors.green;
        break;
      case 'promo':
        icon = Icons.local_offer;
        backgroundColor = Colors.orange.withOpacity(0.1);
        iconColor = Colors.orange;
        break;
      default:
        icon = Icons.notifications;
        backgroundColor = ColorPalette.espresso.withOpacity(0.1);
        iconColor = ColorPalette.espresso;
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Icon(icon, color: iconColor, size: 24),
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    // Navigate based on type and data
    switch (notification.type) {
      case 'story_like':
      case 'story_comment':
        // Navigate to story viewer
        // Get.to(() => StoryViewerPage(storyId: notification.referenceId));
        break;
      case 'order_status':
        // Navigate to order details
        // Get.to(() => OrderDetailPage(orderId: notification.referenceId));
        break;
      default:
        break;
    }
  }

  String _getNotificationTitle(NotificationModel notification) {
    if (notification.fromUserName != null) {
      return notification.fromUserName!;
    }

    switch (notification.type) {
      case 'story_like':
        return 'Story Disukai';
      case 'story_comment':
        return 'Komentar Baru';
      case 'order_status':
        return 'Update Pesanan';
      case 'promo':
        return 'Promo Spesial';
      default:
        return 'Notifikasi';
    }
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    } else {
      return '${(difference.inDays / 7).floor()} minggu lalu';
    }
  }
}

/// Widget untuk badge notifikasi di AppBar
class NotificationBadge extends StatelessWidget {
  final Widget child;
  final Color? badgeColor;

  const NotificationBadge({super.key, required this.child, this.badgeColor});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized
    if (!Get.isRegistered<NotificationController>()) {
      Get.find<NotificationController>(); // This will trigger lazyPut
    }

    final notificationController = Get.find<NotificationController>();

    return Obx(() {
      final count = notificationController.unreadCount.value;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (count > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: badgeColor ?? Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      );
    });
  }
}
