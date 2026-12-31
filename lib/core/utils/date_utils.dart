import 'package:flutter/foundation.dart';
import 'package:sparetrack/core/utils/clock.dart';

/// Tanggal kalender murni tanpa komponen jam/zona waktu,
/// sehingga nilai kolom PostgreSQL `date` tidak bergeser antar zona waktu.
@immutable
final class DateOnly implements Comparable<DateOnly> {
  const DateOnly(this.year, this.month, this.day)
    : assert(month >= 1 && month <= 12),
      assert(day >= 1 && day <= 31);

  factory DateOnly.fromDateTime(DateTime dt) =>
      DateOnly(dt.year, dt.month, dt.day);

  factory DateOnly.today([Clock clock = const SystemClock()]) =>
      DateOnly.fromDateTime(clock.now());

  /// Mengurai format ISO `yyyy-MM-dd`. Mengembalikan `null` jika tidak valid.
  static DateOnly? tryParse(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
    if (match == null) return null;

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);

    if (month < 1 || month > 12) return null;
    final maxDay = daysInMonth(year, month);
    if (day < 1 || day > maxDay) return null;

    return DateOnly(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  /// Hari dalam minggu: Senin = 1 .. Minggu = 7.
  int get weekday => toDateTime().weekday;

  DateTime toDateTime() => DateTime(year, month, day);

  DateOnly addDays(int days) {
    final shifted = DateTime(year, month, day + days);
    return DateOnly(shifted.year, shifted.month, shifted.day);
  }

  String toIsoDateString() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool isAfter(DateOnly other) => compareTo(other) > 0;
  bool isBefore(DateOnly other) => compareTo(other) < 0;

  /// Jumlah hari pada [month] di [year] (memperhitungkan tahun kabisat).
  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  @override
  int compareTo(DateOnly other) {
    final yearCmp = year.compareTo(other.year);
    if (yearCmp != 0) return yearCmp;
    final monthCmp = month.compareTo(other.month);
    if (monthCmp != 0) return monthCmp;
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateOnly &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoDateString();
}
