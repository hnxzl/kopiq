import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/story_controller.dart';
import '../controllers/auth_controller.dart';
import '../services/notification_service.dart';
import '../utils/color_palette.dart';

class AddStoryPage extends StatefulWidget {
  const AddStoryPage({super.key});

  @override
  State<AddStoryPage> createState() => _AddStoryPageState();
}

class _AddStoryPageState extends State<AddStoryPage> {
  final StoryController _storyController = Get.find<StoryController>();
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _captionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final _notif = NotificationService();

  File? _selectedImage;
  bool _isLoading = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      _showError('Gagal memilih gambar');
    }
  }

  void _showImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColorPalette.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Pilih Sumber Foto',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColorPalette.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSourceOption(
                    icon: Icons.camera_alt_rounded,
                    label: 'Kamera',
                    color: ColorPalette.espresso,
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _buildSourceOption(
                    icon: Icons.photo_library_rounded,
                    label: 'Galeri',
                    color: ColorPalette.mocha,
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadStory() async {
    if (_selectedImage == null) {
      _showError('Pilih foto terlebih dahulu');
      return;
    }

    if (!_authController.isLoggedIn.value) {
      _showError('Silakan login terlebih dahulu');
      return;
    }

    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final success = await _storyController.addStory(
        imageFile: _selectedImage!,
        caption: _captionController.text.trim().isNotEmpty
            ? _captionController.text.trim()
            : null,
      );

      if (success && mounted) {
        Get.back();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    _notif.showError(title: 'Error', message: message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.latte,
      appBar: AppBar(
        title: const Text('Buat Story'),
        backgroundColor: ColorPalette.cream,
        foregroundColor: ColorPalette.textPrimary,
        elevation: 0,
        actions: [
          if (_selectedImage != null)
            TextButton(
              onPressed: _isLoading ? null : _uploadStory,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      'Posting',
                      style: TextStyle(
                        color: ColorPalette.espresso,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Image Preview / Picker
            GestureDetector(
              onTap: _showImageSourceBottomSheet,
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.5,
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ColorPalette.cream,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: ColorPalette.mocha.withOpacity(0.3),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(_selectedImage!, fit: BoxFit.cover),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                onPressed: () {
                                  setState(() => _selectedImage = null);
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_rounded,
                            size: 80,
                            color: ColorPalette.mocha.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tap untuk pilih foto',
                            style: TextStyle(
                              fontSize: 16,
                              color: ColorPalette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bagikan momen kopimu! ☕',
                            style: TextStyle(
                              fontSize: 14,
                              color: ColorPalette.textSecondary.withOpacity(
                                0.7,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: ColorPalette.cream,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _captionController,
                  maxLines: 3,
                  maxLength: 200,
                  style: TextStyle(color: ColorPalette.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Tulis caption untuk story-mu...',
                    hintStyle: TextStyle(color: ColorPalette.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: ColorPalette.cream,
                    contentPadding: const EdgeInsets.all(16),
                    counterStyle: TextStyle(color: ColorPalette.textSecondary),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ColorPalette.mocha.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: ColorPalette.mocha),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Story akan tampil selama 24 jam dan bisa dilihat oleh semua pengguna KopiQ',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorPalette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
