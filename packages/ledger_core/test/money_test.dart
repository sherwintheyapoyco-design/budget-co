import 'package:ledger_core/ledger_core.dart';
import 'package:test/test.dart';

void main() {
  group('Money keeps centavos exact', () {
    test('₱1,250.50 is 125050 centavos', () {
      expect(Money.pesos(1250, 50).centavos, 125050);
      expect(Money(125050).format(), '₱1,250.50');
    });

    test('0.10 + 0.20 is exactly 0.30 (no floating-point drift)', () {
      expect(Money(10) + Money(20), Money(30));
      expect(Money.sum(List.filled(1000, Money(10))), Money.pesos(100));
    });

    test('negative amounts', () {
      expect(Money.pesos(-300).format(), '−₱300.00');
      expect(Money.pesos(-1, 5).centavos, -105);
      expect((-Money(500)).isNegative, isTrue);
    });

    test('formatting groups thousands', () {
      expect(Money.zero.format(), '₱0.00');
      expect(Money(5).format(), '₱0.05');
      expect(Money(99999).format(), '₱999.99');
      expect(Money(100000).format(), '₱1,000.00');
      expect(Money(123456789012).format(), '₱1,234,567,890.12');
      expect(Money(125050).format(symbol: false), '1,250.50');
      expect(Money(125050).format(plus: true), '+₱1,250.50');
    });

    test('the largest amount is exact and anything bigger is refused', () {
      expect(Money(Money.maxCentavos).format(), '₱999,999,999,999.99');
      expect(() => Money(Money.maxCentavos + 1), throwsArgumentError);
    });
  });

  group('Money.tryParse reads what people type', () {
    final ok = {
      '1250.50': 125050,
      '1,250.50': 125050,
      '₱1,250.5': 125050,
      'P20': 2000,
      'PHP 20': 2000,
      ' 300 ': 30000,
      '.5': 50,
      '7.': 700,
      '0': 0,
      '-300': -30000,
      '−₱45.25': -4525,
      '₱-45.25': -4525,
      '12,345,678.90': 1234567890,
    };
    ok.forEach((typed, centavos) {
      test('"$typed" → $centavos', () => expect(Money.tryParse(typed)?.centavos, centavos));
    });

    final bad = ['', ' ', '.', 'abc', '1.005', '1,25.00', '12,34', '1.2.3', '₱', '--5', '1e5', '9999999999999'];
    for (final typed in bad) {
      test('"$typed" is not an amount', () => expect(Money.tryParse(typed), isNull));
    }
  });
}
