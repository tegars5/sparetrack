import 'dart:async';
import 'dart:io';

import 'package:sparetrack/core/errors/failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Pesan generik wajib untuk kegagalan login sesuai PRD 4.1.
const String kGenericLoginErrorMessage = 'Email atau password salah';

/// Memetakan exception teknis menjadi [Failure] berbahasa Indonesia tanpa detail teknis.
Failure mapError(
  Object error, {
  bool isWriteOperation = false,
  bool isLogin = false,
  bool isOtpVerification = false,
}) {
  if (error is Failure) return error;

  if (error is TimeoutException) {
    return NetworkFailure(
      isWriteOperation
          ? 'Koneksi terputus saat menyimpan. Periksa daftar terlebih dahulu sebelum mencoba lagi.'
          : 'Koneksi terlalu lambat. Silakan coba lagi.',
      isUncertainWrite: isWriteOperation,
    );
  }

  if (error is SocketException) {
    return NetworkFailure(
      isWriteOperation
          ? 'Koneksi internet terputus saat menyimpan. Periksa daftar terlebih dahulu sebelum mencoba lagi.'
          : 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      isUncertainWrite: isWriteOperation,
    );
  }

  if (error is AuthRetryableFetchException) {
    return NetworkFailure(
      isWriteOperation
          ? 'Tidak dapat terhubung ke server saat menyimpan. Periksa koneksi internet Anda lalu coba lagi.'
          : 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      isUncertainWrite: isWriteOperation,
    );
  }

  if (error is AuthSessionMissingException) {
    return const AuthFailure(
      'Sesi Anda telah berakhir. Silakan login kembali.',
    );
  }

  if (error is AuthWeakPasswordException) {
    return const ValidationFailure(
      'Password tidak memenuhi persyaratan keamanan. Gunakan minimal 8 karakter.',
    );
  }

  if (error is AuthException) {
    if (isLogin) {
      if (_isNetworkLikeStatus(error.statusCode)) {
        return const NetworkFailure(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        );
      }
      return const AuthFailure(kGenericLoginErrorMessage);
    }

    if (_isNetworkLikeStatus(error.statusCode)) {
      return NetworkFailure(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        isUncertainWrite: isWriteOperation,
      );
    }

    final status = error.statusCode;
    final code = error.code;

    if (status == '429' || code == 'over_email_send_rate_limit') {
      return const AuthFailure(
        'Terlalu banyak percobaan. Silakan tunggu beberapa saat lalu coba lagi.',
      );
    }
    if (code == 'otp_expired') {
      return const AuthFailure(
        'Kode verifikasi sudah kedaluwarsa. Minta kode baru lalu coba lagi.',
      );
    }
    if (isOtpVerification && (status == '400' || status == '403')) {
      return const AuthFailure(
        'Kode verifikasi tidak valid atau sudah kedaluwarsa. Periksa kembali kode Anda.',
      );
    }
    if (code == 'same_password') {
      return const ValidationFailure(
        'Password baru harus berbeda dari password sebelumnya.',
      );
    }
    if (status == '401' || status == '403') {
      return const AuthFailure(
        'Sesi Anda telah berakhir. Silakan login kembali.',
      );
    }
    return const AuthFailure(
      'Proses autentikasi gagal. Periksa kembali data Anda lalu coba lagi.',
    );
  }

  if (error is PostgrestException) {
    switch (error.code) {
      case '23505':
        return const ConflictFailure(
          'Data yang sama sudah ada. Gunakan nilai yang berbeda.',
        );
      case '42501':
        return const PermissionFailure(
          'Anda tidak memiliki izin untuk melakukan tindakan ini.',
        );
      case '23503':
      case '23514':
      case '22P02':
        return const ValidationFailure(
          'Data yang dimasukkan tidak valid. Periksa kembali isian Anda.',
        );
      default:
        return UnknownFailure(
          isWriteOperation
              ? 'Terjadi kendala saat menyimpan data. Periksa daftar sebelum mencoba lagi.'
              : 'Gagal memuat data. Silakan coba lagi.',
          isUncertainWrite: isWriteOperation,
        );
    }
  }

  if (error is StorageException) {
    if (error.statusCode == '413') {
      return const StorageFailure('Ukuran file terlalu besar. Maksimal 5 MB.');
    }
    if (error.statusCode == '401' || error.statusCode == '403') {
      return const PermissionFailure(
        'Anda tidak memiliki izin untuk mengakses file ini.',
      );
    }
    return const StorageFailure(
      'Gagal memproses foto nota. Silakan coba lagi.',
    );
  }

  return UnknownFailure(
    isWriteOperation
        ? 'Terjadi kesalahan saat menyimpan data. Periksa daftar sebelum mencoba lagi.'
        : 'Terjadi kesalahan. Silakan coba lagi.',
    isUncertainWrite: isWriteOperation,
  );
}

bool _isNetworkLikeStatus(String? statusCode) {
  return statusCode == '502' || statusCode == '503' || statusCode == '504';
}
