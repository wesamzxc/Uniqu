import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'listing_field.dart';
import 'listing_image_picker.dart';
import 'listing_page.dart';

/// Common listing inputs. The edit form keeps its more compact description.
class ListingFormFields extends StatelessWidget {
  const ListingFormFields({
    super.key,
    required this.name,
    required this.price,
    required this.description,
    required this.onChanged,
    required this.images,
    required this.onAdd,
    required this.onRemove,
    this.editing = false,
  });

  final TextEditingController name;
  final TextEditingController price;
  final TextEditingController description;
  final ValueChanged<String> onChanged;
  final List<String> images;
  final ValueChanged<List<String>> onAdd;
  final ValueChanged<int> onRemove;
  final bool editing;

  Future<void> _addImages(BuildContext context) async {
    const maxPhotos = 4;
    const limitMessage = 'الحد الأقصى هو 4 صور للإعلان الواحد';
    if (images.length >= maxPhotos) {
      showListingFeedback(context, limitMessage);
      return;
    }
    try {
      final picked = await ImagePicker().pickMultiImage(imageQuality: 85);
      if (!context.mounted || picked.isEmpty) return;
      final remaining = maxPhotos - images.length;
      onAdd([for (final image in picked.take(remaining)) image.path]);
      if (picked.length > remaining) {
        showListingFeedback(
          context,
          editing
              ? limitMessage
              : 'تمت إضافة $remaining صور فقط (الحد الأقصى 4 صور)',
        );
      }
    } catch (_) {
      if (context.mounted) {
        showListingFeedback(context, 'تعذّر فتح معرض الصور، حاول مجددًا');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gap = editing ? 5.0 : 6.0;
    final spacing = SizedBox(height: editing ? 14 : 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListingImagePicker(
          images: images,
          onAdd: () => _addImages(context),
          onRemove: onRemove,
        ),
        SizedBox(height: editing ? 23 : 11),
        ListingField(
          label: 'اسم المنتج',
          labelGap: gap,
          controller: name,
          hint: editing ? 'اسم المنتج' : 'اختر بيانات المنتج',
          onChanged: onChanged,
        ),
        spacing,
        ListingField.price(
          labelGap: gap,
          controller: price,
          hint: editing ? 'السعر بالريال' : 'أضف السعر بالريال',
          onChanged: onChanged,
        ),
        spacing,
        ListingField(
          label: editing ? 'وصف المنتج' : 'الوصف',
          labelGap: gap,
          controller: description,
          hint: editing ? 'وصف المنتج' : 'اكتب وصفًا للمنتج',
          keyboardType: TextInputType.multiline,
          minLines: editing ? 4 : 7,
          maxLines: null,
        ),
      ],
    );
  }
}
