import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/errors/failure.dart';
import 'package:sparetrack/features/auth/data/datasources/workshop_remote_datasource.dart';
import 'package:sparetrack/features/auth/data/models/workshop_model.dart';
import 'package:sparetrack/features/auth/data/repositories/workshop_repository_impl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _StubWorkshopDatasource implements WorkshopRemoteDatasource {
  @override
  String? activeUserId = '22222222-2222-2222-2222-222222222222';

  @override
  bool isCurrentUserEmailConfirmed = true;

  WorkshopModel? nextResult;
  Object? nextError;

  String? capturedOwnerId;
  Map<String, dynamic>? capturedPayload;
  int queryCount = 0;

  @override
  Future<WorkshopModel?> getMyWorkshop({required String ownerId}) async {
    queryCount++;
    capturedOwnerId = ownerId;
    if (nextError != null) throw nextError!;
    return nextResult;
  }

  @override
  Future<WorkshopModel?> updateMyWorkshop({
    required String ownerId,
    required Map<String, dynamic> payload,
  }) async {
    queryCount++;
    capturedOwnerId = ownerId;
    capturedPayload = Map<String, dynamic>.from(payload);
    if (nextError != null) throw nextError!;
    return nextResult;
  }
}

WorkshopModel _sampleModel({
  String name = 'Bengkel Sejahtera',
  String? address = 'Jl. Sudirman No. 1',
  String? phone = '081234567890',
}) {
  return WorkshopModel(
    id: '11111111-1111-1111-1111-111111111111',
    ownerId: '22222222-2222-2222-2222-222222222222',
    name: name,
    address: address,
    phone: phone,
    createdAt: DateTime.utc(2027, 1, 1),
    updatedAt: DateTime.utc(2027, 1, 2),
  );
}

void main() {
  late _StubWorkshopDatasource datasource;
  late WorkshopRepositoryImpl repository;

  setUp(() {
    datasource = _StubWorkshopDatasource();
    repository = WorkshopRepositoryImpl(datasource);
  });

  group('WorkshopRepositoryImpl.getMyWorkshop', () {
    test('returns Workshop entity for active verified owner', () async {
      datasource.nextResult = _sampleModel();

      final workshop = await repository.getMyWorkshop();

      expect(
        datasource.capturedOwnerId,
        '22222222-2222-2222-2222-222222222222',
      );
      expect(workshop.name, 'Bengkel Sejahtera');
      expect(workshop.ownerId, '22222222-2222-2222-2222-222222222222');
    });

    test('throws AuthFailure (session expired) when user is not logged in without querying DB', () async {
      datasource.activeUserId = null;

      await expectLater(
        repository.getMyWorkshop(),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            contains('Sesi Anda telah berakhir'),
          ),
        ),
      );
      expect(datasource.queryCount, 0);
    });

    test('throws AuthFailure (unverified email) when email is not confirmed (D-018)', () async {
      datasource.isCurrentUserEmailConfirmed = false;

      await expectLater(
        repository.getMyWorkshop(),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            contains('belum diverifikasi'),
          ),
        ),
      );
      expect(datasource.queryCount, 0);
    });

    test(
      'throws NotFoundFailure when verified user has no workshop row',
      () async {
        datasource.nextResult = null;

        await expectLater(
          repository.getMyWorkshop(),
          throwsA(
            isA<NotFoundFailure>().having(
              (f) => f.message,
              'message',
              contains('Data bengkel tidak ditemukan'),
            ),
          ),
        );
      },
    );

    test('maps PostgrestException 42501 to PermissionFailure without raw SQL detail', () async {
      datasource.nextError = const PostgrestException(
        message: 'permission denied for table workshops',
        code: '42501',
      );

      await expectLater(
        repository.getMyWorkshop(),
        throwsA(
          isA<PermissionFailure>().having(
            (f) => f.message,
            'no raw leak',
            isNot(contains('permission denied for table')),
          ),
        ),
      );
    });

    test(
      'maps generic database error to UnknownFailure without raw detail',
      () async {
        datasource.nextError = const PostgrestException(
          message: 'internal postgres failure detail',
          code: 'XX000',
        );

        await expectLater(
          repository.getMyWorkshop(),
          throwsA(
            isA<UnknownFailure>().having(
              (f) => f.message,
              'no raw leak',
              isNot(contains('internal postgres')),
            ),
          ),
        );
      },
    );
  });

  group('WorkshopRepositoryImpl.updateMyWorkshop', () {
    test(
      'uses active session ownerId and sends strictly name, address, phone',
      () async {
        datasource.nextResult = _sampleModel(
          name: 'Bengkel Maju',
          address: 'Jl. Diponegoro 9',
          phone: null,
        );

        final updated = await repository.updateMyWorkshop(
          name: '  Bengkel Maju  ',
          address: '  Jl. Diponegoro 9  ',
          phone: '   ',
        );

        expect(
          datasource.capturedOwnerId,
          '22222222-2222-2222-2222-222222222222',
        );
        expect(
          datasource.capturedPayload,
          equals(<String, dynamic>{
            'name': 'Bengkel Maju',
            'address': 'Jl. Diponegoro 9',
            'phone': null,
          }),
        );
        expect(datasource.capturedPayload!.keys.toSet(), {
          'name',
          'address',
          'phone',
        });
        expect(updated.name, 'Bengkel Maju');
        expect(updated.phone, isNull);
      },
    );

    test('throws AuthFailure when user is not logged in', () async {
      datasource.activeUserId = null;

      await expectLater(
        repository.updateMyWorkshop(name: 'Bengkel Baru'),
        throwsA(isA<AuthFailure>()),
      );
      expect(datasource.queryCount, 0);
    });

    test('throws AuthFailure when user email is not verified', () async {
      datasource.isCurrentUserEmailConfirmed = false;

      await expectLater(
        repository.updateMyWorkshop(name: 'Bengkel Baru'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            contains('belum diverifikasi'),
          ),
        ),
      );
      expect(datasource.queryCount, 0);
    });

    test('throws NotFoundFailure when update matches 0 rows', () async {
      datasource.nextResult = null;

      await expectLater(
        repository.updateMyWorkshop(name: 'Bengkel Baru'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('maps CHECK constraint 23514 to ValidationFailure', () async {
      datasource.nextError = const PostgrestException(
        message: 'new row violates check constraint "workshops_name_check"',
        code: '23514',
      );

      await expectLater(
        repository.updateMyWorkshop(name: ''),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'no raw constraint name',
            isNot(contains('workshops_name_check')),
          ),
        ),
      );
    });

    test(
      'maps SocketException to NetworkFailure with isUncertainWrite = true',
      () async {
        datasource.nextError = const SocketException('Connection lost');

        await expectLater(
          repository.updateMyWorkshop(name: 'Bengkel Baru'),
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
  });
}
