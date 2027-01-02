/// Kontrak operasi autentikasi SpareTrack (PRD 4.1 AUTH-1 – AUTH-5).
///
/// Seluruh kegagalan harus dilempar sebagai `Failure` berbahasa Indonesia
/// tanpa mengekspos detail teknis atau kredensial.
abstract interface class AuthRepository {
  /// Mendaftarkan akun pemilik bengkel baru (AUTH-1).
  ///
  /// Mengirim metadata `workshop_name` yang dibaca trigger `handle_new_user`
  /// setelah email terverifikasi (D-018).
  Future<void> signUp({
    required String email,
    required String password,
    required String workshopName,
  });

  /// Memverifikasi kode OTP pendaftaran email (AUTH-2).
  Future<void> verifySignupOtp({required String email, required String token});

  /// Mengirim ulang kode OTP pendaftaran email (AUTH-2).
  Future<void> resendSignupOtp({required String email});

  /// Masuk dengan email dan password (AUTH-3).
  Future<void> signIn({required String email, required String password});

  /// Mengirim kode OTP reset password ke email (AUTH-4).
  Future<void> sendPasswordResetOtp({required String email});

  /// Memverifikasi kode OTP reset password (AUTH-4).
  Future<void> verifyRecoveryOtp({
    required String email,
    required String token,
  });

  /// Memperbarui password setelah verifikasi OTP recovery (AUTH-4).
  Future<void> updatePassword({required String newPassword});

  /// Keluar dari sesi aktif (AUTH-5).
  Future<void> signOut();
}
