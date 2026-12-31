import 'package:intl/intl.dart';

/// Batas nominal transaksi sesuai PRD 4.3 (bilangan bulat Rupiah tanpa desimal).
const int kMinTransactionAmount = 1;
const int kMaxTransactionAmount = 999999999999;

final NumberFormat _rupiahDigitsFormat = NumberFormat('#,##0', 'id_ID');

/// Memformat bilangan bulat Rupiah tanpa desimal, contoh `Rp1.500.000`, `Rp0`, `-Rp50.000`.
String formatRupiah(int amount) {
  if (amount < 0) {
    return '-Rp${_rupiahDigitsFormat.format(amount.abs())}';
  }
  return 'Rp${_rupiahDigitsFormat.format(amount)}';
}

/// Memformat angka untuk tampilan laba/rugi sesuai PRD 4.5.
String formatProfitOrLoss(int amount) {
  if (amount < 0) {
    return 'Rugi ${formatRupiah(amount.abs())}';
  }
  return formatRupiah(amount);
}

/// Mengurai teks nominal Rupiah (misal `Rp1.500.000` atau `1500000`) menjadi `int`.
/// Mengembalikan `null` jika tidak ada digit valid atau melebihi batas `int`.
int? parseRupiah(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;

  final isNegative = trimmed.startsWith('-');
  final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digitsOnly.isEmpty) return null;

  final parsed = int.tryParse(digitsOnly);
  if (parsed == null) return null;
  return isNegative ? -parsed : parsed;
}

/// Memeriksa apakah nominal berada dalam rentang valid transaksi PRD (`Rp1`..`Rp999.999.999.999`).
bool isValidTransactionAmount(int? amount) {
  if (amount == null) return false;
  return amount >= kMinTransactionAmount && amount <= kMaxTransactionAmount;
}
