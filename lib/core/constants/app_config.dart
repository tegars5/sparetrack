import 'dart:convert';

/// Konfigurasi environment aplikasi yang disuntikkan via `--dart-define-from-file`.
class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  /// Membaca konfigurasi dari compile-time environment Dart.
  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
      ),
    );
  }

  final String supabaseUrl;
  final String supabasePublishableKey;

  /// Memvalidasi konfigurasi dan mengembalikan daftar error (kosong jika valid).
  List<String> validate() {
    final errors = <String>[];

    final trimmedUrl = supabaseUrl.trim();
    if (trimmedUrl.isEmpty) {
      errors.add('SUPABASE_URL belum diisi.');
    } else {
      final uri = Uri.tryParse(trimmedUrl);
      if (uri == null ||
          !uri.hasScheme ||
          (uri.scheme != 'https' && uri.scheme != 'http') ||
          uri.host.isEmpty) {
        errors.add('Format SUPABASE_URL tidak valid.');
      }
    }

    final trimmedKey = supabasePublishableKey.trim();
    if (trimmedKey.isEmpty) {
      errors.add('SUPABASE_PUBLISHABLE_KEY belum diisi.');
    } else if (_isForbiddenSecretKey(trimmedKey)) {
      errors.add(
        'SUPABASE_PUBLISHABLE_KEY tidak boleh menggunakan secret key atau service_role key.',
      );
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;

  /// Mendeteksi secret key (`sb_secret_*`) atau JWT dengan `role: service_role`.
  static bool _isForbiddenSecretKey(String key) {
    if (key.startsWith('sb_secret_')) {
      return true;
    }

    final parts = key.split('.');
    if (parts.length == 3) {
      try {
        final normalized = base64Url.normalize(parts[1]);
        final decoded = utf8.decode(base64Url.decode(normalized));
        final payload = jsonDecode(decoded);
        if (payload is Map<String, dynamic> &&
            payload['role'] == 'service_role') {
          return true;
        }
      } catch (_) {
        // Bukan JWT valid; biarkan ditangani validasi lain.
      }
    }

    return false;
  }
}
