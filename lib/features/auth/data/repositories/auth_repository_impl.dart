import 'package:sparetrack/core/errors/app_logger.dart';
import 'package:sparetrack/core/errors/error_mapper.dart';
import 'package:sparetrack/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sparetrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Implementasi [AuthRepository] yang memetakan seluruh exception ke [Failure]
/// berbahasa Indonesia tanpa mencatat kredensial atau OTP ke log.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._datasource);

  final AuthRemoteDatasource _datasource;

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String workshopName,
  }) async {
    try {
      await _datasource.signUp(
        email: _normalizeEmail(email),
        password: password,
        workshopName: workshopName.trim(),
      );
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.signUp failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error);
    }
  }

  @override
  Future<void> verifySignupOtp({
    required String email,
    required String token,
  }) async {
    try {
      await _datasource.verifyOtp(
        email: _normalizeEmail(email),
        token: token.trim(),
        type: OtpType.signup,
      );
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.verifySignupOtp failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error, isOtpVerification: true);
    }
  }

  @override
  Future<void> resendSignupOtp({required String email}) async {
    try {
      await _datasource.resendSignupOtp(email: _normalizeEmail(email));
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.resendSignupOtp failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _datasource.signInWithPassword(
        email: _normalizeEmail(email),
        password: password,
      );
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.signIn failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error, isLogin: true);
    }
  }

  @override
  Future<void> sendPasswordResetOtp({required String email}) async {
    try {
      await _datasource.resetPasswordForEmail(email: _normalizeEmail(email));
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.sendPasswordResetOtp failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error);
    }
  }

  @override
  Future<void> verifyRecoveryOtp({
    required String email,
    required String token,
  }) async {
    try {
      await _datasource.verifyOtp(
        email: _normalizeEmail(email),
        token: token.trim(),
        type: OtpType.recovery,
      );
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.verifyRecoveryOtp failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error, isOtpVerification: true);
    }
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    try {
      await _datasource.updatePassword(newPassword: newPassword);
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.updatePassword failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error, isWriteOperation: true);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _datasource.signOut();
    } catch (error, stackTrace) {
      AppLogger.debug(
        'AuthRepositoryImpl.signOut failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error);
    }
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();
}
