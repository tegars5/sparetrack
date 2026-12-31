import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/errors/failure.dart';
import 'package:sparetrack/core/theme/app_theme.dart';
import 'package:sparetrack/core/widgets/async_value_view.dart';

void main() {
  Widget wrap(Widget child, {double textScale = 1.0}) {
    return MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('renders loading state', (tester) async {
    await tester.pumpWidget(
      wrap(
        AsyncValueView<List<String>>(
          value: const AsyncLoading(),
          dataBuilder: (_, _) => const SizedBox(),
          onRetry: () {},
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders empty state when isEmpty returns true', (tester) async {
    await tester.pumpWidget(
      wrap(
        AsyncValueView<List<String>>(
          value: const AsyncData([]),
          isEmpty: (items) => items.isEmpty,
          emptyTitle: 'Belum ada transaksi',
          dataBuilder: (_, _) => const Text('Data'),
          onRetry: () {},
        ),
      ),
    );
    expect(find.text('Belum ada transaksi'), findsOneWidget);
    expect(find.text('Data'), findsNothing);
  });

  testWidgets(
    'renders error state and invokes retry callback at 200% text scale',
    (tester) async {
      var retried = false;
      await tester.pumpWidget(
        wrap(
          AsyncValueView<List<String>>(
            value: const AsyncError(
              NetworkFailure('Tidak ada koneksi internet.'),
              StackTrace.empty,
            ),
            dataBuilder: (_, _) => const SizedBox(),
            onRetry: () => retried = true,
          ),
          textScale: 2.0,
        ),
      );

      expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
      await tester.tap(find.text('Coba lagi'));
      expect(retried, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders data state when populated', (tester) async {
    await tester.pumpWidget(
      wrap(
        AsyncValueView<List<String>>(
          value: const AsyncData(['Jasa Servis']),
          isEmpty: (items) => items.isEmpty,
          dataBuilder: (_, items) => Text(items.first),
          onRetry: () {},
        ),
      ),
    );
    expect(find.text('Jasa Servis'), findsOneWidget);
  });
}
