import 'package:flutter_ewallet_demo/core/utils/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats positive THB amounts with commas and 2 decimals', () {
      expect(CurrencyFormatter.formatThb(12450), '฿12,450.00');
      expect(CurrencyFormatter.formatThb(165.5), '฿165.50');
      expect(CurrencyFormatter.formatThb(0), '฿0.00');
    });

    test('formats signed amounts for credits and debits', () {
      expect(CurrencyFormatter.formatThb(5000, showSign: true), '+฿5,000.00');
      expect(CurrencyFormatter.formatThb(-350.25, showSign: true), '-฿350.25');
    });

    test('generates structured PayFlow reference IDs', () {
      final ref = CurrencyFormatter.generateReferenceId(
        now: DateTime(2026, 12, 13, 15, 30, 0),
      );
      expect(ref, startsWith('PF261213-'));
      expect(ref.length, 15);
    });
  });
}
