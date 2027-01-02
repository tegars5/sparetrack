import 'package:flutter/foundation.dart';
import 'package:sparetrack/features/auth/domain/entities/workshop.dart';

/// DTO untuk baris tabel `public.workshops` di Supabase.
@immutable
class WorkshopModel {
  const WorkshopModel({
    required this.id,
    required this.ownerId,
    required this.name,
    this.address,
    this.phone,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Daftar kolom eksplisit yang di-select dari `public.workshops`.
  static const String selectColumns =
      'id, owner_id, name, address, phone, created_at, updated_at';

  final String id;
  final String ownerId;
  final String name;
  final String? address;
  final String? phone;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory WorkshopModel.fromJson(Map<String, dynamic> json) {
    return WorkshopModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Payload `UPDATE` yang secara ketat hanya memuat 3 kolom yang di-grant
  /// untuk role `authenticated`: `name`, `address`, `phone`.
  static Map<String, dynamic> toUpdatePayload({
    required String name,
    String? address,
    String? phone,
  }) {
    final trimmedAddress = address?.trim();
    final trimmedPhone = phone?.trim();

    return <String, dynamic>{
      'name': name.trim(),
      'address': (trimmedAddress == null || trimmedAddress.isEmpty)
          ? null
          : trimmedAddress,
      'phone': (trimmedPhone == null || trimmedPhone.isEmpty)
          ? null
          : trimmedPhone,
    };
  }

  Workshop toEntity() {
    return Workshop(
      id: id,
      ownerId: ownerId,
      name: name,
      address: address,
      phone: phone,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
