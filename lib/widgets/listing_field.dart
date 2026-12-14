import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/appearance.dart';
import '../models/listing_input.dart';

class ListingField extends StatelessWidget {
  const ListingField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.labelGap = 6,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.minLines,
    this.maxLines = 1,
  });

  ListingField.price({
    super.key,
    required this.controller,
    required this.hint,
    this.labelGap = 6,
    this.onChanged,
  }) : label = 'السعر بالريال',
       keyboardType = const TextInputType.numberWithOptions(
         decimal: true,
         signed: true,
       ),
       inputFormatters = [
         TextInputFormatter.withFunction(
           (_, value) => value.copyWith(text: toLatinDigits(value.text)),
         ),
         FilteringTextInputFormatter.allow(
           RegExp(r'[0-9\u0660-\u0669.\u066B\-]'),
         ),
       ],
       minLines = null,
       maxLines = 1;

  final String label;
  final TextEditingController controller;
  final String hint;
  final double labelGap;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final int? minLines;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(10);
    final isPhone = keyboardType == TextInputType.phone;
    final textStyle = TextStyle(
      fontFeatures: isPhone || keyboardType?.index == TextInputType.number.index
          ? const [FontFeature.tabularFigures()]
          : null,
      color: context.colors.onSurface,
      fontSize: 16,
      fontFamily: 'UniquTajawal',
      fontWeight: FontWeight.w400,
      height: 1.4,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 13,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
        SizedBox(height: labelGap),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          minLines: minLines,
          maxLines: maxLines,
          textDirection: isPhone ? TextDirection.ltr : null,
          textAlign: isPhone ? TextAlign.right : TextAlign.start,
          style: textStyle,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: textStyle.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            filled: true,
            fillColor: context.colors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: context.colors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: context.colors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: context.colors.outline),
            ),
          ),
        ),
      ],
    );
  }
}
