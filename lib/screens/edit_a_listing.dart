import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_routes.dart';
import '../reusable_widgets/listing_field.dart';
import '../reusable_widgets/listing_image_picker.dart';
import '../reusable_widgets/listing_page.dart';
import '../reusable_widgets/primary_action_button.dart';

class EditListing extends StatefulWidget {
  const EditListing({super.key});

  @override
  State<EditListing> createState() => _EditListingState();
}

class _EditListingState extends State<EditListing> {
  // Colors from the design
  static const Color _mutedGreen = Color(0xFF586656);
  static const Color _iconBox = Color(0xFFE8EDDF);
  static const Color _red = Color(0xFFAA3E32);

  // Error messages
  static const String _nameEmptyError = 'يرجى كتابة اسم المنتج';
  static const String _priceEmptyError = 'يرجى تحديد سعر للمنتج';
  static const String _priceInvalidError =
      'يجب أن تكون القيمة المدخلة أعلى من 0';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _errorMessage;
  bool _isSaving = false;

  final ImagePicker _imagePicker = ImagePicker();
  final List<XFile> _newImages = [];

  // False once the user removes the listing's current image.
  bool _hasExistingImage = true;

  // TODO: Replace with the real listing image from your backend.
  static const String _imageUrl = 'https://placehold.co/70x68';

  @override
  void initState() {
    super.initState();
    // TODO: Fill these from the listing being edited (loaded from your backend).
    _nameController.text = 'للبيع مجموعة أردوينو Arduino Uno كامل';
    _priceController.text = '150';
    _descriptionController.text = 'طقم أردوينو مع مجموعة كبيرة من القطع والملحقات، مناسب للمشاريع الإلكترونية والتطبيقات العملية والتجارب التعليمية.';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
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

  Future<void> _onSavePressed() async {
    FocusScope.of(context).unfocus();

    final error = _validate();
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _updateListingOnBackend(
        name: _nameController.text.trim(),
        price: _parsePrice()!,
        description: _descriptionController.text.trim(),
        newImages: List<XFile>.of(_newImages),
        removeExistingImage: !_hasExistingImage,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (!mounted) return;
    _goToMyListings();
  }

  void _goToMyListings() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(myListingsRoute, (_) => false);
  }

  /// TODO: Connect this to your backend (update the listing).
  Future<void> _updateListingOnBackend({
    required String name,
    required double price,
    required String description,
    required List<XFile> newImages,
    required bool removeExistingImage,
  }) async {
    // TODO: Send the updated name, price and description to your backend and
    // upload `newImages` (each XFile has a .path you can read the bytes from).
    // If `removeExistingImage` is true, also delete the listing's current image.
  }

  void _onDeletePressed() {
    // TODO: Ask the user to confirm and call your backend to delete the listing
    // before navigating.
    _goToMyListings();
  }

  Future<void> _onAddImagePressed() async {
    try {
      final picked = await _imagePicker.pickMultiImage(imageQuality: 85);
      if (picked.isEmpty || !mounted) return;
      setState(() => _newImages.addAll(picked));
    } catch (_) {
      // TODO: Show an error message if the gallery can't be opened.
    }
  }

  void _removeNewImage(int index) {
    setState(() => _newImages.removeAt(index));
  }

  void _removeExistingImage() {
    setState(() => _hasExistingImage = false);
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ListingPage(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      title: 'تعديل الإعلان',
      children: [
        const SizedBox(height: 8),
        const Text(
          'حدّث معلومات إعلانك ثم احفظ التعديلات.',
          textAlign: TextAlign.start,
          style: TextStyle(
            color: _mutedGreen,
            fontSize: 15,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w400,
            height: 1.40,
          ),
        ),
        const SizedBox(height: 36),
        ListingImagePicker(
          images: _newImages,
          onAdd: _onAddImagePressed,
          onRemove: _removeNewImage,
          existingImageUrl: _hasExistingImage ? _imageUrl : null,
          onRemoveExisting: _removeExistingImage,
          imageErrorColor: _iconBox,
        ),
        const SizedBox(height: 23),
        ListingField(
          label: 'اسم المنتج',
          labelGap: 5,
          controller: _nameController,
          hint: 'اسم المنتج',
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 14),
        ListingField.price(
          labelGap: 5,
          controller: _priceController,
          hint: 'السعر بالريال',
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 14),
        ListingField(
          label: 'وصف المنتج',
          labelGap: 5,
          controller: _descriptionController,
          hint: 'وصف المنتج',
          keyboardType: TextInputType.multiline,
          minLines: 4,
          maxLines: null,
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 20),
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
          const SizedBox(height: 23),
        ] else
          const SizedBox(height: 24),
        PrimaryActionButton.listing(
          label: 'حفظ التعديلات ✓',
          onPressed: _isSaving ? null : _onSavePressed,
        ),
        const SizedBox(height: 16),
        _buildDeleteButton(),
      ],
    );
  }

  Widget _buildDeleteButton() {
    return TextButton(
      onPressed: _onDeletePressed,
      style: TextButton.styleFrom(
        foregroundColor: _red,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: const Text(
        'حذف الإعلان',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: _red,
          fontSize: 16,
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
          decorationColor: _red,
          height: 1.40,
        ),
      ),
    );
  }
}
