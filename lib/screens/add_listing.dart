import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_routes.dart';
import '../data/marketplace_backend.dart';
import '../models/listing_input.dart';
import '../widgets/field_error.dart';
import '../widgets/listing_field.dart';
import '../widgets/listing_form_fields.dart';
import '../widgets/listing_page.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/select_category.dart';
import 'loading_screen.dart';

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

  final _locationController = TextEditingController();
  late String? _branchId = branchIdForLabel(
    ModalRoute.of(context)?.settings.arguments,
  );
  String? _selectedCategory;
  String? _errorMessage;
  bool _isPublishing = false;
  bool _showErrors = false;
  final _firstError = GlobalKey();

  String? get _titleError {
    final title = _nameController.text.trim();
    final length = title.characters.length;
    if (length == 0) return 'الرجاء كتابة عنوان للإعلان';
    if (length < 3) return 'العنوان قصير جداً، اكتب 3 أحرف على الأقل';
    if (length > 45) return 'العنوان طويل، الحد الأقصى 45 حرف';
    return validateListingName(title);
  }

  String? get _descriptionError {
    final length = _descriptionController.text.trim().characters.length;
    if (length == 0) return 'الرجاء كتابة وصف للمنتج';
    if (length < 10) {
      return 'الوصف قصير جداً، اذكر تفاصيل أكثر مثل حالة المنتج أو سبب البيع';
    }
    if (length > 500) return 'تجاوزت الحد المسموح للوصف (500 حرف كحد أقصى)';
    return null;
  }

  final List<XFile> _images = [];

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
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

    if (_branchId == null) return 'يرجى اختيار الفرع';
    return null;
  }

  void _clearError() {
    if (_showErrors || _errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _onPublishPressed() async {
    if (_isPublishing) return;
    FocusScope.of(context).unfocus();

    if (_titleError != null || _descriptionError != null) {
      setState(() {
        _showErrors = true;
        _errorMessage = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _firstError.currentContext;
        if (target != null) Scrollable.ensureVisible(target, alignment: 0.6);
      });
      return;
    }
    final error = _validate();
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    setState(() {
      _isPublishing = true;
      _errorMessage = null;
    });
    try {
      // Paint the loading overlay before preparing the upload.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await BackendScope.of(context).createListing(
        ListingInput(
          title: _nameController.text.trim(),
          priceHalalas: parsePriceHalalas(_priceController.text)!,
          description: _descriptionController.text.trim(),
          pickupLocation: _locationController.text.trim(),
          branchId: _branchId!,
        ),
        listingCategories.entries
            .firstWhere(
              (category) => category.value == (_selectedCategory ?? 'أخرى'),
            )
            .key,
        _normalizedPhone,
        List.of(_images),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        myListingsRoute,
        (_) => false,
        arguments: 'تم نشر الإعلان',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isPublishing = false;
        _errorMessage = switch (error) {
          MarketplaceFailure(code: 'invalid-photo') =>
            'استخدم صورة مدعومة بحجم 8 ميغابايت أو أقل.',
          MarketplaceFailure(code: 'photo-upload') =>
            'تعذّر رفع الصور. يمكنك المحاولة مجددًا أو النشر بدون صور.',
          _ => 'تعذّر نشر الإعلان. حاول مجددًا.',
        };
      });
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final titleError = _showErrors ? _titleError : null;
    final descriptionError = _showErrors ? _descriptionError : null;
    return LoadingOverlay(
      isLoading: _isPublishing,
      message: 'جارٍ نشر إعلانك…',
      blockBack: true,
      child: ListingPage(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
        title: 'إضافة إعلان',
        children: [
          const SizedBox(height: 25),
          ListingFormFields(
            titleError: titleError == null
                ? null
                : FieldError.listing(titleError, key: _firstError),
            descriptionError: descriptionError == null
                ? null
                : FieldError.listing(
                    descriptionError,
                    key: titleError == null ? _firstError : null,
                  ),
            images: [for (final image in _images) image.path],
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
          ListingSelector(
            value: _selectedCategory,
            onSelected: (category) =>
                setState(() => _selectedCategory = category),
          ),
          const SizedBox(height: 12),
          ListingLocationFields(
            location: _locationController,
            branchId: _branchId,
            onSelectBranch: (id) => setState(() {
              _branchId = id;
              _errorMessage = null;
            }),
          ),
          const SizedBox(height: 16),
          PrimaryActionButton.listing(
            icon: Icons.publish_rounded,
            flat: true,
            label: 'نشر الإعلان',
            onPressed: _isPublishing ? null : _onPublishPressed,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            FieldError.listing(_errorMessage!),
          ],
        ],
      ),
    );
  }
}
