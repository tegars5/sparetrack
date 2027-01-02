import 'package:sparetrack/features/auth/domain/entities/workshop.dart';

/// Kontrak operasi profil bengkel milik pengguna aktif (PRD 4.1 AUTH-6).
///
/// Tidak menerima `workshop_id` atau `owner_id` dari pemanggil; kepemilikan
/// diturunkan dari sesi aktif dan ditegakkan oleh RLS di Supabase.
abstract interface class WorkshopRepository {
  /// Mengambil profil bengkel milik pengguna yang sedang login & terverifikasi.
  Future<Workshop> getMyWorkshop();

  /// Memperbarui profil bengkel milik pengguna aktif.
  ///
  /// Hanya memperbarui kolom `name`, `address`, dan `phone` sesuai
  /// column-level GRANT di PostgreSQL.
  Future<Workshop> updateMyWorkshop({
    required String name,
    String? address,
    String? phone,
  });
}
