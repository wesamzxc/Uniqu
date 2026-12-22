import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../models/listing_input.dart';
import '../models/market_listing.dart';
import '../widgets/field_error.dart';
import '../widgets/listing_form_fields.dart';
import '../widgets/listing_page.dart';
import '../widgets/primary_action_button.dart';

class EditListing extends StatefulWidget {
  const EditListing({super.key, this.listing});
  final MarketListing? listing;

  @override
  State<EditListing> createState() => _EditListingState();
}

class _EditListingState extends State<EditListing> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  String? _branchId;

  String? _errorMessage;
  bool _isSaving = false;

  final _existingPhotos = <String, String>{};
  final _newPhotos = <XFile>[];

  @override
  void initState() {
    super.initState();
    final original = widget.listing;
    if (original == null) return;
    _nameController.text = original.title;
    _priceController.text = original.price.replaceFirst(' ريال', '');
    _descriptionController.text = original.description;
    _locationController.text = original.pickupLocation;
    _branchId = branchIdForLabel(original.branch);
    for (var i = 0; i < original.imagePaths.length; i++) {
      _existingPhotos[original.imagePaths[i]] = original.imageUrls[i];
    }
  }

  void _removePhoto(int index) {
    setState(() {
      final retained = _existingPhotos.length;
      if (index < retained) {
        _existingPhotos.remove(_existingPhotos.keys.elementAt(index));
      } else {
        _newPhotos.removeAt(index - retained);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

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

    final error = validateListingFields(
      _nameController.text,
      _priceController.text,
    );
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    if (_branchId == null) {
      setState(() => _errorMessage = 'يرجى اختيار الفرع');
      return;
    }

    await _saveChanges(
      (backend, listing) => backend.updateListing(
        listing,
        ListingInput(
          title: _nameController.text.trim(),
          priceHalalas: parsePriceHalalas(_priceController.text)!,
          description: _descriptionController.text.trim(),
          pickupLocation: _locationController.text.trim(),
          branchId: _branchId!,
        ),
        _existingPhotos.keys.toList(),
        List.of(_newPhotos),
      ),
      'تم حفظ تعديلات الإعلان',
    );
  }

  Future<void> _saveChanges(
    Future<void> Function(MarketplaceBackend, MarketListing) action,
    String success,
  ) async {
    final listing = widget.listing;
    if (_isSaving || listing == null) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await action(BackendScope.of(context), listing);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        myListingsRoute,
        (_) => false,
        arguments: success,
      );
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _errorMessage = switch (error) {
          MarketplaceFailure(code: 'listing-changed') =>
            'تغيّر الإعلان. افتحه مرة أخرى قبل الحفظ.',
          MarketplaceFailure(code: 'invalid-photo') =>
            'استخدم صورة مدعومة بحجم 8 ميغابايت أو أقل.',
          MarketplaceFailure(code: 'photo-upload') =>
            'تعذّر رفع الصور. حاول مجددًا أو أزل الصور الجديدة.',
          _ => 'تعذّر تحديث الإعلان. حاول مجددًا.',
        },
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _onDeletePressed() async {
    if (_isSaving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف الإعلان؟'),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.pop(dialog, false),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('إلغاء'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialog, true),
              icon: const Icon(Icons.delete_forever_rounded, size: 21),
              label: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
    if (mounted && confirmed == true) {
      await _saveChanges(
        (backend, listing) => backend.deleteListing(listing),
        'تم حذف الإعلان',
      );
    }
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
      children: widget.listing == null
          ? const [Text('اختر إعلانًا من إعلاناتي لتعديله.')]
          : [
              const SizedBox(height: 8),
              Text(
                'حدّث معلومات إعلانك ثم احفظ التعديلات.',
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 15,
                  fontFamily: 'UniquTajawal',
                  fontWeight: FontWeight.w400,
                  height: 1.40,
                ),
              ),
              const SizedBox(height: 36),
              ListingFormFields(
                images: [
                  ..._existingPhotos.values,
                  for (final photo in _newPhotos) photo.path,
                ],
                onAdd: (photos) => setState(() => _newPhotos.addAll(photos)),
                onRemove: _removePhoto,
                name: _nameController,
                price: _priceController,
                description: _descriptionController,
                onChanged: (_) => _clearError(),
                editing: true,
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
              if (_errorMessage != null) ...[
                const SizedBox(height: 20),
                FieldError.listing(_errorMessage!),
                const SizedBox(height: 23),
              ] else
                const SizedBox(height: 24),
              PrimaryActionButton.listing(
                icon: Icons.check_rounded,
                flat: true,
                label: 'حفظ التعديلات',
                onPressed: _isSaving ? null : _onSavePressed,
              ),
              const SizedBox(height: 16),
              _buildDeleteButton(),
            ],
    );
  }

  Widget _buildDeleteButton() {
    return TextButton.icon(
      onPressed: _isSaving ? null : _onDeletePressed,
      style: TextButton.styleFrom(
        foregroundColor: context.colors.error,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.delete_forever_rounded, size: 21),
      label: Text(
        'حذف الإعلان',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: context.colors.error,
          fontSize: 16,
          fontFamily: 'UniquTajawal',
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
          decorationColor: context.colors.error,
          height: 1.40,
        ),
      ),
    );
  }
}
