import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Status autentikasi aplikasi untuk kebutuhan router guard (fix V-04).
enum AuthStatus { unauthenticated, unverified, authenticated }

/// Provider klien Supabase tunggal agar mudah di-override pada pengujian.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Stream perubahan status autentikasi dari Supabase Auth.
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
});

/// Status autentikasi saat ini yang dipakai oleh GoRouter guard.
final authStatusProvider = Provider<AuthStatus>((ref) {
  // Berlangganan stream agar status otomatis diperbarui saat login/logout/verifikasi.
  ref.watch(authStateChangesProvider);
  final client = ref.watch(supabaseClientProvider);
  final session = client.auth.currentSession;
  final user = session?.user ?? client.auth.currentUser;

  if (session == null || user == null) {
    return AuthStatus.unauthenticated;
  }
  if (user.emailConfirmedAt == null) {
    return AuthStatus.unverified;
  }
  return AuthStatus.authenticated;
});

/// ID pengguna aktif saat ini (`null` jika belum login).
///
/// Provider fitur yang menyimpan data milik pengguna wajib melakukan `ref.watch`
/// pada provider ini agar state dibersihkan otomatis saat logout/ganti akun (PRD 4.1).
final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authStateChangesProvider);
  final client = ref.watch(supabaseClientProvider);
  return client.auth.currentUser?.id;
});
