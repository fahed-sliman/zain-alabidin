import 'package:flutter/services.dart';

/// Converts Arabic-Indic (٠-٩) and extended Arabic-Indic (۰-۹) digits to
/// Western digits while leaving every other character untouched.
String toWesternDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + (rune - 0x06F0));
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// Keeps digits only, normalizing Arabic-Indic digits to Western ones.
String normalizeDigitsOnly(String input) {
  return toWesternDigits(input).replaceAll(RegExp(r'\D'), '');
}

/// Text input formatter used by numeric fields such as the OTP boxes.
class DigitsOnlyInputFormatter extends TextInputFormatter {
  const DigitsOnlyInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizeDigitsOnly(newValue.text);
    if (normalized == newValue.text) return newValue;
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }
}
