import 'package:flutter/services.dart';

const campusBranches = {
  'abidiyah': 'العابدية',
  'zahir': 'الزاهر',
  'aziziyah': 'العزيزية',
  'laith': 'الليث',
  'qunfudhah': 'القنفذة',
  'jumum': 'الجموم',
  'adham': 'أضم',
};

String? branchIdForLabel(Object? label) {
  for (final branch in campusBranches.entries) {
    if (branch.value == label) return branch.key;
  }
  return null;
}

const listingCategories = {
  'books': 'الكتب',
  'supplies': 'المستلزمات',
  'devices': 'الأجهزة',
  'housing': 'السكن',
  'personal': 'المقتنيات الشخصية',
  'other': 'أخرى',
};

class ListingInput {
  const ListingInput({
    required this.title,
    required this.priceHalalas,
    required this.description,
    required this.pickupLocation,
    required this.branchId,
  });

  final String title;
  final int priceHalalas;
  final String description;
  final String pickupLocation;
  final String branchId;
}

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

int? parsePriceHalalas(String text) {
  final value = toLatinDigits(text.trim());
  if (!RegExp(r'^(\d{1,8}(\.\d{0,2})?|\.\d{1,2})$').hasMatch(value)) {
    return null;
  }
  final parts = value.split('.');
  final whole = int.tryParse(parts.first) ?? 0;
  final fraction = parts.length == 2
      ? int.parse(parts.last.padRight(2, '0'))
      : 0;
  return whole * 100 + fraction;
}

String? validateListingFields(String name, String priceText) {
  final nameError = validateListingName(name);
  if (nameError != null) return nameError;
  if (name.trim().length > 120) return 'اسم المنتج طويل جدًا';
  if (priceText.trim().isEmpty) return 'يرجى تحديد سعر للمنتج';
  final price = parsePriceHalalas(priceText);
  if (price == null || price <= 0) {
    return 'أدخل سعرًا أعلى من 0 بمنزلتين عشريتين كحد أقصى';
  }
  return null;
}
