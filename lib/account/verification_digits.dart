import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Normalizes digits from Arabic and English keyboards before splitting a code.
class VerificationDigitsFormatter extends TextInputFormatter {
  const VerificationDigitsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    var input = newValue.text;
    // Replacing one occupied box should keep only the newly inserted digits.
    final selection = oldValue.selection;
    if (oldValue.text.length == 1 &&
        selection.isValid &&
        selection.isCollapsed &&
        input.length > 1 &&
        input.length != 4) {
      if (selection.start == 1 && input.startsWith(oldValue.text)) {
        input = input.substring(1);
      } else if (selection.start == 0 && input.endsWith(oldValue.text)) {
        input = input.substring(0, input.length - 1);
      }
    }
    final digits = StringBuffer();
    for (final c in input.runes) {
      if (c >= 0x30 && c <= 0x39) digits.writeCharCode(c);
      if (c >= 0x660 && c <= 0x669) digits.write(c - 0x660);
      if (c >= 0x6f0 && c <= 0x6f9) digits.write(c - 0x6f0);
    }
    final result = digits.toString();
    if (result.isEmpty || result.length > 4) return oldValue;
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}

void distributeVerificationDigits(
  int index,
  String digits,
  List<TextEditingController> controllers,
  List<FocusNode> focusNodes,
) {
  if (digits.isEmpty) return;
  var position = digits.length == controllers.length ? 0 : index;
  for (final digit in digits.split('')) {
    if (position == controllers.length) break;
    controllers[position++].value = TextEditingValue(
      text: digit,
      selection: const TextSelection.collapsed(offset: 1),
    );
  }
  if (position < controllers.length) {
    focusNodes[position].requestFocus();
  } else {
    focusNodes[index].unfocus();
  }
}
