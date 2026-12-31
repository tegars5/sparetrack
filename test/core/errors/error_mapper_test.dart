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
