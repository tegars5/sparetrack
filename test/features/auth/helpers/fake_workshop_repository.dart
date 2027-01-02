import 'package:sparetrack/core/errors/failure.dart';
import 'package:sparetrack/features/auth/domain/entities/workshop.dart';
import 'package:sparetrack/features/auth/domain/repositories/workshop_repository.dart';

/// Hand-written fake [WorkshopRepository] untuk pengujian unit & widget Fase 3.
class FakeWorkshopRepository implements WorkshopRepository {
  FakeWorkshopRepository({Workshop? initialWorkshop})
    : currentWorkshop =
          initialWorkshop ??
          Workshop(
            id: '00000000-0000-0000-0000-000000000010',
            ownerId: '00000000-0000-0000-0000-000000000001',
            name: 'Bengkel Maju Jaya',
            address: 'Jl. Merdeka No. 10',
            phone: '081234567890',
            createdAt: DateTime.utc(2027, 1, 1),
            updatedAt: DateTime.utc(2027, 1, 1),
          );

  Workshop currentWorkshop;
  Failure? nextError;
  final List<String> calls = <String>[];

  @override
  Future<Workshop> getMyWorkshop() async {
    calls.add('getMyWorkshop');
    if (nextError != null) throw nextError!;
    return currentWorkshop;
  }

  @override
  Future<Workshop> updateMyWorkshop({
    required String name,
    String? address,
    String? phone,
  }) async {
    calls.add('updateMyWorkshop');
    if (nextError != null) throw nextError!;

    final trimmedAddress = address?.trim();
    final trimmedPhone = phone?.trim();
    currentWorkshop = currentWorkshop.copyWith(
      name: name.trim(),
      address: (trimmedAddress == null || trimmedAddress.isEmpty)
          ? null
          : trimmedAddress,
      phone: (trimmedPhone == null || trimmedPhone.isEmpty)
          ? null
          : trimmedPhone,
      updatedAt: DateTime.utc(2027, 1, 2),
    );
    return currentWorkshop;
  }
}
