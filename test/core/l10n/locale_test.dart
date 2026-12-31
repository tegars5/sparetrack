import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/theme/app_theme.dart';

void main() {
  testWidgets('Date picker uses Indonesian locale and displays Januari', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () {
                showDatePicker(
                  context: context,
                  initialDate: DateTime(2027, 1, 15),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
              },
              child: const Text('Pilih Tanggal'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pilih Tanggal'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Januari'), findsWidgets);
  });
}
