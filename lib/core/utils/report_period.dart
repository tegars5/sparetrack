import 'package:flutter/foundation.dart';
import 'package:sparetrack/core/utils/date_utils.dart';

/// Pilihan periode laporan sesuai PRD 4.5 (RPT-1).
enum ReportPeriod { today, thisWeek, thisMonth, thisYear, custom }

/// Rentang tanggal inklusif (`start <= end`).
@immutable
final class DateRange {
  DateRange({required this.start, required this.end})
    : assert(!start.isAfter(end), 'Tanggal mulai tidak boleh setelah akhir');

  final DateOnly start;
  final DateOnly end;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRange && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// Menghitung rentang tanggal inklusif untuk [period] berdasarkan [today].
///
/// Aturan PRD 4.5: minggu dimulai hari Senin (`weekday == 1`).
DateRange resolveReportPeriod(
  ReportPeriod period, {
  required DateOnly today,
  DateRange? customRange,
}) {
  switch (period) {
    case ReportPeriod.today:
      return DateRange(start: today, end: today);
    case ReportPeriod.thisWeek:
      final monday = today.addDays(-(today.weekday - DateTime.monday));
      final sunday = monday.addDays(6);
      return DateRange(start: monday, end: sunday);
    case ReportPeriod.thisMonth:
      final lastDay = DateOnly.daysInMonth(today.year, today.month);
      return DateRange(
        start: DateOnly(today.year, today.month, 1),
        end: DateOnly(today.year, today.month, lastDay),
      );
    case ReportPeriod.thisYear:
      return DateRange(
        start: DateOnly(today.year, 1, 1),
        end: DateOnly(today.year, 12, 31),
      );
    case ReportPeriod.custom:
      if (customRange == null) {
        throw ArgumentError(
          'customRange wajib diisi untuk ReportPeriod.custom',
        );
      }
      return customRange;
  }
}
