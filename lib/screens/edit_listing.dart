import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../models/demo_accounts.dart';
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

  String? _errorMessage;
  bool _isSaving = false;

  final List<String> _images = [];
  late final MarketListing original;

  @override
  void initState() {
    super.initState();
    original =
        widget.listing ??
        DemoAccounts.current?.listings.firstOrNull ??
        DemoAccounts.sampleListing;
    _nameController.text = original.title;
    _priceController.text = original.price.replaceFirst(' ريال', '');
    _descriptionController.text = original.description;
    _images.addAll(original.imageUrls);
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

    setState(() => _isSaving = true);
    try {
      final saved = await _updateListingInSession(
        name: _nameController.text.trim(),
        price: parseListingPrice(_priceController.text)!,
        description: _descriptionController.text.trim(),
        images: List.of(_images),
      );
      if (!saved) {
        if (mounted) {
          showListingFeedback(context, "تعذّر العثور على الإعلان في إعلاناتك");
        }
        return;
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (!mounted) return;
    showListingFeedback(context, 'تم حفظ تعديلات الإعلان');
    _goToMyListings();
  }

  void _goToMyListings() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(myListingsRoute, (_) => false);
  }

  /// TODO: Connect this to your backend (update the listing).
  Future<bool> _updateListingInSession({
    required String name,
    required double price,
    required String description,
    required List<String> images,
  }) async {
    final listings = DemoAccounts.current?.listings;
    if (listings == null) return false;
    final index = listings.indexOf(original);
    if (index < 0) return false;
    listings[index] = MarketListing(
      name,
      listingPrice(price),
      original.branch,
      original.category,
      original.placeholder,
      description: description,
      pickupLocation: original.pickupLocation,
      sellerName: original.sellerName,
      sellerPhone: original.sellerPhone,
      sellerUniversity: original.sellerUniversity,
      imageUrls: images,
    );
    return true;
  }

  void _onDeletePressed() {
    // TODO: Ask the user to confirm and call your backend to delete the listing
    // before navigating.
    _goToMyListings();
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
          images: _images,
          onAdd: (paths) => setState(() => _images.addAll(paths)),
          onRemove: (index) => setState(() => _images.removeAt(index)),
          name: _nameController,
          price: _priceController,
          description: _descriptionController,
          onChanged: (_) => _clearError(),
          editing: true,
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 20),
          FieldError.listing(_errorMessage!),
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
        foregroundColor: context.colors.error,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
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
