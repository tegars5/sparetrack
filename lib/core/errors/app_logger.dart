import 'package:flutter/foundation.dart';

/// Logger debug lokal (D-017). Tidak mencetak di mode release dan menyaring
/// pola token/kredensial agar tidak bocor ke log (rules/04).
abstract final class AppLogger {
  static final RegExp _jwtPattern = RegExp(
    r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
  );
  static final RegExp _supabaseKeyPattern = RegExp(
    r'sb_(secret|publishable)_[A-Za-z0-9_-]+',
  );
  static final RegExp _bearerPattern = RegExp(
    r'Bearer\s+[A-Za-z0-9._-]+',
    caseSensitive: false,
  );
  static final RegExp _sensitiveParamPattern = RegExp(
    r'(password|token|otp|signedUrl|authorization)\s*[:=]\s*[^\s,&]+',
    caseSensitive: false,
  );

  /// Menyensor pola kredensial, JWT, OTP, dan signed URL dari pesan log.
  static String redact(String input) {
    return input
        .replaceAll(_jwtPattern, '[REDACTED_JWT]')
        .replaceAll(_supabaseKeyPattern, '[REDACTED_KEY]')
        .replaceAll(_bearerPattern, 'Bearer [REDACTED]')
        .replaceAllMapped(
          _sensitiveParamPattern,
          (m) => '${m.group(1)}=[REDACTED]',
        );
  }

  static void debug(String message, {Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    final safeMessage = redact(message);
    final safeError = error == null ? '' : ' | error=${redact('$error')}';
    debugPrint('[SpareTrack] $safeMessage$safeError');
    if (stackTrace != null) {
      debugPrint(redact(stackTrace.toString()));
    }
  }
}
