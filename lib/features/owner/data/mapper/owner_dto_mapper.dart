import 'package:accountee/core/config/database.dart';
import 'package:accountee/features/owner/data/models/owner_payload.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:drift/drift.dart';

extension OwnerDtoMapper on OwnerData {
  OwnerEntity toEntity() {
    return OwnerEntity(
      id: id,
      name: name,
      phoneNumber: phoneNumber,
      email: email,
      createdAt: createdAt.toIso8601String(),
      updatedAt: updatedAt.toIso8601String(),
    );
  }
}

extension OwnerTableCompanionMapper on OwnerEntity {
  OwnerTableCompanion toTableCompanion() {
    return OwnerTableCompanion(
      id: Value(id),
      name: Value(name),
      phoneNumber: Value(phoneNumber),
      email: Value(email),
      createdAt: Value(DateTime.parse(createdAt)),
      updatedAt: Value(DateTime.parse(updatedAt)),
    );
  }
}

extension OwnerPayloadMapper on OwnerPayload {
  OwnerTableCompanion toTableCompanion() {
    return OwnerTableCompanion(
      name: Value(name),
      email: Value(email),
      phoneNumber: Value(phoneNumber),
    );
  }
}
