import 'package:intl/intl.dart';

/// PKR money formatting. The design system renders the `Rs` prefix smaller and
/// dimmed — that styling lives in the AmountText widget; here we just produce
/// the grouped number string ("48,200" or "1,250.50").
class Money {
  Money._();

  static final NumberFormat _whole = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _withDecimals = NumberFormat('#,##0.00', 'en_US');

  /// Parse the API's string amounts ("1250.00") into a double.
  static double parse(Object? value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  /// Grouped number only (no prefix). Drops `.00` for whole amounts.
  static String number(num value) {
    final v = value.abs();
    return v % 1 == 0 ? _whole.format(v) : _withDecimals.format(v);
  }

  /// Full label including the prefix, e.g. "Rs 48,200".
  static String label(num value, {String currency = 'Rs'}) =>
      '$currency ${number(value)}';

  /// Serialize an amount for sending to the API (2dp string avoids float drift).
  static String toApi(num value) => value.toStringAsFixed(2);
}
