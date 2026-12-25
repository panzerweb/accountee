import 'package:accountee/features/owner/data/models/owner_payload.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';

abstract class OwnerLocalRepository {
  Future<OwnerEntity> createOwner(OwnerPayload owner);
  Future<List<OwnerEntity>> getOwners();
  Future<OwnerEntity?> getOwnerById({required int id});
  Future<int> updateOwner({required int id, required OwnerPayload owner});
  Future<int> deleteOwner({required int id});
}
