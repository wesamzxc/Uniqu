import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    const textStyle = TextStyle(
      color: Colors.black,
      fontSize: 16,
      fontFamily: 'Tajawal',
      fontWeight: FontWeight.w400,
      height: 1.4,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: TextAlign.start,
          style: const TextStyle(
            color: Color(0xFF586656),
            fontSize: 13,
            fontFamily: 'Tajawal',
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
          textAlign: TextAlign.start,
          style: textStyle,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: textStyle.copyWith(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFFFFFDF7),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: const BorderSide(color: Color(0xFF9BAF94)),
            ),
          ),
        ),
      ],
    );
  }
}
