import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../controllers/product_controller.dart';
import '../../models/coffee_model.dart';
import '../../services/notification_service.dart';
import '../../utils/color_palette.dart';

final _notifEdit = NotificationService();

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final numericString = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (numericString.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final number = int.parse(numericString);
    final formatter = NumberFormat('#,###', 'id_ID');
    final formatted = formatter.format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class EditProductPage extends StatefulWidget {
  final CoffeeModel product;

  const EditProductPage({super.key, required this.product});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _originController;
  late TextEditingController _flavorController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _stockController;

  late String _selectedAcidity;
  late String _selectedCategory;
  File? _selectedImage;
  final _picker = ImagePicker();

  final acidityOptions = ['Low', 'Medium', 'High'];
  final categoryOptions = ['Arabica', 'Robusta', 'Specialty', 'Blend'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _originController = TextEditingController(text: widget.product.origin);
    _flavorController = TextEditingController(text: widget.product.flavor);
    _descriptionController = TextEditingController(
      text: widget.product.description,
    );
    _stockController = TextEditingController(
      text: widget.product.stock.toString(),
    );

    final formatter = NumberFormat('#,###', 'id_ID');
    _priceController = TextEditingController(
      text: formatter.format(widget.product.price.toInt()),
    );

    _selectedAcidity = widget.product.acidity;
    _selectedCategory = widget.product.category;

    if (!acidityOptions.contains(_selectedAcidity)) {
      _selectedAcidity = 'Medium';
    }
    if (!categoryOptions.contains(_selectedCategory)) {
      _selectedCategory = 'Arabica';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _originController.dispose();
    _flavorController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColorPalette.cardBackgroundDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pilih Gambar',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ColorPalette.cream,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildImageOption(
                      icon: Icons.photo_library,
                      label: 'Galeri',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage();
                      },
                    ),
                    _buildImageOption(
                      icon: Icons.camera_alt,
                      label: 'Kamera',
                      onTap: () {
                        Navigator.pop(context);
                        _takePhoto();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorPalette.mocha.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 32, color: ColorPalette.mocha),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins(color: ColorPalette.cream)),
        ],
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final priceString = _priceController.text.replaceAll('.', '');
    final price = double.tryParse(priceString) ?? 0;

    if (price <= 0) {
      _notifEdit.showError(title: 'Error', message: 'Harga harus lebih dari 0');
      return;
    }

    final productController = Get.find<ProductController>();

    final updatedProduct = widget.product.copyWith(
      name: _nameController.text.trim(),
      origin: _originController.text.trim(),
      flavor: _flavorController.text.trim(),
      acidity: _selectedAcidity,
      price: price,
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      stock: int.tryParse(_stockController.text) ?? 100,
    );

    final success = await productController.updateProduct(
      product: updatedProduct,
      newImageFile: _selectedImage,
    );

    if (success && mounted) {
      Get.back(result: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();

    return Scaffold(
      backgroundColor: ColorPalette.backgroundDark,
      appBar: AppBar(
        backgroundColor: ColorPalette.backgroundDark,
        elevation: 0,
        title: Text(
          'Edit Produk',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: ColorPalette.cream,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: ColorPalette.cream),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _showDeleteConfirmation(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Picker
              Center(
                child: GestureDetector(
                  onTap: _showImageOptions,
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: ColorPalette.cardBackgroundDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ColorPalette.mocha.withOpacity(0.3),
                        width: 2,
                      ),
                      image: _selectedImage != null
                          ? DecorationImage(
                              image: FileImage(_selectedImage!),
                              fit: BoxFit.cover,
                            )
                          : widget.product.imageUrl.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(widget.product.imageUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child:
                        _selectedImage == null &&
                            widget.product.imageUrl.isEmpty
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 48,
                                color: ColorPalette.mocha.withOpacity(0.5),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap untuk pilih gambar',
                                style: GoogleFonts.poppins(
                                  color: ColorPalette.textLight,
                                ),
                              ),
                            ],
                          )
                        : Stack(
                            children: [
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: ColorPalette.backgroundDark
                                        .withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit,
                                        color: ColorPalette.mocha,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Ganti',
                                        style: GoogleFonts.poppins(
                                          color: ColorPalette.cream,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildTextField(
                controller: _nameController,
                label: 'Nama Produk',
                hint: 'Contoh: Arabica Gayo Premium',
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _originController,
                label: 'Asal',
                hint: 'Contoh: Aceh, Indonesia',
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _flavorController,
                label: 'Rasa',
                hint: 'Contoh: Cokelat, Karamel, Fruity',
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      label: 'Kategori',
                      value: _selectedCategory,
                      items: categoryOptions,
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDropdown(
                      label: 'Acidity',
                      value: _selectedAcidity,
                      items: acidityOptions,
                      onChanged: (value) {
                        setState(() {
                          _selectedAcidity = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildTextField(
                      controller: _priceController,
                      label: 'Harga (Rp)',
                      hint: '50.000',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        ThousandsSeparatorInputFormatter(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _stockController,
                      label: 'Stok',
                      hint: '100',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _descriptionController,
                label: 'Deskripsi',
                hint: 'Deskripsikan produk kopi...',
                maxLines: 4,
              ),

              const SizedBox(height: 32),

              Obx(() {
                return SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: productController.isUploading.value
                        ? null
                        : () async {
                            await _saveProduct();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorPalette.mocha,
                      foregroundColor: ColorPalette.espresso,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: productController.isUploading.value
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: ColorPalette.espresso,
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Menyimpan...',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Simpan Perubahan',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                );
              }),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation() {
    Get.dialog(
      AlertDialog(
        backgroundColor: ColorPalette.cardBackgroundDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Produk?',
          style: TextStyle(
            color: ColorPalette.cream,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Produk "${widget.product.name}" akan dihapus. Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(color: ColorPalette.cream.withOpacity(0.8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Batal',
              style: TextStyle(color: ColorPalette.cream.withOpacity(0.6)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              final productController = Get.find<ProductController>();
              final success = await productController.deleteProduct(
                widget.product.id,
              );
              if (success) {
                Get.back(result: true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: ColorPalette.cream,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          inputFormatters: inputFormatters,
          style: const TextStyle(color: ColorPalette.cream),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: ColorPalette.cream.withOpacity(0.4)),
            filled: true,
            fillColor: ColorPalette.cardBackgroundDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: ColorPalette.mocha.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: ColorPalette.mocha, width: 2),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return '$label tidak boleh kosong';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: ColorPalette.cream,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: ColorPalette.cardBackgroundDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ColorPalette.mocha.withOpacity(0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: ColorPalette.cardBackgroundDark,
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: GoogleFonts.poppins(color: ColorPalette.cream),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
