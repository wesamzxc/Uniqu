import 'product_gallery.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/appearance.dart';

class ListingImagePicker extends StatelessWidget {
  const ListingImagePicker({
    super.key,
    required this.images,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> images;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  static const _slotWidth = 70.0;
  static const _slotHeight = 68.0;
  static const _slotGap = 8.0;
  static const _sectionGap = 12.0;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsetsDirectional.fromSTEB(11, 10, 11, 11),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border.all(color: context.colors.outline),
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
                itemBuilder: (_, index) => _buildSlot(context, index),
              ),
            ),
            const SizedBox(width: _sectionGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'يمكنك إضافة حتى 4 صور',
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 11,
                      fontFamily: 'UniquTajawal',
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: onAdd,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.heading,
                      minimumSize: const Size(36, 30),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      side: BorderSide(color: context.colors.outline),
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

  Widget _buildSlot(BuildContext context, int index) {
    if (images.isNotEmpty) {
      return _thumbnail(
        context,
        productImage(images[index]),
        onRemove: () => onRemove(index),
      );
    }
    return Container(
      width: _slotWidth,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(Icons.image_outlined, size: 26, color: context.heading),
    );
  }

  Widget _thumbnail(
    BuildContext context,
    ImageProvider image, {
    VoidCallback? onRemove,
  }) => SizedBox(
    width: _slotWidth,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: context.colors.surfaceContainerHighest),
          Image(
            image: image,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                ColoredBox(color: context.colors.surfaceContainerHighest),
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
