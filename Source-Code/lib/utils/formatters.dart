import 'package:intl/intl.dart';

final NumberFormat _inrFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String inr(num value) => _inrFormat.format(value);

String signedInr(num value) {
  if (value < 0) return '-${inr(value.abs())}';
  return inr(value);
}

String percent(num value, {int decimals = 1}) =>
    '${value.toStringAsFixed(decimals)}%';

String compactInr(num value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 10000000) {
    return '$sign₹${(abs / 10000000).toStringAsFixed(1)}Cr';
  }
  if (abs >= 100000) {
    return '$sign₹${(abs / 100000).toStringAsFixed(1)}L';
  }
  if (abs >= 1000) {
    return '$sign₹${(abs / 1000).toStringAsFixed(1)}K';
  }
  return '$sign₹${abs.toStringAsFixed(0)}';
}

String formatDate(DateTime date) =>
    DateFormat('dd MMM yyyy, hh:mm a', 'en_IN').format(date);

String formatShortDate(DateTime date) =>
    DateFormat('dd MMM yyyy', 'en_IN').format(date);

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return 'C';
  final first = parts.first[0];
  final second = parts.length > 1 ? parts.last[0] : '';
  return (first + second).toUpperCase();
}
