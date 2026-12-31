import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/theme/app_colors.dart';
import 'package:sparetrack/core/theme/app_theme.dart';

void main() {
  testWidgets('AppTheme.light enforces minimum 48x48 dp button touch targets', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              FilledButton(onPressed: () {}, child: const Text('A')),
              OutlinedButton(onPressed: () {}, child: const Text('B')),
              IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
            ],
          ),
        ),
      ),
    );

    final filledSize = tester.getSize(find.byType(FilledButton));
    final outlinedSize = tester.getSize(find.byType(OutlinedButton));
    final iconSize = tester.getSize(find.byType(IconButton));

    expect(filledSize.width, greaterThanOrEqualTo(48));
    expect(filledSize.height, greaterThanOrEqualTo(48));
    expect(outlinedSize.width, greaterThanOrEqualTo(48));
    expect(outlinedSize.height, greaterThanOrEqualTo(48));
    expect(iconSize.width, greaterThanOrEqualTo(48));
    expect(iconSize.height, greaterThanOrEqualTo(48));
  });

  test(
    'AppColors provides distinct icons and labels for income and expense',
    () {
      expect(AppColors.incomeLabel, 'Pendapatan');
      expect(AppColors.expenseLabel, 'Pengeluaran');
      expect(AppColors.incomeIcon, isNot(equals(AppColors.expenseIcon)));
    },
  );
}
