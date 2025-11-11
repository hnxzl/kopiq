import 'package:get/get.dart';
import 'package:flutter/material.dart';

class ThemeController extends GetxController {
  var isDarkMode = false.obs;
  var _isToggling = false;

  void toggleTheme() {
    // Prevent spam clicking
    if (_isToggling) return;
    
    _isToggling = true;
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    
    // Reset flag after animation completes
    Future.delayed(const Duration(milliseconds: 300), () {
      _isToggling = false;
    });
  }

  ThemeMode get themeMode => isDarkMode.value ? ThemeMode.dark : ThemeMode.light;
}
