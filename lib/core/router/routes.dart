/// Konstanta rute aplikasi sesuai PRD 5.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyEmail = '/verify-email';
  static const String forgotPassword = '/forgot-password';

  static const String dashboard = '/dashboard';
  static const String transactions = '/transactions';
  static const String transactionNew = '/transactions/new';
  static const String transactionDetail = '/transactions/:id';
  static const String transactionEdit = '/transactions/:id/edit';
  static const String reports = '/reports';
  static const String profile = '/profile';
  static const String categories = '/profile/categories';

  static const Set<String> authRoutes = {
    login,
    register,
    verifyEmail,
    forgotPassword,
  };

  static String transactionDetailPath(String id) => '/transactions/$id';
  static String transactionEditPath(String id) => '/transactions/$id/edit';
  static String transactionNewPath(String type) =>
      '/transactions/new?type=$type';
}
