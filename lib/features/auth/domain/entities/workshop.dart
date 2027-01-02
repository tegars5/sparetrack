import 'package:flutter/foundation.dart';

/// Entitas profil bengkel milik satu akun pemilik (PRD 4.1 AUTH-6, D-004).
@immutable
class Workshop {
  const Workshop({
    required this.id,
    required this.ownerId,
    required this.name,
    this.address,
    this.phone,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String? address;
  final String? phone;
  final DateTime createdAt;
  final DateTime updatedAt;

  Workshop copyWith({
    String? id,
    String? ownerId,
    String? name,
    Object? address = _unset,
    Object? phone = _unset,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Workshop(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      address: identical(address, _unset) ? this.address : address as String?,
      phone: identical(phone, _unset) ? this.phone : phone as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Workshop &&
        other.id == id &&
        other.ownerId == ownerId &&
        other.name == name &&
        other.address == address &&
        other.phone == phone &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, name, address, phone, createdAt, updatedAt);

  @override
  String toString() => 'Workshop(id: $id, name: $name)';
}

const Object _unset = Object();
