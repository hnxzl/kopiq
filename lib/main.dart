import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'controllers/auth_controller.dart';
import 'controllers/coffee_controller.dart';
import 'controllers/theme_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/product_controller.dart';
import 'controllers/supabase_cart_controller.dart';
import 'controllers/story_controller.dart';
import 'controllers/order_controller.dart';
import 'controllers/notification_controller.dart';
import 'controllers/review_controller.dart';
import 'controllers/favorite_controller.dart';
import 'services/notification_service.dart';
import 'utils/app_theme.dart';
import 'pages/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  // Initialize Awesome Notifications
  await NotificationService().initialize();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize essential controllers first (non-blocking)
  Get.put(ThemeController());
  Get.put(AuthController());

  // Legacy controllers (untuk kompatibilitas dengan UI yang sudah ada)
  Get.put(CoffeeController());
  Get.put(CartController());

  // Initialize Supabase controllers after AuthController
  Get.put(FavoriteController());
  Get.put(SupabaseCartController());

  // Lazy load other controllers - will be initialized when first accessed
  Get.lazyPut(() => ProductController(), fenix: true);
  Get.lazyPut(() => StoryController(), fenix: true);
  Get.lazyPut(() => OrderController(), fenix: true);
  Get.lazyPut(() => NotificationController(), fenix: true);
  Get.lazyPut(() => ReviewController(), fenix: true);

  runApp(const KopiQApp());
}

class KopiQApp extends StatelessWidget {
  const KopiQApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() {
      return GetMaterialApp(
        title: 'KopiQ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode,
        home: const SplashScreen(),
        defaultTransition: Transition.cupertino,
        transitionDuration: const Duration(milliseconds: 300),
      );
    });
  }
}
