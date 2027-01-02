import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sparetrack/core/services/supabase_providers.dart';
import 'package:sparetrack/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sparetrack/features/auth/data/datasources/workshop_remote_datasource.dart';
import 'package:sparetrack/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sparetrack/features/auth/data/repositories/workshop_repository_impl.dart';
import 'package:sparetrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:sparetrack/features/auth/domain/repositories/workshop_repository.dart';

/// Provider datasource autentikasi berbasis Supabase.
final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAuthRemoteDatasource(client);
});

/// Provider datasource profil bengkel berbasis Supabase.
final workshopRemoteDatasourceProvider = Provider<WorkshopRemoteDatasource>((
  ref,
) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseWorkshopRemoteDatasource(client);
});

/// Provider kontrak [AuthRepository] untuk seluruh fitur autentikasi.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final datasource = ref.watch(authRemoteDatasourceProvider);
  return AuthRepositoryImpl(datasource);
});

/// Provider kontrak [WorkshopRepository] untuk profil bengkel pemilik.
final workshopRepositoryProvider = Provider<WorkshopRepository>((ref) {
  final datasource = ref.watch(workshopRemoteDatasourceProvider);
  return WorkshopRepositoryImpl(datasource);
});
