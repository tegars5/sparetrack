import 'package:supabase_flutter/supabase_flutter.dart';

/// Abstraksi tipis akses Supabase Auth untuk memudahkan pengujian unit.
abstract interface class AuthRemoteDatasource {
  Future<void> signUp({
    required String email,
    required String password,
    required String workshopName,
  });

  Future<void> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  });

  Future<void> resendSignupOtp({required String email});

  Future<void> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> resetPasswordForEmail({required String email});

  Future<void> updatePassword({required String newPassword});

  Future<void> signOut();
}

/// Implementasi [AuthRemoteDatasource] berbasis `supabase_flutter` (`gotrue 2.27.4`).
class SupabaseAuthRemoteDatasource implements AuthRemoteDatasource {
  const SupabaseAuthRemoteDatasource(this._client);

  final SupabaseClient _client;

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String workshopName,
  }) async {
    await _client.auth.signUp(
      email: email,
      password: password,
      data: <String, dynamic>{'workshop_name': workshopName},
    );
  }

  @override
  Future<void> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    await _client.auth.verifyOTP(email: email, token: token, type: type);
  }

  @override
  Future<void> resendSignupOtp({required String email}) async {
    await _client.auth.resend(email: email, type: OtpType.signup);
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> resetPasswordForEmail({required String email}) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
