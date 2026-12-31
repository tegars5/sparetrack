import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sparetrack/core/router/routes.dart';
import 'package:sparetrack/core/services/supabase_providers.dart';
import 'package:sparetrack/core/widgets/main_shell.dart';
import 'package:sparetrack/features/auth/presentation/screens/auth_placeholder_screens.dart';
import 'package:sparetrack/features/categories/presentation/screens/categories_placeholder_screen.dart';
import 'package:sparetrack/features/dashboard/presentation/screens/dashboard_placeholder_screen.dart';
import 'package:sparetrack/features/reports/presentation/screens/reports_placeholder_screen.dart';
import 'package:sparetrack/features/transactions/presentation/screens/transactions_placeholder_screens.dart';

/// Fungsi murni redirect untuk guard autentikasi agar mudah diuji.
String? computeAuthRedirect({
  required AuthStatus authStatus,
  required String location,
}) {
  final isAuthRoute = AppRoutes.authRoutes.contains(location);

  switch (authStatus) {
    case AuthStatus.unauthenticated:
      return isAuthRoute ? null : AppRoutes.login;
    case AuthStatus.unverified:
      return location == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail;
    case AuthStatus.authenticated:
      return isAuthRoute ? AppRoutes.dashboard : null;
  }
}

/// Memvalidasi parameter query `type` pada `/transactions/new`.
bool isValidTransactionTypeQuery(String? type) {
  return type == 'income' || type == 'expense';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Provider GoRouter utama yang reaktif terhadap perubahan [authStatusProvider].
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<AuthStatus>(authStatusProvider, (_, _) {
    refreshNotifier.refresh();
  });

  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authStatus = ref.read(authStatusProvider);
      return computeAuthRedirect(
        authStatus: authStatus,
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPlaceholderScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (context, state) =>
                    const TransactionsPlaceholderScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    redirect: (context, state) {
                      final type = state.uri.queryParameters['type'];
                      if (!isValidTransactionTypeQuery(type)) {
                        return AppRoutes.transactions;
                      }
                      return null;
                    },
                    builder: (context, state) {
                      final type = state.uri.queryParameters['type']!;
                      return TransactionFormPlaceholderScreen(type: type);
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return TransactionDetailPlaceholderScreen(id: id);
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return TransactionEditPlaceholderScreen(id: id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (context, state) => const ReportsPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePlaceholderScreen(),
                routes: [
                  GoRoute(
                    path: 'categories',
                    builder: (context, state) =>
                        const CategoriesPlaceholderScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Halaman yang Anda cari tidak tersedia.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(AppRoutes.dashboard),
                child: const Text('Kembali ke Beranda'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  ref.onDispose(router.dispose);
  return router;
});
