import 'package:flutter/services.dart';
import 'package:sparetrack/core/utils/currency_formatter.dart';

/// `TextInputFormatter` yang memformat nominal menjadi `Rp1.500.000` saat diketik.
///
/// Menolak karakter non-digit dan nilai melebihi [maxAmount] (bawaan `999.999.999.999`),
/// serta mempertahankan posisi kursor relatif terhadap jumlah digit di kanan kursor.
class RupiahInputFormatter extends TextInputFormatter {
  RupiahInputFormatter({this.maxAmount = kMaxTransactionAmount});

  final int maxAmount;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawText = newValue.text;
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Hilangkan nol di depan agar "0" atau "005" tidak menjadi "Rp0".
    final normalizedDigits = digitsOnly.replaceFirst(RegExp(r'^0+'), '');
    if (normalizedDigits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final parsed = int.tryParse(normalizedDigits);
    if (parsed == null || parsed > maxAmount) {
      return oldValue;
    }

    final formatted = formatRupiah(parsed);

    // Hitung jumlah digit di sebelah kanan kursor baru untuk memetakan posisi kursor.
    final selectionEnd = newValue.selection.end.clamp(0, rawText.length);
    final rightSlice = rawText.substring(selectionEnd);
    final digitsRightOfCursor = RegExp(r'[0-9]').allMatches(rightSlice).length;

    final cursorOffset = _offsetForDigitsFromRight(
      formatted,
      digitsRightOfCursor,
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }

  static int _offsetForDigitsFromRight(String formatted, int digitsFromRight) {
    if (digitsFromRight == 0) {
      return formatted.length;
    }
    var seen = 0;
    for (var i = formatted.length - 1; i >= 0; i--) {
      final code = formatted.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        seen++;
        if (seen == digitsFromRight) {
          return i;
        }
      }
    }
    // Jangan letakkan kursor sebelum prefix "Rp".
    return formatted.startsWith('Rp') ? 2 : 0;
  }
}
