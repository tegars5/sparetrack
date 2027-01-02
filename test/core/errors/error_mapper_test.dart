import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/errors/app_logger.dart';
import 'package:sparetrack/core/errors/error_mapper.dart';
import 'package:sparetrack/core/errors/failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mapError', () {
    test('maps login AuthException to generic PRD message', () {
      final failure = mapError(
        const AuthException('Invalid login credentials', statusCode: '400'),
        isLogin: true,
      );
      expect(failure, isA<AuthFailure>());
      expect(failure.message, kGenericLoginErrorMessage);
    });

    test(
      'maps AuthRetryableFetchException to NetworkFailure even on login',
      () {
        final loginFailure = mapError(
          AuthRetryableFetchException(message: 'Connection reset by peer'),
          isLogin: true,
        );
        expect(loginFailure, isA<NetworkFailure>());
        expect(loginFailure.message, isNot(kGenericLoginErrorMessage));

        final writeFailure = mapError(
          AuthRetryableFetchException(message: 'Connection reset by peer'),
          isWriteOperation: true,
        );
        expect(writeFailure, isA<NetworkFailure>());
        expect(writeFailure.isUncertainWrite, isTrue);
      },
    );

    test('maps AuthSessionMissingException to session expired AuthFailure', () {
      final failure = mapError(AuthSessionMissingException());
      expect(failure, isA<AuthFailure>());
      expect(failure.message, contains('Sesi Anda telah berakhir'));
    });

    test('maps AuthWeakPasswordException to ValidationFailure', () {
      final failure = mapError(
        AuthWeakPasswordException(
          message: 'Password should be at least 8 characters',
          statusCode: '422',
          reasons: const ['length'],
        ),
      );
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, contains('minimal 8 karakter'));
    });

    test('maps otp_expired with HTTP 403 to OTP expired message (not session expired)', () {
      final failure = mapError(
        const AuthApiException(
          'Token has expired or is invalid',
          statusCode: '403',
          code: 'otp_expired',
        ),
        isOtpVerification: true,
      );
      expect(failure, isA<AuthFailure>());
      expect(failure.message, contains('kedaluwarsa'));
      expect(failure.message, isNot(contains('Sesi Anda telah berakhir')));
    });

    test(
      'maps invalid OTP 403 during OTP verification to OTP invalid message',
      () {
        final failure = mapError(
          const AuthApiException(
            'Token invalid',
            statusCode: '403',
            code: 'invalid_otp',
          ),
          isOtpVerification: true,
        );
        expect(failure, isA<AuthFailure>());
        expect(failure.message, contains('Kode verifikasi tidak valid'));
        expect(failure.message, isNot(contains('Sesi Anda telah berakhir')));
      },
    );

    test('maps same_password to ValidationFailure', () {
      final failure = mapError(
        const AuthApiException(
          'New password should be different from the old password',
          statusCode: '422',
          code: 'same_password',
        ),
      );
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, contains('harus berbeda'));
    });

    test('passes through existing NotFoundFailure unchanged', () {
      const original = NotFoundFailure('Data bengkel tidak ditemukan.');
      expect(mapError(original), same(original));
    });

    test('maps PostgrestException 23505 to ConflictFailure', () {
      final failure = mapError(
        const PostgrestException(message: 'duplicate key', code: '23505'),
      );
      expect(failure, isA<ConflictFailure>());
      expect(failure.message, isNot(contains('duplicate key')));
    });

    test('maps PostgrestException 42501 to PermissionFailure', () {
      final failure = mapError(
        const PostgrestException(message: 'rls violation', code: '42501'),
      );
      expect(failure, isA<PermissionFailure>());
    });

    test('maps TimeoutException on write with isUncertainWrite = true', () {
      final failure = mapError(
        TimeoutException('timed out'),
        isWriteOperation: true,
      );
      expect(failure, isA<NetworkFailure>());
      expect(failure.isUncertainWrite, isTrue);
      expect(failure.message, contains('Periksa daftar'));
    });

    test('maps SocketException on read with isUncertainWrite = false', () {
      final failure = mapError(const SocketException('Failed host lookup'));
      expect(failure, isA<NetworkFailure>());
      expect(failure.isUncertainWrite, isFalse);
    });

    test('maps StorageException 413 to StorageFailure', () {
      final failure = mapError(
        const StorageException('Payload too large', statusCode: '413'),
      );
      expect(failure, isA<StorageFailure>());
      expect(failure.message, contains('5 MB'));
    });

    test(
      'maps unknown object to UnknownFailure without leaking raw details',
      () {
        final failure = mapError(Exception('secret internal sql detail'));
        expect(failure, isA<UnknownFailure>());
        expect(failure.message, isNot(contains('secret internal')));
      },
    );
  });

  group('AppLogger.redact', () {
    test('redacts JWTs, Supabase keys, bearer tokens, and passwords', () {
      const sample =
          'Authorization: Bearer abc.def.ghi token=123456 password=rahasia '
          'jwt=eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.sig123 '
          'key=sb_publishable_abc123';
      final redacted = AppLogger.redact(sample);

      expect(redacted, isNot(contains('eyJhbGci')));
      expect(redacted, isNot(contains('sb_publishable_abc123')));
      expect(redacted, isNot(contains('rahasia')));
      expect(redacted, isNot(contains('123456')));
      expect(redacted, contains('[REDACTED_JWT]'));
      expect(redacted, contains('[REDACTED_KEY]'));
    });
  });
}
