import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../providers/supabase_provider.dart';
import '../services/notification_service.dart';
import '../pages/splash_screen.dart';

class AuthController extends GetxController {
  final SupabaseProvider _provider = SupabaseProvider();
  final _supabase = Supabase.instance.client;
  final _notif = NotificationService();

  static const String adminEmail = 'admin@gmail.com';
  static const String adminPassword = 'admin123';

  var isLoading = false.obs;
  var isLoggedIn = false.obs;
  var isAdmin = false.obs;
  var currentUser = Rxn<UserModel>();
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _checkAuthState();
    _listenToAuthChanges();
  }

  void _checkAuthState() {
    final user = _provider.currentUser;
    if (user != null) {
      isLoggedIn.value = true;
      if (user.email == adminEmail) {
        isAdmin.value = true;
        debugPrint('Admin detected on app start: ${user.email}');
      }
      _loadUserProfile(user.id);
    }
  }

  void _listenToAuthChanges() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      final session = data.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        isLoggedIn.value = true;
        if (session.user.email == adminEmail) {
          isAdmin.value = true;
          debugPrint('Admin logged in: ${session.user.email}');
        }
        _loadUserProfile(session.user.id);
      } else if (event == AuthChangeEvent.signedOut) {
        isLoggedIn.value = false;
        isAdmin.value = false;
        currentUser.value = null;
      }
    });
  }

  Future<void> _loadUserProfile(String userId) async {
    try {
      final profile = await _provider.getUserProfile(userId);
      if (profile != null) {
        currentUser.value = profile;
        isAdmin.value = profile.isAdmin;
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      debugPrint('=== SIGNUP DEBUG ===');
      debugPrint('Email: $email');
      debugPrint('Full Name: $fullName');

      await _provider.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );

      debugPrint('Signup successful, waiting for auth state...');

      await Future.delayed(const Duration(milliseconds: 800));

      _notif.showSuccess(title: 'Berhasil', message: 'Akun berhasil dibuat!');

      return true;
    } on AuthException catch (e) {
      debugPrint('=== SIGNUP AUTH ERROR ===');
      debugPrint('Error code: ${e.statusCode}');
      debugPrint('Error message: ${e.message}');
      errorMessage.value = e.message;
      _showError(_getAuthErrorMessage(e.message));
      return false;
    } on PostgrestException catch (e) {
      debugPrint('=== SIGNUP POSTGREST ERROR ===');
      debugPrint('Error code: ${e.code}');
      debugPrint('Error message: ${e.message}');
      debugPrint('Error details: ${e.details}');
      errorMessage.value = e.message;
      _showError('Gagal menyimpan profil: ${e.message}');
      return false;
    } catch (e, stackTrace) {
      debugPrint('=== SIGNUP UNKNOWN ERROR ===');
      debugPrint('Error type: ${e.runtimeType}');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $stackTrace');
      errorMessage.value = e.toString();
      _showError('Terjadi kesalahan: ${e.toString()}');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      debugPrint('=== SIGNIN DEBUG ===');
      debugPrint('Email: $email');

      await _provider.signIn(email: email, password: password);

      debugPrint('SignIn successful, loading profile...');

      await Future.delayed(const Duration(milliseconds: 800));

      debugPrint('Profile loaded: ${currentUser.value?.fullName}');
      debugPrint('IsLoggedIn: ${isLoggedIn.value}');

      _notif.showSuccess(title: 'Berhasil', message: 'Selamat datang kembali!');

      return true;
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      _showError(_getAuthErrorMessage(e.message));
      return false;
    } catch (e) {
      errorMessage.value = e.toString();
      _showError('Terjadi kesalahan. Coba lagi.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      isLoading.value = true;

      isAdmin.value = false;
      isLoggedIn.value = false;
      currentUser.value = null;

      await _provider.signOut();

      _notif.showInfo(title: 'Berhasil', message: 'Anda telah logout.');

      Get.offAll(() => const SplashScreen());
    } catch (e) {
      _showError('Gagal logout. Coba lagi.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    String? address,
    String? avatarUrl,
  }) async {
    try {
      isLoading.value = true;

      final updated = currentUser.value!.copyWith(
        fullName: fullName,
        phone: phone,
        address: address,
        avatarUrl: avatarUrl,
      );

      await _provider.updateUserProfile(updated);
      currentUser.value = updated;

      _notif.showSuccess(
        title: 'Berhasil',
        message: 'Profil berhasil diperbarui!',
      );

      return true;
    } catch (e) {
      _showError('Gagal memperbarui profil.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> uploadProfilePicture(File imageFile) async {
    final userId = currentUser.value?.id;
    if (userId == null) return null;

    try {
      isLoading.value = true;

      final fileName =
          '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final bytes = await imageFile.readAsBytes();

      await _supabase.storage
          .from('profile-images')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );

      final imageUrl = _supabase.storage
          .from('profile-images')
          .getPublicUrl(fileName);

      await updateProfile(avatarUrl: imageUrl);

      return imageUrl;
    } catch (e) {
      debugPrint('Error uploading profile picture: $e');
      _showError('Gagal mengupload foto profil.');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  String _getAuthErrorMessage(String message) {
    if (message.contains('Invalid login credentials')) {
      return 'Email atau password salah.';
    } else if (message.contains('Email not confirmed')) {
      return 'Email belum dikonfirmasi.';
    } else if (message.contains('User already registered')) {
      return 'Email sudah terdaftar.';
    }
    return message;
  }

  void _showError(String message) {
    _notif.showError(title: 'Error', message: message);
  }
}
