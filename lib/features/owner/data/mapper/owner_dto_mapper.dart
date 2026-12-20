import 'package:accountee/core/config/database.dart';
import 'package:accountee/core/utils/formatters.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';

extension OwnerDtoMapper on OwnerData {
  OwnerEntity toEntity() {
    return OwnerEntity(
      id: id,
      name: name,
      phoneNumber: phoneNumber,
      email: email,
      createdAt: Formatters.dateTime(createdAt),
      updatedAt: Formatters.dateTime(updatedAt),
    );
  }
}
