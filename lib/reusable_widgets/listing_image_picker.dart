import 'dart:io';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ListingImagePicker extends StatelessWidget {
  const ListingImagePicker({
    super.key,
    required this.images,
    required this.onAdd,
    required this.onRemove,
    this.existingImageUrl,
    this.onRemoveExisting,
    this.imageErrorColor = const Color(0xFFEBF1E6),
  });

  final List<XFile> images;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final String? existingImageUrl;
  final VoidCallback? onRemoveExisting;
  final Color imageErrorColor;

  static const _slotWidth = 70.0;
  static const _slotHeight = 68.0;
  static const _slotGap = 8.0;
  static const _sectionGap = 12.0;
  static const _iconColor = Color(0xFF586E53);

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsetsDirectional.fromSTEB(11, 10, 11, 11),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFDF7),
      borderRadius: BorderRadius.circular(13),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final count = images.isEmpty ? 1 : images.length;
        final totalWidth = count * _slotWidth + (count - 1) * _slotGap;
        final availableWidth = constraints.maxWidth - 110 - _sectionGap;
        final width = math.min(totalWidth, math.max(0.0, availableWidth));
        return Row(
          children: [
            SizedBox(
              width: width,
              height: _slotHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: count,
                separatorBuilder: (_, _) => const SizedBox(width: _slotGap),
                itemBuilder: (_, index) => _buildSlot(index),
              ),
            ),
            const SizedBox(width: _sectionGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'يمكنك إضافة أكثر من صورة',
                    style: TextStyle(
                      color: Color(0xFF586656),
                      fontSize: 11,
                      fontFamily: 'Tajawal',
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: onAdd,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _iconColor,
                      minimumSize: const Size(36, 30),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      side: const BorderSide(color: Color(0xFF9BAF94)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      '+',
                      style: TextStyle(
                        fontSize: 27,
                        fontFamily: 'Inter',
                        height: 1,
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

  Widget _buildSlot(int index) {
    if (images.isNotEmpty) {
      final file = images[index];
      return _thumbnail(
        kIsWeb ? NetworkImage(file.path) : FileImage(File(file.path)),
        onRemove: () => onRemove(index),
      );
    }
    if (existingImageUrl case final url?) {
      return _thumbnail(NetworkImage(url), onRemove: onRemoveExisting);
    }
    return Container(
      width: _slotWidth,
      decoration: BoxDecoration(
        color: const Color(0xFFEBF1E6),
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Icon(Icons.image_outlined, size: 26, color: _iconColor),
    );
  }

  Widget _thumbnail(ImageProvider image, {VoidCallback? onRemove}) => SizedBox(
    width: _slotWidth,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: imageErrorColor),
          Image(
            image: image,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => ColoredBox(color: imageErrorColor),
          ),
          if (onRemove != null)
            PositionedDirectional(
              top: 2,
              start: 2,
              child: InkWell(
                onTap: onRemove,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
