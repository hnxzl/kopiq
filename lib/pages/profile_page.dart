import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/theme_controller.dart';
import '../controllers/auth_controller.dart';
import '../services/notification_service.dart';
import '../utils/color_palette.dart';
import 'auth/login_page.dart';
import 'admin/admin_dashboard_page.dart';
import 'order_history_page.dart';
import 'notifications_page.dart';

final _notif = NotificationService();

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final authController = Get.find<AuthController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Profile Header - Dynamic based on login status
              Obx(() {
                if (authController.isLoggedIn.value) {
                  return _buildLoggedInHeader(authController, isDark);
                } else {
                  return _buildGuestHeader(isDark);
                }
              }),

              const SizedBox(height: 24),

              // Admin Dashboard Button (only for admins)
              Obx(() {
                if (authController.isAdmin.value) {
                  return Column(
                    children: [
                      _buildMenuCard(
                        icon: FontAwesomeIcons.chartLine,
                        title: 'Admin Dashboard',
                        subtitle: 'Kelola produk dan pesanan',
                        color: Colors.purple,
                        isDark: isDark,
                        onTap: () => Get.to(() => const AdminDashboardPage()),
                      ),
                      const SizedBox(height: 12),
                    ],
                  );
                }
                return const SizedBox.shrink();
              }),

              // Order History (for logged in users)
              Obx(() {
                if (authController.isLoggedIn.value) {
                  return Column(
                    children: [
                      _buildMenuCard(
                        icon: FontAwesomeIcons.clockRotateLeft,
                        title: 'Riwayat Pesanan',
                        subtitle: 'Lihat status pesanan Anda',
                        color: Colors.blue,
                        isDark: isDark,
                        onTap: () => Get.to(() => const OrderHistoryPage()),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                }
                return const SizedBox.shrink();
              }),

              // Settings Section
              Text(
                'Pengaturan',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                ),
              ),

              const SizedBox(height: 16),

              // Dark Mode Toggle
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? ColorPalette.cardBackgroundDark
                      : ColorPalette.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black38 : ColorPalette.shadow,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ColorPalette.mocha.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Obx(() {
                      return Icon(
                        themeController.isDarkMode.value
                            ? FontAwesomeIcons.moon
                            : FontAwesomeIcons.sun,
                        size: 20,
                        color: ColorPalette.mocha,
                      );
                    }),
                  ),
                  title: Text(
                    'Dark Mode',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? ColorPalette.latte
                          : ColorPalette.espresso,
                    ),
                  ),
                  subtitle: Text(
                    'Ganti tema aplikasi',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: ColorPalette.textLight,
                    ),
                  ),
                  trailing: Obx(() {
                    return Switch(
                      value: themeController.isDarkMode.value,
                      onChanged: (_) => themeController.toggleTheme(),
                      activeColor: ColorPalette.mocha,
                    );
                  }),
                ),
              ),

              const SizedBox(height: 24),

              // About App Section
              Text(
                'Tentang Aplikasi',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? ColorPalette.latte : ColorPalette.espresso,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark
                      ? ColorPalette.cardBackgroundDark
                      : ColorPalette.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black38 : ColorPalette.shadow,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: ColorPalette.mocha.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            FontAwesomeIcons.mugHot,
                            size: 24,
                            color: ColorPalette.mocha,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KopiQ',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? ColorPalette.latte
                                      : ColorPalette.espresso,
                                ),
                              ),
                              Text(
                                'v1.0.0',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: ColorPalette.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'KopiQ adalah aplikasi katalog kopi yang membantu kamu menemukan rasa terbaik dari setiap biji kopi.',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.7,
                        color: isDark
                            ? ColorPalette.cream
                            : ColorPalette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ColorPalette.latte.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dikembangkan untuk:',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: ColorPalette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'UAS Pemrograman Mobile 2',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: isDark
                                  ? ColorPalette.latte
                                  : ColorPalette.espresso,
                            ),
                          ),
                          Text(
                            'Universitas Teknologi Bandung',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: isDark
                                  ? ColorPalette.latte
                                  : ColorPalette.espresso,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // App Info Cards
              Row(
                children: [
                  Expanded(
                    child: _InfoCard(
                      icon: FontAwesomeIcons.code,
                      label: 'Flutter',
                      value: '3.19+',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _InfoCard(
                      icon: FontAwesomeIcons.cubes,
                      label: 'State',
                      value: 'GetX',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Login/Logout Button
              Obx(() {
                final authController = Get.find<AuthController>();
                if (authController.isLoggedIn.value) {
                  return _buildMenuCard(
                    icon: FontAwesomeIcons.rightFromBracket,
                    title: 'Logout',
                    subtitle: 'Keluar dari akun Anda',
                    color: Colors.red,
                    isDark: isDark,
                    onTap: () => _showLogoutDialog(context, authController),
                  );
                } else {
                  return _buildMenuCard(
                    icon: FontAwesomeIcons.rightToBracket,
                    title: 'Login',
                    subtitle: 'Masuk ke akun Anda',
                    color: Colors.green,
                    isDark: isDark,
                    onTap: () => Get.to(() => const LoginPage()),
                  );
                }
              }),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoggedInHeader(AuthController authController, bool isDark) {
    final user = authController.currentUser.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : ColorPalette.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : ColorPalette.shadow,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Notification Button
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              NotificationBadge(
                child: IconButton(
                  icon: Icon(
                    FontAwesomeIcons.bell,
                    color: isDark ? Colors.white70 : ColorPalette.espresso,
                    size: 20,
                  ),
                  onPressed: () => Get.to(() => const NotificationsPage()),
                ),
              ),
            ],
          ),

          // Avatar with edit button
          GestureDetector(
            onTap: () => _showImagePickerOptions(authController),
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        authController.isAdmin.value
                            ? Colors.purple
                            : ColorPalette.mocha,
                        (authController.isAdmin.value
                                ? Colors.purple
                                : ColorPalette.mocha)
                            .withOpacity(0.7),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (authController.isAdmin.value
                                    ? Colors.purple
                                    : ColorPalette.mocha)
                                .withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: user?.avatarUrl != null
                      ? ClipOval(
                          child: Image.network(
                            user!.avatarUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              FontAwesomeIcons.user,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : Icon(
                          authController.isAdmin.value
                              ? FontAwesomeIcons.userShield
                              : FontAwesomeIcons.user,
                          size: 40,
                          color: Colors.white,
                        ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ColorPalette.espresso,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      FontAwesomeIcons.camera,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Name
          Text(
            user?.fullName ?? 'User',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark ? ColorPalette.latte : ColorPalette.espresso,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user?.email ?? '',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: ColorPalette.textLight,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: authController.isAdmin.value
                  ? Colors.purple.withOpacity(0.15)
                  : ColorPalette.mocha.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              authController.isAdmin.value ? '👑 Admin' : '☕ Coffee Lover',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: authController.isAdmin.value
                    ? Colors.purple
                    : ColorPalette.mocha,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestHeader(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : ColorPalette.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : ColorPalette.shadow,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  ColorPalette.mocha,
                  ColorPalette.mocha.withOpacity(0.7),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              FontAwesomeIcons.user,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Guest',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark ? ColorPalette.latte : ColorPalette.espresso,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Login untuk pengalaman lengkap',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: ColorPalette.textLight,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Get.to(() => const LoginPage()),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorPalette.espresso,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Login / Register',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? ColorPalette.cardBackgroundDark : ColorPalette.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black38 : ColorPalette.shadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 8,
          ),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          title: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark ? ColorPalette.latte : ColorPalette.espresso,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: ColorPalette.textLight,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: ColorPalette.textLight,
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthController authController) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Apakah Anda yakin ingin keluar?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              authController.signOut();
            },
            child: Text(
              'Logout',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showImagePickerOptions(AuthController authController) {
    final isDark = Get.isDarkMode;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? ColorPalette.cardBackgroundDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Ubah Foto Profil',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : ColorPalette.espresso,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageOption(
                  icon: FontAwesomeIcons.camera,
                  label: 'Kamera',
                  onTap: () async {
                    Get.back();
                    await _pickImage(ImageSource.camera, authController);
                  },
                  isDark: isDark,
                ),
                _buildImageOption(
                  icon: FontAwesomeIcons.images,
                  label: 'Galeri',
                  onTap: () async {
                    Get.back();
                    await _pickImage(ImageSource.gallery, authController);
                  },
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildImageOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: ColorPalette.espresso.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, size: 28, color: ColorPalette.espresso),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDark ? Colors.white70 : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(
    ImageSource source,
    AuthController authController,
  ) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        await authController.uploadProfilePicture(imageFile);
      }
    } catch (e) {
      _notif.showError(title: 'Error', message: 'Gagal memilih gambar');
    }
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? ColorPalette.cardBackgroundDark : ColorPalette.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : ColorPalette.shadow,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: ColorPalette.mocha),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: ColorPalette.textLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? ColorPalette.latte : ColorPalette.espresso,
            ),
          ),
        ],
      ),
    );
  }
}
