import 'package:sparetrack/core/errors/failure.dart';
import 'package:sparetrack/features/auth/domain/repositories/auth_repository.dart';

/// Hand-written fake [AuthRepository] untuk pengujian unit & widget Fase 3.
class FakeAuthRepository implements AuthRepository {
  Failure? nextError;

  final List<String> calls = <String>[];
  String? lastEmail;
  String? lastWorkshopName;
  String? lastOtpToken;

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String workshopName,
  }) async {
    calls.add('signUp');
    lastEmail = email;
    lastWorkshopName = workshopName;
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> verifySignupOtp({
    required String email,
    required String token,
  }) async {
    calls.add('verifySignupOtp');
    lastEmail = email;
    lastOtpToken = token;
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> resendSignupOtp({required String email}) async {
    calls.add('resendSignupOtp');
    lastEmail = email;
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn');
    lastEmail = email;
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> sendPasswordResetOtp({required String email}) async {
    calls.add('sendPasswordResetOtp');
    lastEmail = email;
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> verifyRecoveryOtp({
    required String email,
    required String token,
  }) async {
    calls.add('verifyRecoveryOtp');
    lastEmail = email;
    lastOtpToken = token;
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    calls.add('updatePassword');
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    if (nextError != null) throw nextError!;
  }
}
