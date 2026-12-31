import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/app.dart';
import 'package:sparetrack/core/services/supabase_providers.dart';

void main() {
  testWidgets('SpareTrackApp renders login route when unauthenticated', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(AuthStatus.unauthenticated),
        ],
        child: const SpareTrackApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('ConfigErrorApp displays validation errors', (tester) async {
    await tester.pumpWidget(
      const ConfigErrorApp(errors: ['SUPABASE_URL belum diisi.']),
    );

    expect(find.text('Konfigurasi Belum Lengkap'), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL belum diisi.'), findsOneWidget);
  });
}
