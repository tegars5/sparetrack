import 'package:sparetrack/core/errors/app_logger.dart';
import 'package:sparetrack/core/errors/error_mapper.dart';
import 'package:sparetrack/core/errors/failure.dart';
import 'package:sparetrack/features/auth/data/datasources/workshop_remote_datasource.dart';
import 'package:sparetrack/features/auth/data/models/workshop_model.dart';
import 'package:sparetrack/features/auth/domain/entities/workshop.dart';
import 'package:sparetrack/features/auth/domain/repositories/workshop_repository.dart';

/// Implementasi [WorkshopRepository] yang menegakkan kepemilikan dari sesi aktif
/// dan membedakan kondisi belum login, belum terverifikasi, workshop tidak
/// ditemukan, izin ditolak, serta error database/jaringan.
class WorkshopRepositoryImpl implements WorkshopRepository {
  const WorkshopRepositoryImpl(this._datasource);

  final WorkshopRemoteDatasource _datasource;

  static const String _sessionExpiredMessage =
      'Sesi Anda telah berakhir. Silakan login kembali.';
  static const String _unverifiedEmailMessage =
      'Email Anda belum diverifikasi. Silakan selesaikan verifikasi email terlebih dahulu.';
  static const String _workshopNotFoundMessage =
      'Data bengkel tidak ditemukan. Silakan muat ulang atau login kembali.';

  @override
  Future<Workshop> getMyWorkshop() async {
    final ownerId = _requireVerifiedOwnerId();

    try {
      final model = await _datasource.getMyWorkshop(ownerId: ownerId);
      if (model == null) {
        throw const NotFoundFailure(_workshopNotFoundMessage);
      }
      return model.toEntity();
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.debug(
        'WorkshopRepositoryImpl.getMyWorkshop failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error);
    }
  }

  @override
  Future<Workshop> updateMyWorkshop({
    required String name,
    String? address,
    String? phone,
  }) async {
    final ownerId = _requireVerifiedOwnerId();
    final payload = WorkshopModel.toUpdatePayload(
      name: name,
      address: address,
      phone: phone,
    );

    try {
      final model = await _datasource.updateMyWorkshop(
        ownerId: ownerId,
        payload: payload,
      );
      if (model == null) {
        throw const NotFoundFailure(_workshopNotFoundMessage);
      }
      return model.toEntity();
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.debug(
        'WorkshopRepositoryImpl.updateMyWorkshop failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw mapError(error, isWriteOperation: true);
    }
  }

  String _requireVerifiedOwnerId() {
    final ownerId = _datasource.activeUserId;
    if (ownerId == null) {
      throw const AuthFailure(_sessionExpiredMessage);
    }
    if (!_datasource.isCurrentUserEmailConfirmed) {
      throw const AuthFailure(_unverifiedEmailMessage);
    }
    return ownerId;
  }
}
