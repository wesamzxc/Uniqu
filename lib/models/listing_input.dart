import 'package:flutter/services.dart';

String? validateListingName(String value) {
  if (value.trim().isEmpty) return 'يرجى كتابة اسم المنتج';
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(value)) {
    return 'يجب أن يحتوي اسم المنتج على حرف واحد على الأقل';
  }
  return null;
}

String formatPhone(String digits) {
  if (digits.length <= 3) return digits;
  final prefix = digits.substring(0, 3);
  if (digits.length <= 6) return '$prefix ${digits.substring(3)}';
  return '$prefix ${digits.substring(3, 6)} ${digits.substring(6)}';
}

// Normalize Arabic digits before Flutter's ASCII-only filter.
final phoneInputFormatters = <TextInputFormatter>[
  TextInputFormatter.withFunction(
    (_, value) => value.copyWith(text: toLatinDigits(value.text)),
  ),
  FilteringTextInputFormatter.digitsOnly,
  TextInputFormatter.withFunction((_, value) {
    final local = localPhone(value.text);
    if (local == value.text) return value;
    return TextEditingValue(
      text: local,
      selection: TextSelection.collapsed(offset: local.length),
    );
  }),
  LengthLimitingTextInputFormatter(10),
  phoneSpacingFormatter,
];

String localPhone(String number) => RegExp(r'^9665[0-9]{8}$').hasMatch(number)
    ? '0${number.substring(3)}'
    : number;

// Runs after the digit filter, so selection offsets count only digits.
final phoneSpacingFormatter = TextInputFormatter.withFunction((
  oldValue,
  value,
) {
  final text = value.text;
  int offset(int position) {
    if (position < 0) return position;
    return position + (position > 3 ? 1 : 0) + (position > 6 ? 1 : 0);
  }

  return TextEditingValue(
    text: formatPhone(text),
    selection: TextSelection(
      baseOffset: offset(value.selection.baseOffset),
      extentOffset: offset(value.selection.extentOffset),
    ),
  );
});

/// Converts Arabic-Indic digits (٠١٢...) to Latin digits so they can be parsed.
String toLatinDigits(String input) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  var result = input.replaceAll('٫', '.').replaceAll('،', '.');
  for (var i = 0; i < arabicDigits.length; i++) {
    result = result.replaceAll(arabicDigits[i], i.toString());
  }
  return result;
}

double? parseListingPrice(String value) =>
    double.tryParse(toLatinDigits(value.trim()));

String? validateListingFields(String name, String priceText) {
  final nameError = validateListingName(name);
  if (nameError != null) return nameError;
  if (priceText.trim().isEmpty) return 'يرجى تحديد سعر للمنتج';
  final price = parseListingPrice(priceText);
  if (price == null || price <= 0) {
    return 'يجب أن تكون القيمة المدخلة أعلى من 0';
  }
  return null;
}
