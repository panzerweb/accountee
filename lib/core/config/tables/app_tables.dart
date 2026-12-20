/*
  Platforms entity

  id: int
  name: String
  created_at: DateTime
  updated_at: DateTime

  Owners Entity

  id: int
  name: String
  phone_number: String
  email: String

  PlatformAccounts Entity

  id: int
  platform_id: int FK
  owner_id: int FK
  username: String
  email: String
  password: String
  codes: String
    created_at: DateTime
  updated_at: DateTime
*/
import 'package:drift/drift.dart';

@DataClassName('PlatformData')
class PlatformTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get platformName => text().unique()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('OwnerData')
class OwnerTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get phoneNumber => text().nullable()();

  TextColumn get email => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('PlatformAccountData')
class PlatformAccountTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get platformId =>
      integer().references(PlatformTable, #id, onDelete: KeyAction.restrict)();

  IntColumn get ownerId =>
      integer().references(OwnerTable, #id, onDelete: KeyAction.restrict)();

  TextColumn get username => text().nullable()();

  TextColumn get email => text().nullable()();

  TextColumn get passwordEncrypted => text()();

  TextColumn get platformCodesEncrypted => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
