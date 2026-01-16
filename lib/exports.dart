// Models
export 'models/coffee_model.dart';
export 'models/user_model.dart';
export 'models/cart_model.dart';
export 'models/order_model.dart';
export 'models/story_model.dart';
export 'models/coffee.dart';
export 'models/notification_model.dart';
export 'models/story_comment_model.dart';
export 'models/review_model.dart';

// Controllers
export 'controllers/auth_controller.dart';
export 'controllers/product_controller.dart';
export 'controllers/supabase_cart_controller.dart';
export 'controllers/story_controller.dart';
export 'controllers/order_controller.dart';
export 'controllers/coffee_controller.dart';
export 'controllers/cart_controller.dart';
export 'controllers/theme_controller.dart';
export 'controllers/notification_controller.dart';
export 'controllers/review_controller.dart';
export 'controllers/favorite_controller.dart';

// Providers
export 'providers/supabase_provider.dart';

// Config
export 'config/supabase_config.dart';

// Utils
export 'utils/app_theme.dart';
export 'utils/color_palette.dart';
export 'utils/skeleton_loading.dart';
export 'utils/model_adapters.dart';
// dummy_data.dart - hanya untuk carousel banners dan categories

// Services
export 'services/notification_service.dart';

// Widgets
export 'widgets/skeleton_loader.dart';
export 'widgets/coffee_card.dart';
export 'widgets/bottom_navbar.dart';
export 'widgets/review_widgets.dart';

// Pages - Auth
export 'pages/auth/login_page.dart';
export 'pages/auth/register_page.dart';

// Pages - Main
export 'pages/home_page.dart';
export 'pages/cart_page.dart';
export 'pages/profile_page.dart';
export 'pages/detail_page.dart';
export 'pages/product_detail_page.dart';
export 'pages/add_story_page.dart';
export 'pages/story_viewer_page.dart';
export 'pages/order_history_page.dart';
export 'pages/supabase_cart_page.dart';
export 'pages/notifications_page.dart';
export 'pages/comments_bottom_sheet.dart';

// Pages - Admin
export 'pages/admin/admin_dashboard_page.dart';
export 'pages/admin/add_product_page.dart';
export 'pages/admin/edit_product_page.dart'
    hide ThousandsSeparatorInputFormatter;
export 'pages/admin/manage_orders_page.dart';
export 'pages/admin/manage_products_page.dart';

// Note: add_story_page moved to pages/ (user feature, not admin-only)
