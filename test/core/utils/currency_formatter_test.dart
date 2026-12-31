import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/utils/currency_formatter.dart';

void main() {
  group('formatRupiah', () {
    test(
      'formats zero, positive, max, and negative values without decimals',
      () {
        expect(formatRupiah(0), 'Rp0');
        expect(formatRupiah(1), 'Rp1');
        expect(formatRupiah(1500000), 'Rp1.500.000');
        expect(formatRupiah(999999999999), 'Rp999.999.999.999');
        expect(formatRupiah(-50000), '-Rp50.000');
      },
    );
  });

  group('formatProfitOrLoss', () {
    test('displays Rugi for negative values', () {
      expect(formatProfitOrLoss(250000), 'Rp250.000');
      expect(formatProfitOrLoss(0), 'Rp0');
      expect(formatProfitOrLoss(-125000), 'Rugi Rp125.000');
    });
  });

  group('parseRupiah', () {
    test(
      'parses formatted strings and rejects empty or non-numeric strings',
      () {
        expect(parseRupiah('Rp1.500.000'), 1500000);
        expect(parseRupiah('1500000'), 1500000);
        expect(parseRupiah('Rp0'), 0);
        expect(parseRupiah('-Rp50.000'), -50000);
        expect(parseRupiah(''), isNull);
        expect(parseRupiah('   '), isNull);
        expect(parseRupiah('Rp'), isNull);
      },
    );
  });

  group('isValidTransactionAmount', () {
    test('enforces PRD boundaries Rp1 to Rp999.999.999.999', () {
      expect(isValidTransactionAmount(null), isFalse);
      expect(isValidTransactionAmount(-1), isFalse);
      expect(isValidTransactionAmount(0), isFalse);
      expect(isValidTransactionAmount(1), isTrue);
      expect(isValidTransactionAmount(999999999999), isTrue);
      expect(isValidTransactionAmount(1000000000000), isFalse);
    });
  });
}
