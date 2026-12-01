import 'package:intl/intl.dart';

const initialWalletPaise = 50000000;
const maxQuantity = 1000000;
const maxQuotePaise = 10000000;
const maxWalletPaise = 1000000000000000;

final _rupeeGroups = NumberFormat.decimalPattern('en_IN');
final _wholeQuantity = RegExp(r'^[0-9]+$');

int? parseQuantity(String input) {
  final text = input.trim();
  if (!_wholeQuantity.hasMatch(text)) return null;
  final value = int.tryParse(text, radix: 10);
  return value != null && value > 0 && value <= maxQuantity ? value : null;
}

/// Rounds to the nearest integer, with halves away from zero.
int roundRatio(int numerator, int denominator) {
  assert(denominator > 0);
  final magnitude = numerator.abs();
  final remainder = magnitude % denominator;
  final rounded =
      magnitude ~/ denominator + (remainder >= (denominator + 1) ~/ 2 ? 1 : 0);
  return numerator.isNegative ? -rounded : rounded;
}

int percentageHundredths(int changePaise, int basePaise) =>
    basePaise == 0 ? 0 : roundRatio(changePaise * 10000, basePaise);

String _sign(int amount, bool signed) =>
    amount < 0 ? '−' : (amount > 0 && signed ? '+' : '');

String formatPaise(int paise, {bool signed = false, bool currency = true}) {
  final magnitude = paise.abs();
  return '${_sign(paise, signed)}${currency ? '₹' : ''}'
      '${_rupeeGroups.format(magnitude ~/ 100)}.'
      '${(magnitude % 100).toString().padLeft(2, '0')}';
}

String formatPercent(int hundredths, {bool signed = false}) {
  final magnitude = hundredths.abs();
  return '${_sign(hundredths, signed)}${magnitude ~/ 100}.'
      '${(magnitude % 100).toString().padLeft(2, '0')}%';
}
