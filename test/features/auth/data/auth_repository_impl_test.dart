import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/errors/error_mapper.dart';
import 'package:sparetrack/core/errors/failure.dart';
import 'package:sparetrack/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sparetrack/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _RecordingAuthDatasource implements AuthRemoteDatasource {
  Object? nextError;

  String? lastMethod;
  String? email;
  String? password;
  String? workshopName;
  String? token;
  OtpType? otpType;
  String? newPassword;

  void _maybeThrow() {
    if (nextError != null) throw nextError!;
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String workshopName,
  }) async {
    lastMethod = 'signUp';
    this.email = email;
    this.password = password;
    this.workshopName = workshopName;
    _maybeThrow();
  }

  @override
  Future<void> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    lastMethod = 'verifyOtp';
    this.email = email;
    this.token = token;
    otpType = type;
    _maybeThrow();
  }

  @override
  Future<void> resendSignupOtp({required String email}) async {
    lastMethod = 'resendSignupOtp';
    this.email = email;
    _maybeThrow();
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    lastMethod = 'signInWithPassword';
    this.email = email;
    this.password = password;
    _maybeThrow();
  }

  @override
  Future<void> resetPasswordForEmail({required String email}) async {
    lastMethod = 'resetPasswordForEmail';
    this.email = email;
    _maybeThrow();
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    lastMethod = 'updatePassword';
    this.newPassword = newPassword;
    _maybeThrow();
  }

  @override
  Future<void> signOut() async {
    lastMethod = 'signOut';
    _maybeThrow();
  }
}

