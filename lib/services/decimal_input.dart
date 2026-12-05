import 'package:flutter/services.dart';

/// Reads a number typed with a decimal point or comma ("62.5", "62,5").
/// Null when empty or not a number.
double? parseDecimal(String text) {
  final t = text.trim().replaceAll(',', '.');
  return t.isEmpty ? null : double.tryParse(t);
}

/// Keyboard for numbers with decimals; on iOS this shows the locale's
/// separator, which [parseDecimal] accepts either way.
const decimalKeyboard = TextInputType.numberWithOptions(decimal: true);
