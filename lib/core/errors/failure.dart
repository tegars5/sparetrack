import 'package:flutter/foundation.dart';

/// Model error terstruktur untuk seluruh lapisan aplikasi.
///
/// [message] selalu berbahasa Indonesia yang ramah pengguna tanpa detail teknis (PRD 6).
@immutable
sealed class Failure {
  const Failure(this.message, {this.isUncertainWrite = false});

  final String message;

  /// Bernilai `true` jika koneksi terputus atau timeout saat operasi penulisan,
  /// sehingga aplikasi tidak boleh mengulang otomatis tanpa pengecekan pengguna (PRD 4.3).
  final bool isUncertainWrite;

  @override
  String toString() => '$runtimeType($message)';
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.isUncertainWrite = false});
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.isUncertainWrite = false});
}
