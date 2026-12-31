import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/theme/app_theme.dart';
import 'package:sparetrack/core/widgets/confirm_dialog.dart';

void main() {
  testWidgets('showConfirmDialog returns false on cancel and true on confirm', (
    tester,
  ) async {
    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () async {
                result = await showConfirmDialog(
                  context,
                  title: 'Hapus Transaksi',
                  message: 'Yakin ingin menghapus transaksi ini?',
                  confirmLabel: 'Hapus',
                  isDestructive: true,
                );
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(result, isFalse);

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });
}
