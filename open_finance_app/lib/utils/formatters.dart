import 'package:intl/intl.dart';

/// Formats a monetary [amount] with the Canadian dollar style and an explicit
/// currency code suffix, e.g. `$1,234.56 CAD`.
String formatMoney(num amount, [String currency = 'CAD']) {
  final formatter =
      NumberFormat.currency(locale: 'en_CA', symbol: r'$', decimalDigits: 2);
  return '${formatter.format(amount)} $currency';
}

/// Formats a date as e.g. `Jun 2, 2026` in the device's local time zone.
String formatDate(DateTime date) =>
    DateFormat('MMM d, yyyy').format(date.toLocal());

/// Formats a quantity, trimming trailing zeros (e.g. `10`, `12.5`).
String formatQuantity(num quantity) {
  final formatter = NumberFormat('#,##0.####');
  return formatter.format(quantity);
}
