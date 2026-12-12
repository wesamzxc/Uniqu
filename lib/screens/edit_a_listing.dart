import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'my_listings.dart';
import 'hamburger_menu.dart';

class EditListing extends StatefulWidget {
  const EditListing({super.key});

  @override
  State<EditListing> createState() => _EditListingState();
}

class _EditListingState extends State<EditListing> {
  // Colors from the design
  static const Color _background = Color(0xFFF4F7F0);
  static const Color _primaryGreen = Color(0xFF274833);
  static const Color _mutedGreen = Color(0xFF586656);
  static const Color _divider = Color(0xFFD2DBCD);
  static const Color _iconBox = Color(0xFFE8EDDF);
  static const Color _imageBox = Color(0xFFEBF1E6);
  static const Color _fieldBackground = Color(0xFFFFFDF7);
  static const Color _fieldBorder = Color(0xFF9BAF94);
  static const Color _plusColor = Color(0xFF586E53);
  static const Color _buttonBackground = Color(0xFF384638);
  static const Color _red = Color(0xFFAA3E32);

  // Error messages
  static const String _nameEmptyError = 'يرجى كتابة اسم المنتج';
  static const String _priceEmptyError = 'يرجى تحديد سعر للمنتج';
  static const String _priceInvalidError = 'يجب أن تكون القيمة المدخلة أعلى من 0';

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
    _descriptionController.text =
        'طقم أردوينو مع مجموعة كبيرة من القطع والملحقات، مناسب للمشاريع الإلكترونية والتطبيقات العملية والتجارب التعليمية.';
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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MyListings()),
    );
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

  void _onHamburgerMenuIconButtonPressed() {
    HamburgerMenu.show(context);
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 7),
                child: _buildHeader(),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(height: 1, thickness: 1, color: _divider),
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تعديل الإعلان',
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          color: _primaryGreen,
                          fontSize: 29,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w700,
                          height: 1.40,
                        ),
                      ),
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
                      _buildImageCard(),
                      const SizedBox(height: 23),
                      _buildLabel('اسم المنتج'),
                      const SizedBox(height: 5),
                      _buildTextField(
                        controller: _nameController,
                        hint: 'اسم المنتج',
                        onChanged: (_) => _clearError(),
                      ),
                      const SizedBox(height: 14),
                      _buildLabel('السعر بالريال'),
                      const SizedBox(height: 5),
                      _buildTextField(
                        controller: _priceController,
                        hint: 'السعر بالريال',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9\u0660-\u0669.\u066B\-]'),
                          ),
                        ],
                        onChanged: (_) => _clearError(),
                      ),
                      const SizedBox(height: 14),
                      _buildLabel('وصف المنتج'),
                      const SizedBox(height: 5),
                      _buildTextField(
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
                      _buildSaveButton(),
                      const SizedBox(height: 16),
                      _buildDeleteButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    // In RTL the first child sits on the right; the logo stays on the left.
    return Row(
      children: [
        Material(
          color: _iconBox,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _onHamburgerMenuIconButtonPressed,
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Center(
                // TODO: The Figma icon came through empty. Replace with the icon
                // from your design.
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 24,
                  color: _primaryGreen,
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        const Text(
          'Uniqu',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: _primaryGreen,
            fontSize: 25,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            height: 1.40,
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(11, 10, 11, 11),
      decoration: BoxDecoration(
        color: _fieldBackground,
        borderRadius: BorderRadius.circular(13),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double slotWidth = 70;
          const double slotGap = 8;
          const double textWidth = 110;
          const double sectionGap = 12;

          // While there are no new photos, one slot is shown: the listing's
          // current image (with a remove button), or, once it has been removed,
          // an empty box with a photo icon. Adding a photo hides that slot, and
          // it comes back when every new photo has been removed. Images start on
          // the right in RTL, and the row scrolls sideways if there are many.
          final showGraySlot = _newImages.isEmpty;
          final slotCount = _newImages.length + (showGraySlot ? 1 : 0);
          final neededWidth = slotCount * slotWidth + (slotCount - 1) * slotGap;
          final maxWidth = constraints.maxWidth - textWidth - sectionGap;
          final slotsWidth = neededWidth < maxWidth ? neededWidth : maxWidth;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: slotsWidth,
                height: 68,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: slotCount,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: slotGap),
                  itemBuilder: (context, index) {
                    if (index < _newImages.length) {
                      return _buildPickedImageSlot(index);
                    }
                    return _hasExistingImage
                        ? _buildExistingImageSlot()
                        : _buildPlaceholderSlot();
                  },
                ),
              ),
              const SizedBox(width: sectionGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'يمكنك إضافة أكثر من صورة',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: _mutedGreen,
                        fontSize: 11,
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.w400,
                        height: 1.40,
                      ),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton(
                      onPressed: _onAddImagePressed,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _plusColor,
                        minimumSize: const Size(36, 30),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        side: const BorderSide(width: 1, color: _fieldBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        '+',
                        style: TextStyle(
                          color: _plusColor,
                          fontSize: 27,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildExistingImageSlot() {
    // The listing's current image. It shows a gray box while it loads or if it
    // can't load, and the user can remove it.
    return SizedBox(
      width: 70,
      height: 68,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.network(
                _imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : const ColoredBox(color: _iconBox),
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: _iconBox),
              ),
            ),
          ),
          PositionedDirectional(
            top: 2,
            start: 2,
            child: _buildRemoveButton(_removeExistingImage),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderSlot() {
    // Shown when the listing has no image.
    return Container(
      width: 70,
      height: 68,
      decoration: BoxDecoration(
        color: _imageBox,
        borderRadius: BorderRadius.circular(9),
      ),
      // TODO: The Figma icon came through empty. Replace with the icon
      // from your design.
      child: const Icon(
        Icons.image_outlined,
        size: 26,
        color: _plusColor,
      ),
    );
  }

  Widget _buildRemoveButton(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.close,
          size: 14,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildPickedImageSlot(int index) {
    return SizedBox(
      width: 70,
      height: 68,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.file(
                File(_newImages[index].path),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: _iconBox),
              ),
            ),
          ),
          PositionedDirectional(
            top: 2,
            start: 2,
            child: InkWell(
              onTap: () => _removeNewImage(index),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      textAlign: TextAlign.start,
      style: const TextStyle(
        color: _mutedGreen,
        fontSize: 13,
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w700,
        height: 1.40,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
    int? minLines,
    int? maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      minLines: minLines,
      maxLines: maxLines,
      textAlign: TextAlign.start,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 16,
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w400,
        height: 1.40,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.grey,
          fontSize: 16,
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w400,
          height: 1.40,
        ),
        filled: true,
        fillColor: _fieldBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _fieldBorder, width: 1),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26212B1E),
            blurRadius: 7,
            offset: Offset(0, 3),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSaving ? null : _onSavePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _buttonBackground,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _buttonBackground,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'حفظ التعديلات ✓',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
            height: 1.40,
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return TextButton(
      onPressed: _onDeletePressed,
      style: TextButton.styleFrom(
        foregroundColor: _red,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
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