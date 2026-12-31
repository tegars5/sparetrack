import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/utils/rupiah_input_formatter.dart';

void main() {
  final formatter = RupiahInputFormatter();

  TextEditingValue apply(String oldText, String newText, {int? cursor}) {
    final oldVal = TextEditingValue(
      text: oldText,
      selection: TextSelection.collapsed(offset: oldText.length),
    );
    final newVal = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor ?? newText.length),
    );
    return formatter.formatEditUpdate(oldVal, newVal);
  }

  group('RupiahInputFormatter', () {
    test('formats digits into Rp1.500.000 as typed', () {
      final result = apply('Rp150.000', 'Rp150.0000');
      expect(result.text, 'Rp1.500.000');
      expect(result.selection.baseOffset, 'Rp1.500.000'.length);
    });

    test('strips non-digit characters and leading zeros', () {
      expect(apply('', 'abc').text, '');
      expect(apply('', '0').text, '');
      expect(apply('', '00500').text, 'Rp500');
    });

    test('rejects values exceeding Rp999.999.999.999', () {
      final maxFormatted = apply('', '999999999999');
      expect(maxFormatted.text, 'Rp999.999.999.999');

      final overflow = apply(maxFormatted.text, '${maxFormatted.text}0');
      expect(overflow.text, 'Rp999.999.999.999');
    });

    test('preserves cursor position when inserting digit in middle', () {
      // Old: Rp10.000 -> insert '5' after '1' => 'Rp150.000' with 4 digits on right.
      final result = apply('Rp10.000', 'Rp150.000', cursor: 4);
      expect(result.text, 'Rp150.000');
      expect(result.selection.baseOffset, 4);
    });
  });
}
