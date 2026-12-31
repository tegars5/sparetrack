import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/utils/clock.dart';
import 'package:sparetrack/core/utils/date_utils.dart';

void main() {
  group('DateOnly', () {
    test('today uses injected Clock', () {
      final clock = FixedClock(DateTime(2027, 1, 1, 23, 59));
      expect(DateOnly.today(clock), const DateOnly(2027, 1, 1));
    });

    test('tryParse validates ISO dates including leap years', () {
      expect(DateOnly.tryParse('2024-02-29'), const DateOnly(2024, 2, 29));
      expect(DateOnly.tryParse('2025-02-29'), isNull);
      expect(DateOnly.tryParse('2027-13-01'), isNull);
      expect(DateOnly.tryParse('2027-01-32'), isNull);
      expect(DateOnly.tryParse('01-01-2027'), isNull);
    });

    test('addDays crosses month and year boundaries accurately', () {
      expect(
        const DateOnly(2026, 12, 31).addDays(1),
        const DateOnly(2027, 1, 1),
      );
      expect(
        const DateOnly(2024, 2, 28).addDays(1),
        const DateOnly(2024, 2, 29),
      );
      expect(
        const DateOnly(2027, 1, 1).addDays(-1),
        const DateOnly(2026, 12, 31),
      );
    });

    test('toIsoDateString pads year, month, and day', () {
      expect(const DateOnly(2027, 1, 5).toIsoDateString(), '2027-01-05');
    });
  });
}
