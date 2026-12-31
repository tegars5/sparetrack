import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/utils/date_utils.dart';
import 'package:sparetrack/core/utils/report_period.dart';

void main() {
  group('resolveReportPeriod', () {
    test('today returns single-day range', () {
      const today = DateOnly(2027, 1, 15);
      final range = resolveReportPeriod(ReportPeriod.today, today: today);
      expect(range, DateRange(start: today, end: today));
    });

    test(
      'thisWeek starts Monday for every day of the week across year boundary',
      () {
        // Week: Monday 2026-12-28 .. Sunday 2027-01-03
        final expected = DateRange(
          start: const DateOnly(2026, 12, 28),
          end: const DateOnly(2027, 1, 3),
        );

        for (var i = 0; i < 7; i++) {
          final day = const DateOnly(2026, 12, 28).addDays(i);
          expect(
            resolveReportPeriod(ReportPeriod.thisWeek, today: day),
            expected,
            reason: 'Failed for weekday ${day.weekday} ($day)',
          );
        }
      },
    );

    test('thisMonth handles leap-year February and regular February', () {
      expect(
        resolveReportPeriod(
          ReportPeriod.thisMonth,
          today: const DateOnly(2024, 2, 10),
        ),
        DateRange(
          start: const DateOnly(2024, 2, 1),
          end: const DateOnly(2024, 2, 29),
        ),
      );
      expect(
        resolveReportPeriod(
          ReportPeriod.thisMonth,
          today: const DateOnly(2025, 2, 10),
        ),
        DateRange(
          start: const DateOnly(2025, 2, 1),
          end: const DateOnly(2025, 2, 28),
        ),
      );
    });

    test('thisYear covers Jan 1 to Dec 31', () {
      expect(
        resolveReportPeriod(
          ReportPeriod.thisYear,
          today: const DateOnly(2027, 6, 15),
        ),
        DateRange(
          start: const DateOnly(2027, 1, 1),
          end: const DateOnly(2027, 12, 31),
        ),
      );
    });

    test('custom returns provided range and throws when missing', () {
      final custom = DateRange(
        start: const DateOnly(2027, 1, 1),
        end: const DateOnly(2027, 1, 10),
      );
      expect(
        resolveReportPeriod(
          ReportPeriod.custom,
          today: const DateOnly(2027, 1, 15),
          customRange: custom,
        ),
        custom,
      );
      expect(
        () => resolveReportPeriod(
          ReportPeriod.custom,
          today: const DateOnly(2027, 1, 15),
        ),
        throwsArgumentError,
      );
    });
  });
}
