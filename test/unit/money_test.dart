import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/money/money.dart';

void main() {
  test('formats exact paise with Indian digit grouping', () {
    expect(formatPaise(10 * 3), '₹0.30');
    expect(formatPaise(initialWalletPaise), '₹5,00,000.00');
    expect(
      formatPaise(maxQuotePaise * maxQuantity * 10),
      '₹10,00,00,00,00,000.00',
    );
    expect(formatPaise(-20, signed: true), '−₹0.20');
    expect(formatPaise(201, signed: true), '+₹2.01');
  });

  test('percent rounding is symmetric and zero base is defined', () {
    expect(roundRatio(5, 2), 3);
    expect(roundRatio(-5, 2), -3);
    expect(roundRatio(7, 3), 2);
    expect(percentageHundredths(4, 0), 0);
    expect(formatPercent(percentageHundredths(-1, 32), signed: true), '−3.13%');
  });

  test('accepts bounded positive integers only', () {
    for (final invalid in [
      '',
      '0',
      '-1',
      '+1',
      '1.5',
      '1e1',
      '1 0',
      '1000001',
      '9999999999999999999999999999',
    ]) {
      expect(parseQuantity(invalid), isNull, reason: invalid);
    }
    expect(parseQuantity(' 005 '), 5);
    expect(parseQuantity('$maxQuantity'), maxQuantity);
  });
}
