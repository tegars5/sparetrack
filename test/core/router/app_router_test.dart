import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/app.dart';
import 'package:sparetrack/core/router/app_router.dart';
import 'package:sparetrack/core/router/routes.dart';
import 'package:sparetrack/core/services/supabase_providers.dart';

void main() {
  group('computeAuthRedirect', () {
    test('redirects unauthenticated users from protected routes to /login', () {
      expect(
        computeAuthRedirect(
          authStatus: AuthStatus.unauthenticated,
          location: AppRoutes.dashboard,
        ),
        AppRoutes.login,
      );
      expect(
        computeAuthRedirect(
          authStatus: AuthStatus.unauthenticated,
          location: AppRoutes.login,
        ),
        isNull,
      );
    });

    test('redirects unverified users to /verify-email', () {
      expect(
        computeAuthRedirect(
          authStatus: AuthStatus.unverified,
          location: AppRoutes.dashboard,
        ),
        AppRoutes.verifyEmail,
      );
      expect(
        computeAuthRedirect(
          authStatus: AuthStatus.unverified,
          location: AppRoutes.verifyEmail,
        ),
        isNull,
      );
    });

    test(
      'redirects authenticated users away from auth routes to /dashboard',
      () {
        expect(
          computeAuthRedirect(
            authStatus: AuthStatus.authenticated,
            location: AppRoutes.login,
          ),
          AppRoutes.dashboard,
        );
        expect(
          computeAuthRedirect(
            authStatus: AuthStatus.authenticated,
            location: AppRoutes.transactions,
          ),
          isNull,
        );
      },
    );
  });

  group('appRouterProvider widget tests', () {
    testWidgets(
      'authenticated user sees 4-tab bottom navigation and can open valid /transactions/new',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            authStatusProvider.overrideWithValue(AuthStatus.authenticated),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const SpareTrackApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Dashboard'), findsWidgets);
        expect(find.text('Transaksi'), findsOneWidget);
        expect(find.text('Laporan'), findsOneWidget);
        expect(find.text('Profil'), findsOneWidget);

        final router = container.read(appRouterProvider);
        router.go('/transactions/new?type=income');
        await tester.pumpAndSettle();
        expect(find.text('Tambah Pendapatan'), findsOneWidget);

        router.go('/transactions/new?type=invalid');
        await tester.pumpAndSettle();
        expect(find.text('Halaman Daftar Transaksi (Tahap 5)'), findsOneWidget);
      },
    );

    testWidgets('unverified user is redirected to /verify-email', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStatusProvider.overrideWithValue(AuthStatus.unverified),
          ],
          child: const SpareTrackApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verifikasi Email'), findsOneWidget);
    });
  });
}
