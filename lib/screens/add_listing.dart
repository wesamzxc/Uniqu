import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'my_listings.dart';
import 'hamburger_menu.dart';
import 'select_category.dart';

class AddListing extends StatefulWidget {
  const AddListing({super.key});

  @override
  State<AddListing> createState() => _AddListingState();
}

class _AddListingState extends State<AddListing> {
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
  static const Color _categoryLabel = Color(0xFF244834);
  static const Color _categoryValue = Color(0xFF242C25);
  static const Color _buttonBackground = Color(0xFF384638);
  static const Color _red = Color(0xFFAA3E32);

  // Error messages
  static const String _nameEmptyError = 'يرجى كتابة اسم المنتج';
  static const String _priceEmptyError = 'يرجى تحديد سعر للمنتج';
  static const String _priceInvalidError = 'يجب أن تكون القيمة المدخلة أعلى من 0';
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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MyListings()),
    );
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
                  padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إضافة إعلان',
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          color: _primaryGreen,
                          fontSize: 29,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w700,
                          height: 1.40,
                        ),
                      ),
                      const SizedBox(height: 25),
                      _buildImageCard(),
                      const SizedBox(height: 11),
                      _buildLabel('اسم المنتج'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _nameController,
                        hint: 'اختر بيانات المنتج',
                        onChanged: (_) => _clearError(),
                      ),
                      const SizedBox(height: 12),
                      _buildLabel('السعر بالريال'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _priceController,
                        hint: 'أضف السعر بالريال',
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
                      const SizedBox(height: 12),
                      _buildLabel('الوصف'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _descriptionController,
                        hint: 'اكتب وصفًا للمنتج',
                        keyboardType: TextInputType.multiline,
                        minLines: 7,
                        maxLines: null,
                      ),
                      const SizedBox(height: 12),
                      _buildLabel('رقم التواصل'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _phoneController,
                        hint: 'اضغط لإضافة رقم التواصل',
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9\u0660-\u0669]'),
                          ),
                          LengthLimitingTextInputFormatter(10),
                        ],
                        onChanged: (_) => _clearError(),
                      ),
                      const SizedBox(height: 23),
                      _buildCategorySelector(),
                      const SizedBox(height: 16),
                      _buildPublishButton(),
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

          // The gray box is only shown while there are no picked images. Once
          // the user adds a photo it disappears, and it comes back when every
          // photo has been removed. Images start on the right in RTL, and the
          // row scrolls sideways if there are many.
          final showGraySlot = _images.isEmpty;
          final slotCount = _images.length + (showGraySlot ? 1 : 0);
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
                    if (index < _images.length) {
                      return _buildPickedImageSlot(index);
                    }
                    return _buildGraySlot();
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

  Widget _buildGraySlot() {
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
                File(_images[index].path),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: _imageBox),
              ),
            ),
          ),
          PositionedDirectional(
            top: 2,
            start: 2,
            child: InkWell(
              onTap: () => _removeImage(index),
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

  Widget _buildPublishButton() {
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
        onPressed: _isPublishing ? null : _onPublishPressed,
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
          'نشر الإعلان',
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
}