/// Abstraksi sumber waktu lokal perangkat agar logika tanggal deterministik saat diuji.
abstract interface class Clock {
  DateTime now();
}

/// Implementasi waktu nyata mengikuti zona waktu lokal perangkat (PRD 2).
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Implementasi waktu tetap untuk keperluan unit/widget test.
final class FixedClock implements Clock {
  const FixedClock(this.current);

  final DateTime current;

  @override
  DateTime now() => current;
}