void main() {
  late _RecordingAuthDatasource datasource;
  late AuthRepositoryImpl repository;

  setUp(() {
    datasource = _RecordingAuthDatasource();
    repository = AuthRepositoryImpl(datasource);
  });

  group('AuthRepositoryImpl — success & parameter forwarding', () {
    test(
      'signUp normalizes email & workshopName without trimming password',
      () async {
        await repository.signUp(
          email: '  Owner@Example.Invalid  ',
          password: ' Rahasia123 ',
          workshopName: '  Bengkel Jaya  ',
        );

        expect(datasource.lastMethod, 'signUp');
        expect(datasource.email, 'owner@example.invalid');
        expect(datasource.password, ' Rahasia123 ');
        expect(datasource.workshopName, 'Bengkel Jaya');
      },
    );

    test('verifySignupOtp forwards OtpType.signup and trims token', () async {
      await repository.verifySignupOtp(
        email: 'Owner@Example.Invalid',
        token: ' 12345678 ',
      );

      expect(datasource.lastMethod, 'verifyOtp');
      expect(datasource.email, 'owner@example.invalid');
      expect(datasource.token, '12345678');
      expect(datasource.otpType, OtpType.signup);
    });

    test('resendSignupOtp forwards normalized email', () async {
      await repository.resendSignupOtp(email: '  USER@Example.Invalid ');

      expect(datasource.lastMethod, 'resendSignupOtp');
      expect(datasource.email, 'user@example.invalid');
    });

    test('signIn forwards normalized email and exact password', () async {
      await repository.signIn(
        email: '  Owner@Example.Invalid ',
        password: 'PasswordKu8',
      );

      expect(datasource.lastMethod, 'signInWithPassword');
      expect(datasource.email, 'owner@example.invalid');
      expect(datasource.password, 'PasswordKu8');
    });

    test('sendPasswordResetOtp forwards normalized email', () async {
      await repository.sendPasswordResetOtp(email: '  Reset@Example.Invalid ');

      expect(datasource.lastMethod, 'resetPasswordForEmail');
      expect(datasource.email, 'reset@example.invalid');
    });

    test(
      'verifyRecoveryOtp forwards OtpType.recovery and trims token',
      () async {
        await repository.verifyRecoveryOtp(
          email: 'Reset@Example.Invalid',
          token: ' 87654321 ',
        );

        expect(datasource.lastMethod, 'verifyOtp');
        expect(datasource.email, 'reset@example.invalid');
        expect(datasource.token, '87654321');
        expect(datasource.otpType, OtpType.recovery);
      },
    );

    test('updatePassword forwards newPassword unchanged', () async {
      await repository.updatePassword(newPassword: 'PasswordBaru99!');

      expect(datasource.lastMethod, 'updatePassword');
      expect(datasource.newPassword, 'PasswordBaru99!');
    });

    test('signOut delegates to datasource', () async {
      await repository.signOut();
      expect(datasource.lastMethod, 'signOut');
    });
  });

  group('AuthRepositoryImpl — error mapping & secret safety', () {
    test(
      'signIn always returns generic PRD message on AuthException',
      () async {
        datasource.nextError = const AuthApiException(
          'Invalid login credentials for password=SuperSecretPassword',
          statusCode: '400',
          code: 'invalid_credentials',
        );

        await expectLater(
          repository.signIn(
            email: 'owner@example.invalid',
            password: 'SuperSecretPassword',
          ),
          throwsA(
            isA<AuthFailure>()
                .having((f) => f.message, 'message', kGenericLoginErrorMessage)
                .having(
                  (f) => f.message,
                  'no secret leak',
                  isNot(contains('SuperSecretPassword')),
                ),
          ),
        );
      },
    );

    test('signIn maps AuthRetryableFetchException to NetworkFailure', () async {
      datasource.nextError = AuthRetryableFetchException(
        message: 'Failed host lookup',
      );

      await expectLater(
        repository.signIn(
          email: 'owner@example.invalid',
          password: 'Password123',
        ),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test(
      'verifySignupOtp maps expired OTP (HTTP 403) without leaking token',
      () async {
        datasource.nextError = const AuthApiException(
          'Token 12345678 has expired',
          statusCode: '403',
          code: 'otp_expired',
        );

        await expectLater(
          repository.verifySignupOtp(
            email: 'owner@example.invalid',
            token: '12345678',
          ),
          throwsA(
            isA<AuthFailure>()
                .having((f) => f.message, 'message', contains('kedaluwarsa'))
                .having(
                  (f) => f.message,
                  'no token leak',
                  isNot(contains('12345678')),
                ),
          ),
        );
      },
    );

    test(
      'verifyRecoveryOtp maps invalid OTP (HTTP 403) to OTP invalid message',
      () async {
        datasource.nextError = const AuthApiException(
          'Token is invalid',
          statusCode: '403',
          code: 'invalid_otp',
        );

        await expectLater(
          repository.verifyRecoveryOtp(
            email: 'owner@example.invalid',
            token: '00000000',
          ),
          throwsA(
            isA<AuthFailure>().having(
              (f) => f.message,
              'message',
              contains('Kode verifikasi tidak valid'),
            ),
          ),
        );
      },
    );

    test(
      'sendPasswordResetOtp maps rate limit 429 to safe Indonesian message',
      () async {
        datasource.nextError = const AuthApiException(
          'For security purposes, you can only request this after 60 seconds',
          statusCode: '429',
          code: 'over_email_send_rate_limit',
        );

        await expectLater(
          repository.sendPasswordResetOtp(email: 'owner@example.invalid'),
          throwsA(
            isA<AuthFailure>().having(
              (f) => f.message,
              'message',
              contains('Terlalu banyak percobaan'),
            ),
          ),
        );
      },
    );

    test(
      'updatePassword maps AuthSessionMissingException to session expired',
      () async {
        datasource.nextError = AuthSessionMissingException();

        await expectLater(
          repository.updatePassword(newPassword: 'PasswordBaru99'),
          throwsA(
            isA<AuthFailure>().having(
              (f) => f.message,
              'message',
              contains('Sesi Anda telah berakhir'),
            ),
          ),
        );
      },
    );

    test('updatePassword maps same_password to ValidationFailure', () async {
      datasource.nextError = const AuthApiException(
        'New password should be different from old password',
        statusCode: '422',
        code: 'same_password',
      );

      await expectLater(
        repository.updatePassword(newPassword: 'PasswordLama99'),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            contains('harus berbeda'),
          ),
        ),
      );
    });

    test(
      'updatePassword maps TimeoutException to uncertain write NetworkFailure',
      () async {
        datasource.nextError = TimeoutException('timeout');

        await expectLater(
          repository.updatePassword(newPassword: 'PasswordBaru99'),
          throwsA(
            isA<NetworkFailure>().having(
              (f) => f.isUncertainWrite,
              'isUncertainWrite',
              isTrue,
            ),
          ),
        );
      },
    );

    test('signOut maps SocketException to NetworkFailure', () async {
      datasource.nextError = const SocketException('No internet');

      await expectLater(repository.signOut(), throwsA(isA<NetworkFailure>()));
    });
  });
}
