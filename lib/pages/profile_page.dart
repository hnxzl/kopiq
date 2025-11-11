import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controllers/theme_controller.dart';
import '../utils/color_palette.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Profile Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark
                      ? ColorPalette.cardBackgroundDark
                      : ColorPalette.white,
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
                    // Avatar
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
                        boxShadow: [
                          BoxShadow(
                            color: ColorPalette.mocha.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        FontAwesomeIcons.user,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Name
                    Text(
                      'Rachel Simanjuntak',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? ColorPalette.latte
                            : ColorPalette.espresso,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: ColorPalette.mocha.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Universitas Teknologi Bandung',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: ColorPalette.mocha,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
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
                            'UTS Pemrograman Mobile 2 (3 SKS)',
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
              
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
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
        color: isDark
            ? ColorPalette.cardBackgroundDark
            : ColorPalette.white,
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
          Icon(
            icon,
            size: 28,
            color: ColorPalette.mocha,
          ),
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
