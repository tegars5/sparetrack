import 'package:sparetrack/features/auth/data/models/workshop_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Abstraksi tipis akses tabel `public.workshops` di Supabase.
abstract interface class WorkshopRemoteDatasource {
  /// Mengembalikan `user.id` jika sesi aktif tersedia, atau `null` jika belum login.
  String? get activeUserId;

  /// Bernilai `true` jika `emailConfirmedAt` pengguna aktif tidak `null`.
  bool get isCurrentUserEmailConfirmed;

  /// Mengambil baris bengkel milik [ownerId], atau `null` jika belum ada.
  Future<WorkshopModel?> getMyWorkshop({required String ownerId});

  /// Memperbarui baris bengkel milik [ownerId] menggunakan [payload]
  /// yang hanya berisi kolom `name`, `address`, dan `phone`.
  Future<WorkshopModel?> updateMyWorkshop({
    required String ownerId,
    required Map<String, dynamic> payload,
  });
}

/// Implementasi [WorkshopRemoteDatasource] berbasis `supabase_flutter` (`postgrest 2.9.2`).
class SupabaseWorkshopRemoteDatasource implements WorkshopRemoteDatasource {
  const SupabaseWorkshopRemoteDatasource(this._client);

  final SupabaseClient _client;

  static const String _table = 'workshops';

  @override
  String? get activeUserId {
    final session = _client.auth.currentSession;
    if (session == null) return null;
    return session.user.id;
  }

  @override
  bool get isCurrentUserEmailConfirmed {
    final session = _client.auth.currentSession;
    if (session == null) return false;
    return session.user.emailConfirmedAt != null;
  }

  @override
  Future<WorkshopModel?> getMyWorkshop({required String ownerId}) async {
    final row = await _client
        .from(_table)
        .select(WorkshopModel.selectColumns)
        .eq('owner_id', ownerId)
        .maybeSingle();

    if (row == null) return null;
    return WorkshopModel.fromJson(row);
  }

  @override
  Future<WorkshopModel?> updateMyWorkshop({
    required String ownerId,
    required Map<String, dynamic> payload,
  }) async {
    final row = await _client
        .from(_table)
        .update(payload)
        .eq('owner_id', ownerId)
        .select(WorkshopModel.selectColumns)
        .maybeSingle();

    if (row == null) return null;
    return WorkshopModel.fromJson(row);
  }
}
