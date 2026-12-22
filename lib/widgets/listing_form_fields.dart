import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/listing_input.dart';
import 'listing_field.dart';
import 'listing_image_picker.dart';
import 'app_notice.dart';
import 'select_category.dart';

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
    this.titleError,
    this.descriptionError,
  });

  final Widget? titleError;
  final Widget? descriptionError;
  final TextEditingController name;
  final TextEditingController price;
  final TextEditingController description;
  final ValueChanged<String> onChanged;
  final List<String> images;
  final ValueChanged<List<XFile>> onAdd;
  final ValueChanged<int> onRemove;
  final bool editing;

  Future<void> _addImages(BuildContext context) async {
    const maxPhotos = 4;
    const limitMessage = 'الحد الأقصى هو 4 صور للإعلان الواحد';
    if (images.length >= maxPhotos) {
      showNotice(context, limitMessage, kind: NoticeKind.info);
      return;
    }
    try {
      final picked = await ImagePicker().pickMultiImage(
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (!context.mounted || picked.isEmpty) return;
      final remaining = maxPhotos - images.length;
      onAdd(picked.take(remaining).toList());
      if (picked.length > remaining) {
        showNotice(
          context,
          editing
              ? limitMessage
              : 'تمت إضافة $remaining صور فقط (الحد الأقصى 4 صور)',
          kind: NoticeKind.info,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showNotice(
          context,
          'تعذّر فتح معرض الصور، حاول مجددًا',
          kind: NoticeKind.error,
        );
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
        titleError ?? const SizedBox.shrink(),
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
          inputFormatters: [LengthLimitingTextInputFormatter(3000)],
          keyboardType: TextInputType.multiline,
          minLines: editing ? 4 : 7,
          maxLines: null,
          onChanged: editing ? null : onChanged,
        ),
        descriptionError ?? const SizedBox.shrink(),
      ],
    );
  }
}

class ListingLocationFields extends StatelessWidget {
  const ListingLocationFields({
    super.key,
    required this.location,
    required this.branchId,
    required this.onSelectBranch,
  });

  final TextEditingController location;
  final String? branchId;
  final ValueChanged<String?> onSelectBranch;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ListingSelector(
        branch: true,
        compactMenu: true,
        value: campusBranches[branchId],
        onSelected: (label) => onSelectBranch(branchIdForLabel(label)),
      ),
      const SizedBox(height: 12),
      ListingField(
        label: 'موقع الاستلام',
        controller: location,
        hint: 'اكتب موقع الاستلام (اختياري)',
        inputFormatters: [LengthLimitingTextInputFormatter(160)],
      ),
    ],
  );
}
