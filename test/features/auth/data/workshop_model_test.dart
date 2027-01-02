import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/features/auth/data/models/workshop_model.dart';
import 'package:sparetrack/features/auth/domain/entities/workshop.dart';

void main() {
  group('WorkshopModel', () {
    test('fromJson parses complete workshop row and converts to entity', () {
      final json = <String, dynamic>{
        'id': '11111111-1111-1111-1111-111111111111',
        'owner_id': '22222222-2222-2222-2222-222222222222',
        'name': 'Bengkel Sumber Rejeki',
        'address': 'Jl. Raya Selatan No. 5',
        'phone': '08123456789',
        'created_at': '2027-01-01T08:00:00Z',
        'updated_at': '2027-01-02T09:30:00Z',
      };

      final model = WorkshopModel.fromJson(json);
      final entity = model.toEntity();

      expect(
        entity,
        Workshop(
          id: '11111111-1111-1111-1111-111111111111',
          ownerId: '22222222-2222-2222-2222-222222222222',
          name: 'Bengkel Sumber Rejeki',
          address: 'Jl. Raya Selatan No. 5',
          phone: '08123456789',
          createdAt: DateTime.utc(2027, 1, 1, 8, 0, 0),
          updatedAt: DateTime.utc(2027, 1, 2, 9, 30, 0),
        ),
      );
    });

    test('fromJson handles nullable address and phone fields', () {
      final json = <String, dynamic>{
        'id': '11111111-1111-1111-1111-111111111111',
        'owner_id': '22222222-2222-2222-2222-222222222222',
        'name': 'Bengkel Baru',
        'address': null,
        'phone': null,
        'created_at': '2027-01-01T08:00:00Z',
        'updated_at': '2027-01-01T08:00:00Z',
      };

      final entity = WorkshopModel.fromJson(json).toEntity();
      expect(entity.address, isNull);
      expect(entity.phone, isNull);
    });

    test('toUpdatePayload contains strictly name, address, phone (3 granted columns)', () {
      final payload = WorkshopModel.toUpdatePayload(
        name: '  Bengkel Harapan  ',
        address: '  Jl. Ahmad Yani 12  ',
        phone: '  081200001111  ',
      );

      expect(payload.keys.toSet(), equals({'name', 'address', 'phone'}));
      expect(payload.containsKey('id'), isFalse);
      expect(payload.containsKey('owner_id'), isFalse);
      expect(payload.containsKey('created_at'), isFalse);
      expect(payload.containsKey('updated_at'), isFalse);
      expect(payload['name'], 'Bengkel Harapan');
      expect(payload['address'], 'Jl. Ahmad Yani 12');
      expect(payload['phone'], '081200001111');
    });

    test(
      'toUpdatePayload normalizes empty or whitespace optional fields to null',
      () {
        final payload = WorkshopModel.toUpdatePayload(
          name: 'Bengkel Utama',
          address: '   ',
          phone: '',
        );

        expect(payload, <String, dynamic>{
          'name': 'Bengkel Utama',
          'address': null,
          'phone': null,
        });
      },
    );

    test(
      'Workshop.copyWith can explicitly clear address and phone to null',
      () {
        final original = Workshop(
          id: 'id-1',
          ownerId: 'owner-1',
          name: 'Bengkel A',
          address: 'Jl. Lama',
          phone: '08111',
          createdAt: DateTime.utc(2027, 1, 1),
          updatedAt: DateTime.utc(2027, 1, 1),
        );

        final cleared = original.copyWith(address: null, phone: null);
        expect(cleared.address, isNull);
        expect(cleared.phone, isNull);
        expect(cleared.name, 'Bengkel A');
      },
    );
  });
}
