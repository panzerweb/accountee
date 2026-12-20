// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PlatformTableTable extends PlatformTable
    with TableInfo<$PlatformTableTable, PlatformData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlatformTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _platformNameMeta = const VerificationMeta(
    'platformName',
  );
  @override
  late final GeneratedColumn<String> platformName = GeneratedColumn<String>(
    'platform_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    platformName,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'platform_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlatformData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('platform_name')) {
      context.handle(
        _platformNameMeta,
        platformName.isAcceptableOrUnknown(
          data['platform_name']!,
          _platformNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_platformNameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlatformData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlatformData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      platformName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlatformTableTable createAlias(String alias) {
    return $PlatformTableTable(attachedDatabase, alias);
  }
}

class PlatformData extends DataClass implements Insertable<PlatformData> {
  final int id;
  final String platformName;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PlatformData({
    required this.id,
    required this.platformName,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['platform_name'] = Variable<String>(platformName);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlatformTableCompanion toCompanion(bool nullToAbsent) {
    return PlatformTableCompanion(
      id: Value(id),
      platformName: Value(platformName),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlatformData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlatformData(
      id: serializer.fromJson<int>(json['id']),
      platformName: serializer.fromJson<String>(json['platformName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'platformName': serializer.toJson<String>(platformName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlatformData copyWith({
    int? id,
    String? platformName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlatformData(
    id: id ?? this.id,
    platformName: platformName ?? this.platformName,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlatformData copyWithCompanion(PlatformTableCompanion data) {
    return PlatformData(
      id: data.id.present ? data.id.value : this.id,
      platformName: data.platformName.present
          ? data.platformName.value
          : this.platformName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlatformData(')
          ..write('id: $id, ')
          ..write('platformName: $platformName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, platformName, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlatformData &&
          other.id == this.id &&
          other.platformName == this.platformName &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlatformTableCompanion extends UpdateCompanion<PlatformData> {
  final Value<int> id;
  final Value<String> platformName;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PlatformTableCompanion({
    this.id = const Value.absent(),
    this.platformName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlatformTableCompanion.insert({
    this.id = const Value.absent(),
    required String platformName,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : platformName = Value(platformName);
  static Insertable<PlatformData> custom({
    Expression<int>? id,
    Expression<String>? platformName,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (platformName != null) 'platform_name': platformName,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlatformTableCompanion copyWith({
    Value<int>? id,
    Value<String>? platformName,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PlatformTableCompanion(
      id: id ?? this.id,
      platformName: platformName ?? this.platformName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (platformName.present) {
      map['platform_name'] = Variable<String>(platformName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlatformTableCompanion(')
          ..write('id: $id, ')
          ..write('platformName: $platformName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $OwnerTableTable extends OwnerTable
    with TableInfo<$OwnerTableTable, OwnerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnerTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phoneNumber,
    email,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owner_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OwnerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnerData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OwnerTableTable createAlias(String alias) {
    return $OwnerTableTable(attachedDatabase, alias);
  }
}

class OwnerData extends DataClass implements Insertable<OwnerData> {
  final int id;
  final String name;
  final String? phoneNumber;
  final String? email;
  final DateTime createdAt;
  final DateTime updatedAt;
  const OwnerData({
    required this.id,
    required this.name,
    this.phoneNumber,
    this.email,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OwnerTableCompanion toCompanion(bool nullToAbsent) {
    return OwnerTableCompanion(
      id: Value(id),
      name: Value(name),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory OwnerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnerData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      email: serializer.fromJson<String?>(json['email']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'email': serializer.toJson<String?>(email),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OwnerData copyWith({
    int? id,
    String? name,
    Value<String?> phoneNumber = const Value.absent(),
    Value<String?> email = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => OwnerData(
    id: id ?? this.id,
    name: name ?? this.name,
    phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
    email: email.present ? email.value : this.email,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OwnerData copyWithCompanion(OwnerTableCompanion data) {
    return OwnerData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      email: data.email.present ? data.email.value : this.email,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnerData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, phoneNumber, email, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnerData &&
          other.id == this.id &&
          other.name == this.name &&
          other.phoneNumber == this.phoneNumber &&
          other.email == this.email &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OwnerTableCompanion extends UpdateCompanion<OwnerData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> phoneNumber;
  final Value<String?> email;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const OwnerTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  OwnerTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<OwnerData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? phoneNumber,
    Expression<String>? email,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (email != null) 'email': email,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  OwnerTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? phoneNumber,
    Value<String?>? email,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return OwnerTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnerTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PlatformAccountTableTable extends PlatformAccountTable
    with TableInfo<$PlatformAccountTableTable, PlatformAccountData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlatformAccountTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _platformIdMeta = const VerificationMeta(
    'platformId',
  );
  @override
  late final GeneratedColumn<int> platformId = GeneratedColumn<int>(
    'platform_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES platform_table (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES owner_table (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _passwordEncryptedMeta = const VerificationMeta(
    'passwordEncrypted',
  );
  @override
  late final GeneratedColumn<String> passwordEncrypted =
      GeneratedColumn<String>(
        'password_encrypted',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _platformCodesEncryptedMeta =
      const VerificationMeta('platformCodesEncrypted');
  @override
  late final GeneratedColumn<String> platformCodesEncrypted =
      GeneratedColumn<String>(
        'platform_codes_encrypted',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    platformId,
    ownerId,
    username,
    email,
    passwordEncrypted,
    platformCodesEncrypted,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'platform_account_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlatformAccountData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('platform_id')) {
      context.handle(
        _platformIdMeta,
        platformId.isAcceptableOrUnknown(data['platform_id']!, _platformIdMeta),
      );
    } else if (isInserting) {
      context.missing(_platformIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('password_encrypted')) {
      context.handle(
        _passwordEncryptedMeta,
        passwordEncrypted.isAcceptableOrUnknown(
          data['password_encrypted']!,
          _passwordEncryptedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordEncryptedMeta);
    }
    if (data.containsKey('platform_codes_encrypted')) {
      context.handle(
        _platformCodesEncryptedMeta,
        platformCodesEncrypted.isAcceptableOrUnknown(
          data['platform_codes_encrypted']!,
          _platformCodesEncryptedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlatformAccountData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlatformAccountData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      platformId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}platform_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      passwordEncrypted: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_encrypted'],
      )!,
      platformCodesEncrypted: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_codes_encrypted'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlatformAccountTableTable createAlias(String alias) {
    return $PlatformAccountTableTable(attachedDatabase, alias);
  }
}

class PlatformAccountData extends DataClass
    implements Insertable<PlatformAccountData> {
  final int id;
  final int platformId;
  final int ownerId;
  final String? username;
  final String? email;
  final String passwordEncrypted;
  final String? platformCodesEncrypted;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PlatformAccountData({
    required this.id,
    required this.platformId,
    required this.ownerId,
    this.username,
    this.email,
    required this.passwordEncrypted,
    this.platformCodesEncrypted,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['platform_id'] = Variable<int>(platformId);
    map['owner_id'] = Variable<int>(ownerId);
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['password_encrypted'] = Variable<String>(passwordEncrypted);
    if (!nullToAbsent || platformCodesEncrypted != null) {
      map['platform_codes_encrypted'] = Variable<String>(
        platformCodesEncrypted,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlatformAccountTableCompanion toCompanion(bool nullToAbsent) {
    return PlatformAccountTableCompanion(
      id: Value(id),
      platformId: Value(platformId),
      ownerId: Value(ownerId),
      username: username == null && nullToAbsent
          ? const Value.absent()
          : Value(username),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      passwordEncrypted: Value(passwordEncrypted),
      platformCodesEncrypted: platformCodesEncrypted == null && nullToAbsent
          ? const Value.absent()
          : Value(platformCodesEncrypted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlatformAccountData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlatformAccountData(
      id: serializer.fromJson<int>(json['id']),
      platformId: serializer.fromJson<int>(json['platformId']),
      ownerId: serializer.fromJson<int>(json['ownerId']),
      username: serializer.fromJson<String?>(json['username']),
      email: serializer.fromJson<String?>(json['email']),
      passwordEncrypted: serializer.fromJson<String>(json['passwordEncrypted']),
      platformCodesEncrypted: serializer.fromJson<String?>(
        json['platformCodesEncrypted'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'platformId': serializer.toJson<int>(platformId),
      'ownerId': serializer.toJson<int>(ownerId),
      'username': serializer.toJson<String?>(username),
      'email': serializer.toJson<String?>(email),
      'passwordEncrypted': serializer.toJson<String>(passwordEncrypted),
      'platformCodesEncrypted': serializer.toJson<String?>(
        platformCodesEncrypted,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlatformAccountData copyWith({
    int? id,
    int? platformId,
    int? ownerId,
    Value<String?> username = const Value.absent(),
    Value<String?> email = const Value.absent(),
    String? passwordEncrypted,
    Value<String?> platformCodesEncrypted = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlatformAccountData(
    id: id ?? this.id,
    platformId: platformId ?? this.platformId,
    ownerId: ownerId ?? this.ownerId,
    username: username.present ? username.value : this.username,
    email: email.present ? email.value : this.email,
    passwordEncrypted: passwordEncrypted ?? this.passwordEncrypted,
    platformCodesEncrypted: platformCodesEncrypted.present
        ? platformCodesEncrypted.value
        : this.platformCodesEncrypted,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlatformAccountData copyWithCompanion(PlatformAccountTableCompanion data) {
    return PlatformAccountData(
      id: data.id.present ? data.id.value : this.id,
      platformId: data.platformId.present
          ? data.platformId.value
          : this.platformId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      username: data.username.present ? data.username.value : this.username,
      email: data.email.present ? data.email.value : this.email,
      passwordEncrypted: data.passwordEncrypted.present
          ? data.passwordEncrypted.value
          : this.passwordEncrypted,
      platformCodesEncrypted: data.platformCodesEncrypted.present
          ? data.platformCodesEncrypted.value
          : this.platformCodesEncrypted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlatformAccountData(')
          ..write('id: $id, ')
          ..write('platformId: $platformId, ')
          ..write('ownerId: $ownerId, ')
          ..write('username: $username, ')
          ..write('email: $email, ')
          ..write('passwordEncrypted: $passwordEncrypted, ')
          ..write('platformCodesEncrypted: $platformCodesEncrypted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    platformId,
    ownerId,
    username,
    email,
    passwordEncrypted,
    platformCodesEncrypted,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlatformAccountData &&
          other.id == this.id &&
          other.platformId == this.platformId &&
          other.ownerId == this.ownerId &&
          other.username == this.username &&
          other.email == this.email &&
          other.passwordEncrypted == this.passwordEncrypted &&
          other.platformCodesEncrypted == this.platformCodesEncrypted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlatformAccountTableCompanion
    extends UpdateCompanion<PlatformAccountData> {
  final Value<int> id;
  final Value<int> platformId;
  final Value<int> ownerId;
  final Value<String?> username;
  final Value<String?> email;
  final Value<String> passwordEncrypted;
  final Value<String?> platformCodesEncrypted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PlatformAccountTableCompanion({
    this.id = const Value.absent(),
    this.platformId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.username = const Value.absent(),
    this.email = const Value.absent(),
    this.passwordEncrypted = const Value.absent(),
    this.platformCodesEncrypted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlatformAccountTableCompanion.insert({
    this.id = const Value.absent(),
    required int platformId,
    required int ownerId,
    this.username = const Value.absent(),
    this.email = const Value.absent(),
    required String passwordEncrypted,
    this.platformCodesEncrypted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : platformId = Value(platformId),
       ownerId = Value(ownerId),
       passwordEncrypted = Value(passwordEncrypted);
  static Insertable<PlatformAccountData> custom({
    Expression<int>? id,
    Expression<int>? platformId,
    Expression<int>? ownerId,
    Expression<String>? username,
    Expression<String>? email,
    Expression<String>? passwordEncrypted,
    Expression<String>? platformCodesEncrypted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (platformId != null) 'platform_id': platformId,
      if (ownerId != null) 'owner_id': ownerId,
      if (username != null) 'username': username,
      if (email != null) 'email': email,
      if (passwordEncrypted != null) 'password_encrypted': passwordEncrypted,
      if (platformCodesEncrypted != null)
        'platform_codes_encrypted': platformCodesEncrypted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlatformAccountTableCompanion copyWith({
    Value<int>? id,
    Value<int>? platformId,
    Value<int>? ownerId,
    Value<String?>? username,
    Value<String?>? email,
    Value<String>? passwordEncrypted,
    Value<String?>? platformCodesEncrypted,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PlatformAccountTableCompanion(
      id: id ?? this.id,
      platformId: platformId ?? this.platformId,
      ownerId: ownerId ?? this.ownerId,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordEncrypted: passwordEncrypted ?? this.passwordEncrypted,
      platformCodesEncrypted:
          platformCodesEncrypted ?? this.platformCodesEncrypted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (platformId.present) {
      map['platform_id'] = Variable<int>(platformId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (passwordEncrypted.present) {
      map['password_encrypted'] = Variable<String>(passwordEncrypted.value);
    }
    if (platformCodesEncrypted.present) {
      map['platform_codes_encrypted'] = Variable<String>(
        platformCodesEncrypted.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlatformAccountTableCompanion(')
          ..write('id: $id, ')
          ..write('platformId: $platformId, ')
          ..write('ownerId: $ownerId, ')
          ..write('username: $username, ')
          ..write('email: $email, ')
          ..write('passwordEncrypted: $passwordEncrypted, ')
          ..write('platformCodesEncrypted: $platformCodesEncrypted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlatformTableTable platformTable = $PlatformTableTable(this);
  late final $OwnerTableTable ownerTable = $OwnerTableTable(this);
  late final $PlatformAccountTableTable platformAccountTable =
      $PlatformAccountTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    platformTable,
    ownerTable,
    platformAccountTable,
  ];
}

typedef $$PlatformTableTableCreateCompanionBuilder =
    PlatformTableCompanion Function({
      Value<int> id,
      required String platformName,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$PlatformTableTableUpdateCompanionBuilder =
    PlatformTableCompanion Function({
      Value<int> id,
      Value<String> platformName,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$PlatformTableTableReferences
    extends BaseReferences<_$AppDatabase, $PlatformTableTable, PlatformData> {
  $$PlatformTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $PlatformAccountTableTable,
    List<PlatformAccountData>
  >
  _platformAccountTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.platformAccountTable,
        aliasName: 'platform_table__id__platform_account_table__platform_id',
      );

  $$PlatformAccountTableTableProcessedTableManager
  get platformAccountTableRefs {
    final manager = $$PlatformAccountTableTableTableManager(
      $_db,
      $_db.platformAccountTable,
    ).filter((f) => f.platformId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _platformAccountTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlatformTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlatformTableTable> {
  $$PlatformTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platformName => $composableBuilder(
    column: $table.platformName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> platformAccountTableRefs(
    Expression<bool> Function($$PlatformAccountTableTableFilterComposer f) f,
  ) {
    final $$PlatformAccountTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.platformAccountTable,
      getReferencedColumn: (t) => t.platformId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlatformAccountTableTableFilterComposer(
            $db: $db,
            $table: $db.platformAccountTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlatformTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlatformTableTable> {
  $$PlatformTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platformName => $composableBuilder(
    column: $table.platformName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlatformTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlatformTableTable> {
  $$PlatformTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get platformName => $composableBuilder(
    column: $table.platformName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> platformAccountTableRefs<T extends Object>(
    Expression<T> Function($$PlatformAccountTableTableAnnotationComposer a) f,
  ) {
    final $$PlatformAccountTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.platformAccountTable,
          getReferencedColumn: (t) => t.platformId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlatformAccountTableTableAnnotationComposer(
                $db: $db,
                $table: $db.platformAccountTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PlatformTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlatformTableTable,
          PlatformData,
          $$PlatformTableTableFilterComposer,
          $$PlatformTableTableOrderingComposer,
          $$PlatformTableTableAnnotationComposer,
          $$PlatformTableTableCreateCompanionBuilder,
          $$PlatformTableTableUpdateCompanionBuilder,
          (PlatformData, $$PlatformTableTableReferences),
          PlatformData,
          PrefetchHooks Function({bool platformAccountTableRefs})
        > {
  $$PlatformTableTableTableManager(_$AppDatabase db, $PlatformTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlatformTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlatformTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlatformTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> platformName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlatformTableCompanion(
                id: id,
                platformName: platformName,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String platformName,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlatformTableCompanion.insert(
                id: id,
                platformName: platformName,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PlatformTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({platformAccountTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (platformAccountTableRefs) db.platformAccountTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (platformAccountTableRefs)
                    await $_getPrefetchedData<
                      PlatformData,
                      $PlatformTableTable,
                      PlatformAccountData
                    >(
                      currentTable: table,
                      referencedTable: $$PlatformTableTableReferences
                          ._platformAccountTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PlatformTableTableReferences(
                            db,
                            table,
                            p0,
                          ).platformAccountTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.platformId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlatformTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlatformTableTable,
      PlatformData,
      $$PlatformTableTableFilterComposer,
      $$PlatformTableTableOrderingComposer,
      $$PlatformTableTableAnnotationComposer,
      $$PlatformTableTableCreateCompanionBuilder,
      $$PlatformTableTableUpdateCompanionBuilder,
      (PlatformData, $$PlatformTableTableReferences),
      PlatformData,
      PrefetchHooks Function({bool platformAccountTableRefs})
    >;
typedef $$OwnerTableTableCreateCompanionBuilder =
    OwnerTableCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> phoneNumber,
      Value<String?> email,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$OwnerTableTableUpdateCompanionBuilder =
    OwnerTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> phoneNumber,
      Value<String?> email,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$OwnerTableTableReferences
    extends BaseReferences<_$AppDatabase, $OwnerTableTable, OwnerData> {
  $$OwnerTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $PlatformAccountTableTable,
    List<PlatformAccountData>
  >
  _platformAccountTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.platformAccountTable,
        aliasName: 'owner_table__id__platform_account_table__owner_id',
      );

  $$PlatformAccountTableTableProcessedTableManager
  get platformAccountTableRefs {
    final manager = $$PlatformAccountTableTableTableManager(
      $_db,
      $_db.platformAccountTable,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _platformAccountTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OwnerTableTableFilterComposer
    extends Composer<_$AppDatabase, $OwnerTableTable> {
  $$OwnerTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> platformAccountTableRefs(
    Expression<bool> Function($$PlatformAccountTableTableFilterComposer f) f,
  ) {
    final $$PlatformAccountTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.platformAccountTable,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlatformAccountTableTableFilterComposer(
            $db: $db,
            $table: $db.platformAccountTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OwnerTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnerTableTable> {
  $$OwnerTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OwnerTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnerTableTable> {
  $$OwnerTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> platformAccountTableRefs<T extends Object>(
    Expression<T> Function($$PlatformAccountTableTableAnnotationComposer a) f,
  ) {
    final $$PlatformAccountTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.platformAccountTable,
          getReferencedColumn: (t) => t.ownerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlatformAccountTableTableAnnotationComposer(
                $db: $db,
                $table: $db.platformAccountTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$OwnerTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnerTableTable,
          OwnerData,
          $$OwnerTableTableFilterComposer,
          $$OwnerTableTableOrderingComposer,
          $$OwnerTableTableAnnotationComposer,
          $$OwnerTableTableCreateCompanionBuilder,
          $$OwnerTableTableUpdateCompanionBuilder,
          (OwnerData, $$OwnerTableTableReferences),
          OwnerData,
          PrefetchHooks Function({bool platformAccountTableRefs})
        > {
  $$OwnerTableTableTableManager(_$AppDatabase db, $OwnerTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnerTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnerTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnerTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phoneNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => OwnerTableCompanion(
                id: id,
                name: name,
                phoneNumber: phoneNumber,
                email: email,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> phoneNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => OwnerTableCompanion.insert(
                id: id,
                name: name,
                phoneNumber: phoneNumber,
                email: email,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OwnerTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({platformAccountTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (platformAccountTableRefs) db.platformAccountTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (platformAccountTableRefs)
                    await $_getPrefetchedData<
                      OwnerData,
                      $OwnerTableTable,
                      PlatformAccountData
                    >(
                      currentTable: table,
                      referencedTable: $$OwnerTableTableReferences
                          ._platformAccountTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OwnerTableTableReferences(
                            db,
                            table,
                            p0,
                          ).platformAccountTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.ownerId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OwnerTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnerTableTable,
      OwnerData,
      $$OwnerTableTableFilterComposer,
      $$OwnerTableTableOrderingComposer,
      $$OwnerTableTableAnnotationComposer,
      $$OwnerTableTableCreateCompanionBuilder,
      $$OwnerTableTableUpdateCompanionBuilder,
      (OwnerData, $$OwnerTableTableReferences),
      OwnerData,
      PrefetchHooks Function({bool platformAccountTableRefs})
    >;
typedef $$PlatformAccountTableTableCreateCompanionBuilder =
    PlatformAccountTableCompanion Function({
      Value<int> id,
      required int platformId,
      required int ownerId,
      Value<String?> username,
      Value<String?> email,
      required String passwordEncrypted,
      Value<String?> platformCodesEncrypted,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$PlatformAccountTableTableUpdateCompanionBuilder =
    PlatformAccountTableCompanion Function({
      Value<int> id,
      Value<int> platformId,
      Value<int> ownerId,
      Value<String?> username,
      Value<String?> email,
      Value<String> passwordEncrypted,
      Value<String?> platformCodesEncrypted,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$PlatformAccountTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PlatformAccountTableTable,
          PlatformAccountData
        > {
  $$PlatformAccountTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlatformTableTable _platformIdTable(_$AppDatabase db) => db
      .platformTable
      .createAlias('platform_account_table__platform_id__platform_table__id');

  $$PlatformTableTableProcessedTableManager get platformId {
    final $_column = $_itemColumn<int>('platform_id')!;

    final manager = $$PlatformTableTableTableManager(
      $_db,
      $_db.platformTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_platformIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OwnerTableTable _ownerIdTable(_$AppDatabase db) => db.ownerTable
      .createAlias('platform_account_table__owner_id__owner_table__id');

  $$OwnerTableTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<int>('owner_id')!;

    final manager = $$OwnerTableTableTableManager(
      $_db,
      $_db.ownerTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlatformAccountTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlatformAccountTableTable> {
  $$PlatformAccountTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordEncrypted => $composableBuilder(
    column: $table.passwordEncrypted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platformCodesEncrypted => $composableBuilder(
    column: $table.platformCodesEncrypted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlatformTableTableFilterComposer get platformId {
    final $$PlatformTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.platformId,
      referencedTable: $db.platformTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlatformTableTableFilterComposer(
            $db: $db,
            $table: $db.platformTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnerTableTableFilterComposer get ownerId {
    final $$OwnerTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.ownerTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnerTableTableFilterComposer(
            $db: $db,
            $table: $db.ownerTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlatformAccountTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlatformAccountTableTable> {
  $$PlatformAccountTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordEncrypted => $composableBuilder(
    column: $table.passwordEncrypted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platformCodesEncrypted => $composableBuilder(
    column: $table.platformCodesEncrypted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlatformTableTableOrderingComposer get platformId {
    final $$PlatformTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.platformId,
      referencedTable: $db.platformTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlatformTableTableOrderingComposer(
            $db: $db,
            $table: $db.platformTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnerTableTableOrderingComposer get ownerId {
    final $$OwnerTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.ownerTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnerTableTableOrderingComposer(
            $db: $db,
            $table: $db.ownerTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlatformAccountTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlatformAccountTableTable> {
  $$PlatformAccountTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get passwordEncrypted => $composableBuilder(
    column: $table.passwordEncrypted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get platformCodesEncrypted => $composableBuilder(
    column: $table.platformCodesEncrypted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PlatformTableTableAnnotationComposer get platformId {
    final $$PlatformTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.platformId,
      referencedTable: $db.platformTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlatformTableTableAnnotationComposer(
            $db: $db,
            $table: $db.platformTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnerTableTableAnnotationComposer get ownerId {
    final $$OwnerTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.ownerTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnerTableTableAnnotationComposer(
            $db: $db,
            $table: $db.ownerTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlatformAccountTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlatformAccountTableTable,
          PlatformAccountData,
          $$PlatformAccountTableTableFilterComposer,
          $$PlatformAccountTableTableOrderingComposer,
          $$PlatformAccountTableTableAnnotationComposer,
          $$PlatformAccountTableTableCreateCompanionBuilder,
          $$PlatformAccountTableTableUpdateCompanionBuilder,
          (PlatformAccountData, $$PlatformAccountTableTableReferences),
          PlatformAccountData,
          PrefetchHooks Function({bool platformId, bool ownerId})
        > {
  $$PlatformAccountTableTableTableManager(
    _$AppDatabase db,
    $PlatformAccountTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlatformAccountTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlatformAccountTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlatformAccountTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> platformId = const Value.absent(),
                Value<int> ownerId = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> passwordEncrypted = const Value.absent(),
                Value<String?> platformCodesEncrypted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlatformAccountTableCompanion(
                id: id,
                platformId: platformId,
                ownerId: ownerId,
                username: username,
                email: email,
                passwordEncrypted: passwordEncrypted,
                platformCodesEncrypted: platformCodesEncrypted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int platformId,
                required int ownerId,
                Value<String?> username = const Value.absent(),
                Value<String?> email = const Value.absent(),
                required String passwordEncrypted,
                Value<String?> platformCodesEncrypted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlatformAccountTableCompanion.insert(
                id: id,
                platformId: platformId,
                ownerId: ownerId,
                username: username,
                email: email,
                passwordEncrypted: passwordEncrypted,
                platformCodesEncrypted: platformCodesEncrypted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PlatformAccountTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({platformId = false, ownerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (platformId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.platformId,
                                referencedTable:
                                    $$PlatformAccountTableTableReferences
                                        ._platformIdTable(db),
                                referencedColumn:
                                    $$PlatformAccountTableTableReferences
                                        ._platformIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (ownerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ownerId,
                                referencedTable:
                                    $$PlatformAccountTableTableReferences
                                        ._ownerIdTable(db),
                                referencedColumn:
                                    $$PlatformAccountTableTableReferences
                                        ._ownerIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlatformAccountTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlatformAccountTableTable,
      PlatformAccountData,
      $$PlatformAccountTableTableFilterComposer,
      $$PlatformAccountTableTableOrderingComposer,
      $$PlatformAccountTableTableAnnotationComposer,
      $$PlatformAccountTableTableCreateCompanionBuilder,
      $$PlatformAccountTableTableUpdateCompanionBuilder,
      (PlatformAccountData, $$PlatformAccountTableTableReferences),
      PlatformAccountData,
      PrefetchHooks Function({bool platformId, bool ownerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlatformTableTableTableManager get platformTable =>
      $$PlatformTableTableTableManager(_db, _db.platformTable);
  $$OwnerTableTableTableManager get ownerTable =>
      $$OwnerTableTableTableManager(_db, _db.ownerTable);
  $$PlatformAccountTableTableTableManager get platformAccountTable =>
      $$PlatformAccountTableTableTableManager(_db, _db.platformAccountTable);
}
