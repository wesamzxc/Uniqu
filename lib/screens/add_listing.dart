import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../reusable_widgets/listing_field.dart';
import '../reusable_widgets/listing_header.dart';
import '../reusable_widgets/listing_image_picker.dart';
import '../reusable_widgets/listing_page.dart';
import '../reusable_widgets/primary_action_button.dart';
import '../reusable_widgets/select_category.dart';
import 'my_listings.dart';

class AddListing extends StatefulWidget {
  const AddListing({super.key});

  @override
  State<AddListing> createState() => _AddListingState();
}

class _AddListingState extends State<AddListing> {
  // Colors from the design
  static const Color _iconBox = Color(0xFFE8EDDF);
  static const Color _categoryLabel = Color(0xFF244834);
  static const Color _categoryValue = Color(0xFF242C25);
  static const Color _red = Color(0xFFAA3E32);

  // Error messages
  static const String _nameEmptyError = 'يرجى كتابة اسم المنتج';
  static const String _priceEmptyError = 'يرجى تحديد سعر للمنتج';
  static const String _priceInvalidError =
      'يجب أن تكون القيمة المدخلة أعلى من 0';
  static const String _phoneEmptyError = 'يرجى ادخال رقم التواصل';
  static const String _phoneInvalidError = 'يجب ادخال الرقم بصيغة0500000000';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _selectedCategory;
  final GlobalKey _categoryKey = GlobalKey();
  String? _errorMessage;
  bool _isPublishing = false;

  final ImagePicker _imagePicker = ImagePicker();
  final List<XFile> _images = [];

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  /// Converts Arabic-Indic digits (٠١٢...) to Latin digits so they can be parsed.
  String _toLatinDigits(String input) {
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    var result = input.replaceAll('٫', '.').replaceAll('،', '.');
    for (var i = 0; i < arabicDigits.length; i++) {
      result = result.replaceAll(arabicDigits[i], i.toString());
    }
    return result;
  }

  double? _parsePrice() {
    return double.tryParse(_toLatinDigits(_priceController.text.trim()));
  }

  String get _normalizedPhone => _toLatinDigits(_phoneController.text.trim());

  /// Returns an error message, or null when everything is valid.
  String? _validate() {
    if (_nameController.text.trim().isEmpty) {
      return _nameEmptyError;
    }

    if (_priceController.text.trim().isEmpty) {
      return _priceEmptyError;
    }
    final price = _parsePrice();
    if (price == null || price <= 0) {
      return _priceInvalidError;
    }

    if (_phoneController.text.trim().isEmpty) {
      return _phoneEmptyError;
    }
    if (!RegExp(r'^05\d{8}$').hasMatch(_normalizedPhone)) {
      return _phoneInvalidError;
    }

    return null;
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _onPublishPressed() async {
    FocusScope.of(context).unfocus();

    final error = _validate();
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    setState(() => _isPublishing = true);
    try {
      await _publishListingOnBackend(
        name: _nameController.text.trim(),
        price: _parsePrice()!,
        description: _descriptionController.text.trim(),
        phone: _normalizedPhone,
        category: _selectedCategory,
        images: List<XFile>.of(_images),
      );
    } finally {
      if (mounted) {
        setState(() => _isPublishing = false);
      }
    }

    if (!mounted) return;
    _goToMyListings();
  }

  void _goToMyListings() {
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const MyListings()));
  }

  /// TODO: Connect this to your backend (create the listing and upload images).
  Future<void> _publishListingOnBackend({
    required String name,
    required double price,
    required String description,
    required String phone,
    required String? category,
    required List<XFile> images,
  }) async {
    // TODO: Send the new listing to your backend and upload `images`
    // (each XFile has a .path you can read the bytes from).
  }

  Future<void> _onCategoryPressed() async {
    FocusScope.of(context).unfocus();
    if (MediaQuery.of(context).viewInsets.bottom > 0) {
      // Wait for the keyboard to close so the button position is measured
      // correctly.
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
    }

    // Measure where the category button is on the screen.
    Rect? anchor;
    final box = _categoryKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      anchor = box.localToGlobal(Offset.zero) & box.size;
    }

    final category = await SelectCategory.show(context, anchorRect: anchor);
    if (category != null && mounted) {
      setState(() => _selectedCategory = category);
    }
  }

  Future<void> _onAddImagePressed() async {
    try {
      final picked = await _imagePicker.pickMultiImage(imageQuality: 85);
      if (picked.isEmpty || !mounted) return;
      setState(() => _images.addAll(picked));
    } catch (_) {
      // TODO: Show an error message if the gallery can't be opened.
    }
  }

  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ListingPage(
      header: const ListingHeader(menuIcon: Icons.arrow_forward_rounded),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
      title: 'إضافة إعلان',
      children: [
        const SizedBox(height: 25),
        ListingImagePicker(
          images: _images,
          onAdd: _onAddImagePressed,
          onRemove: _removeImage,
        ),
        const SizedBox(height: 11),
        ListingField(
          label: 'اسم المنتج',
          labelGap: 6,
          controller: _nameController,
          hint: 'اختر بيانات المنتج',
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 12),
        ListingField.price(
          labelGap: 6,
          controller: _priceController,
          hint: 'أضف السعر بالريال',
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 12),
        ListingField(
          label: 'الوصف',
          labelGap: 6,
          controller: _descriptionController,
          hint: 'اكتب وصفًا للمنتج',
          keyboardType: TextInputType.multiline,
          minLines: 7,
          maxLines: null,
        ),
        const SizedBox(height: 12),
        ListingField(
          label: 'رقم التواصل',
          labelGap: 6,
          controller: _phoneController,
          hint: 'اضغط لإضافة رقم التواصل',
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9\u0660-\u0669]')),
            LengthLimitingTextInputFormatter(10),
          ],
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 23),
        _buildCategorySelector(),
        const SizedBox(height: 16),
        PrimaryActionButton.listing(
          label: 'نشر الإعلان',
          onPressed: _isPublishing ? null : _onPublishPressed,
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorMessage!,
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: _red,
              fontSize: 13,
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.w400,
              height: 1.40,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Material(
      key: _categoryKey,
      color: _iconBox,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _onCategoryPressed,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
          alignment: Alignment.center,
          child: Row(
            children: [
              const Text(
                'الفئة',
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: _categoryLabel,
                  fontSize: 14,
                  fontFamily: 'Tajawal',
                  fontWeight: FontWeight.w700,
                  height: 1.40,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _selectedCategory ?? 'اختر الفئة',
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    color: _categoryValue,
                    fontSize: 13,
                    fontFamily: 'Tajawal',
                    fontWeight: FontWeight.w400,
                    height: 1.40,
                  ),
                ),
              ),
              const Text(
                '▾',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _categoryLabel,
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  height: 1.40,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
