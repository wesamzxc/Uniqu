import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../models/demo_accounts.dart';
import '../models/listing_input.dart';
import '../models/market_listing.dart';
import '../widgets/field_error.dart';
import '../widgets/listing_field.dart';
import '../widgets/listing_form_fields.dart';
import '../widgets/listing_page.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/select_category.dart';

class AddListing extends StatefulWidget {
  const AddListing({super.key});

  @override
  State<AddListing> createState() => _AddListingState();
}

class _AddListingState extends State<AddListing> {
  static const String _phoneEmptyError = 'يرجى ادخال رقم التواصل';
  static const String _phoneInvalidError =
      'يجب ادخال صيغة الرقم \u206605X XXX XXXX\u2069';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _selectedCategory;
  final GlobalKey _categoryKey = GlobalKey();
  String? _errorMessage;
  bool _isPublishing = false;

  final List<String> _images = [];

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

  String get _normalizedPhone =>
      toLatinDigits(_phoneController.text.replaceAll(RegExp(r'\s'), ''));

  /// Returns an error message, or null when everything is valid.
  String? _validate() {
    final error = validateListingFields(
      _nameController.text,
      _priceController.text,
    );
    if (error != null) return error;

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
      final user = DemoAccounts.current;
      if (user == null) {
        showListingFeedback(context, "سجّل الدخول لنشر الإعلان");
        return;
      }
      await _publishListingInSession(
        user: user,
        name: _nameController.text.trim(),
        price: parseListingPrice(_priceController.text)!,
        description: _descriptionController.text.trim(),
        phone: _normalizedPhone,
        category: _selectedCategory,
        images: List<String>.of(_images),
      );
    } finally {
      if (mounted) {
        setState(() => _isPublishing = false);
      }
    }

    if (!mounted) return;
    showListingFeedback(context, 'تم نشر الإعلان');
    Navigator.of(context)
        .pushNamedAndRemoveUntil(myListingsRoute, (_) => false);
  }

  /// TODO: Connect this to your backend (create the listing and upload images).
  Future<void> _publishListingInSession({
    required DemoStudent user,
    required String name,
    required double price,
    required String description,
    required String phone,
    required String? category,
    required List<String> images,
  }) async {
    final branch = ModalRoute.of(context)?.settings.arguments as String?;
    user.listings.insert(
      0,
      MarketListing(
        name,
        listingPrice(price),
        branch ?? 'غير محدد',
        category ?? 'أخرى',
        Icons.image_outlined,
        description: description,
        sellerName: user.name,
        sellerPhone: phone,
        sellerUniversity: 'جامعة أم القرى',
        imageUrls: images,
      ),
    );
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

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ListingPage(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
      title: 'إضافة إعلان',
      children: [
        const SizedBox(height: 25),
        ListingFormFields(
          images: _images,
          onAdd: (paths) => setState(() => _images.addAll(paths)),
          onRemove: (index) => setState(() => _images.removeAt(index)),
          name: _nameController,
          price: _priceController,
          description: _descriptionController,
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 12),
        ListingField(
          label: 'رقم التواصل',
          labelGap: 6,
          controller: _phoneController,
          hint: '05X XXX XXXX',
          keyboardType: TextInputType.phone,
          inputFormatters: phoneInputFormatters,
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
          FieldError.listing(_errorMessage!),
        ],
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Material(
      key: _categoryKey,
      color: context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.colors.outline),
      ),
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
              Text(
                'الفئة',
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: context.heading,
                  fontSize: 14,
                  fontFamily: 'UniquTajawal',
                  fontWeight: FontWeight.w700,
                  height: 1.40,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _selectedCategory ?? 'اختر الفئة',
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 13,
                    fontFamily: 'UniquTajawal',
                    fontWeight: FontWeight.w400,
                    height: 1.40,
                  ),
                ),
              ),
              Text(
                '▾',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.heading,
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
