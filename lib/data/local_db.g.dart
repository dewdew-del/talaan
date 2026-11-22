// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    email,
    fullName,
    avatarPath,
    role,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final String id;
  final String email;
  final String? fullName;
  final String? avatarPath;
  final String role;
  final String status;
  const ProfileRow({
    required this.id,
    required this.email,
    this.fullName,
    this.avatarPath,
    required this.role,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || fullName != null) {
      map['full_name'] = Variable<String>(fullName);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    map['role'] = Variable<String>(role);
    map['status'] = Variable<String>(status);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      email: Value(email),
      fullName: fullName == null && nullToAbsent
          ? const Value.absent()
          : Value(fullName),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      role: Value(role),
      status: Value(status),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      fullName: serializer.fromJson<String?>(json['full_name']),
      avatarPath: serializer.fromJson<String?>(json['avatar_path']),
      role: serializer.fromJson<String>(json['role']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'full_name': serializer.toJson<String?>(fullName),
      'avatar_path': serializer.toJson<String?>(avatarPath),
      'role': serializer.toJson<String>(role),
      'status': serializer.toJson<String>(status),
    };
  }

  ProfileRow copyWith({
    String? id,
    String? email,
    Value<String?> fullName = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    String? role,
    String? status,
  }) => ProfileRow(
    id: id ?? this.id,
    email: email ?? this.email,
    fullName: fullName.present ? fullName.value : this.fullName,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    role: role ?? this.role,
    status: status ?? this.status,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      role: data.role.present ? data.role.value : this.role,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('fullName: $fullName, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('role: $role, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, email, fullName, avatarPath, role, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.email == this.email &&
          other.fullName == this.fullName &&
          other.avatarPath == this.avatarPath &&
          other.role == this.role &&
          other.status == this.status);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<String> email;
  final Value<String?> fullName;
  final Value<String?> avatarPath;
  final Value<String> role;
  final Value<String> status;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.fullName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String email,
    this.fullName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    required String role,
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       email = Value(email),
       role = Value(role),
       status = Value(status);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? fullName,
    Expression<String>? avatarPath,
    Expression<String>? role,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (fullName != null) 'full_name': fullName,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? email,
    Value<String?>? fullName,
    Value<String?>? avatarPath,
    Value<String>? role,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarPath: avatarPath ?? this.avatarPath,
      role: role ?? this.role,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('fullName: $fullName, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EquipmentTable extends Equipment
    with TableInfo<$EquipmentTable, EquipmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EquipmentTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, category, photoPath, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equipment';
  @override
  VerificationContext validateIntegrity(
    Insertable<EquipmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EquipmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EquipmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $EquipmentTable createAlias(String alias) {
    return $EquipmentTable(attachedDatabase, alias);
  }
}

class EquipmentRow extends DataClass implements Insertable<EquipmentRow> {
  final String id;
  final String name;
  final String? category;
  final String? photoPath;
  final String status;
  const EquipmentRow({
    required this.id,
    required this.name,
    this.category,
    this.photoPath,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  EquipmentCompanion toCompanion(bool nullToAbsent) {
    return EquipmentCompanion(
      id: Value(id),
      name: Value(name),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      status: Value(status),
    );
  }

  factory EquipmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EquipmentRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String?>(json['category']),
      photoPath: serializer.fromJson<String?>(json['photo_path']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String?>(category),
      'photo_path': serializer.toJson<String?>(photoPath),
      'status': serializer.toJson<String>(status),
    };
  }

  EquipmentRow copyWith({
    String? id,
    String? name,
    Value<String?> category = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    String? status,
  }) => EquipmentRow(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category.present ? category.value : this.category,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    status: status ?? this.status,
  );
  EquipmentRow copyWithCompanion(EquipmentCompanion data) {
    return EquipmentRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EquipmentRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('photoPath: $photoPath, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, category, photoPath, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EquipmentRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.photoPath == this.photoPath &&
          other.status == this.status);
}

class EquipmentCompanion extends UpdateCompanion<EquipmentRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> category;
  final Value<String?> photoPath;
  final Value<String> status;
  final Value<int> rowid;
  const EquipmentCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EquipmentCompanion.insert({
    required String id,
    required String name,
    this.category = const Value.absent(),
    this.photoPath = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       status = Value(status);
  static Insertable<EquipmentRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? photoPath,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (photoPath != null) 'photo_path': photoPath,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EquipmentCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? category,
    Value<String?>? photoPath,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return EquipmentCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      photoPath: photoPath ?? this.photoPath,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EquipmentCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('photoPath: $photoPath, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BorrowsTable extends Borrows with TableInfo<$BorrowsTable, Borrow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorrowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _borrowerIdMeta = const VerificationMeta(
    'borrowerId',
  );
  @override
  late final GeneratedColumn<String> borrowerId = GeneratedColumn<String>(
    'borrower_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestedAtMeta = const VerificationMeta(
    'requestedAt',
  );
  @override
  late final GeneratedColumn<DateTime> requestedAt = GeneratedColumn<DateTime>(
    'requested_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _handedOverAtMeta = const VerificationMeta(
    'handedOverAt',
  );
  @override
  late final GeneratedColumn<DateTime> handedOverAt = GeneratedColumn<DateTime>(
    'handed_over_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _handedOverByMeta = const VerificationMeta(
    'handedOverBy',
  );
  @override
  late final GeneratedColumn<String> handedOverBy = GeneratedColumn<String>(
    'handed_over_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    borrowerId,
    title,
    requestedAt,
    handedOverAt,
    handedOverBy,
    photoPath,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'borrows';
  @override
  VerificationContext validateIntegrity(
    Insertable<Borrow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('borrower_id')) {
      context.handle(
        _borrowerIdMeta,
        borrowerId.isAcceptableOrUnknown(data['borrower_id']!, _borrowerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowerIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('requested_at')) {
      context.handle(
        _requestedAtMeta,
        requestedAt.isAcceptableOrUnknown(
          data['requested_at']!,
          _requestedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedAtMeta);
    }
    if (data.containsKey('handed_over_at')) {
      context.handle(
        _handedOverAtMeta,
        handedOverAt.isAcceptableOrUnknown(
          data['handed_over_at']!,
          _handedOverAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_handedOverAtMeta);
    }
    if (data.containsKey('handed_over_by')) {
      context.handle(
        _handedOverByMeta,
        handedOverBy.isAcceptableOrUnknown(
          data['handed_over_by']!,
          _handedOverByMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_handedOverByMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Borrow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Borrow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      borrowerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}borrower_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      requestedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}requested_at'],
      )!,
      handedOverAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}handed_over_at'],
      )!,
      handedOverBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}handed_over_by'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $BorrowsTable createAlias(String alias) {
    return $BorrowsTable(attachedDatabase, alias);
  }
}

class Borrow extends DataClass implements Insertable<Borrow> {
  final String id;
  final String borrowerId;
  final String title;
  final DateTime requestedAt;
  final DateTime handedOverAt;
  final String handedOverBy;
  final String? photoPath;
  final String status;
  const Borrow({
    required this.id,
    required this.borrowerId,
    required this.title,
    required this.requestedAt,
    required this.handedOverAt,
    required this.handedOverBy,
    this.photoPath,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['borrower_id'] = Variable<String>(borrowerId);
    map['title'] = Variable<String>(title);
    map['requested_at'] = Variable<DateTime>(requestedAt);
    map['handed_over_at'] = Variable<DateTime>(handedOverAt);
    map['handed_over_by'] = Variable<String>(handedOverBy);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  BorrowsCompanion toCompanion(bool nullToAbsent) {
    return BorrowsCompanion(
      id: Value(id),
      borrowerId: Value(borrowerId),
      title: Value(title),
      requestedAt: Value(requestedAt),
      handedOverAt: Value(handedOverAt),
      handedOverBy: Value(handedOverBy),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      status: Value(status),
    );
  }

  factory Borrow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Borrow(
      id: serializer.fromJson<String>(json['id']),
      borrowerId: serializer.fromJson<String>(json['borrower_id']),
      title: serializer.fromJson<String>(json['title']),
      requestedAt: serializer.fromJson<DateTime>(json['requested_at']),
      handedOverAt: serializer.fromJson<DateTime>(json['handed_over_at']),
      handedOverBy: serializer.fromJson<String>(json['handed_over_by']),
      photoPath: serializer.fromJson<String?>(json['photo_path']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'borrower_id': serializer.toJson<String>(borrowerId),
      'title': serializer.toJson<String>(title),
      'requested_at': serializer.toJson<DateTime>(requestedAt),
      'handed_over_at': serializer.toJson<DateTime>(handedOverAt),
      'handed_over_by': serializer.toJson<String>(handedOverBy),
      'photo_path': serializer.toJson<String?>(photoPath),
      'status': serializer.toJson<String>(status),
    };
  }

  Borrow copyWith({
    String? id,
    String? borrowerId,
    String? title,
    DateTime? requestedAt,
    DateTime? handedOverAt,
    String? handedOverBy,
    Value<String?> photoPath = const Value.absent(),
    String? status,
  }) => Borrow(
    id: id ?? this.id,
    borrowerId: borrowerId ?? this.borrowerId,
    title: title ?? this.title,
    requestedAt: requestedAt ?? this.requestedAt,
    handedOverAt: handedOverAt ?? this.handedOverAt,
    handedOverBy: handedOverBy ?? this.handedOverBy,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    status: status ?? this.status,
  );
  Borrow copyWithCompanion(BorrowsCompanion data) {
    return Borrow(
      id: data.id.present ? data.id.value : this.id,
      borrowerId: data.borrowerId.present
          ? data.borrowerId.value
          : this.borrowerId,
      title: data.title.present ? data.title.value : this.title,
      requestedAt: data.requestedAt.present
          ? data.requestedAt.value
          : this.requestedAt,
      handedOverAt: data.handedOverAt.present
          ? data.handedOverAt.value
          : this.handedOverAt,
      handedOverBy: data.handedOverBy.present
          ? data.handedOverBy.value
          : this.handedOverBy,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Borrow(')
          ..write('id: $id, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('title: $title, ')
          ..write('requestedAt: $requestedAt, ')
          ..write('handedOverAt: $handedOverAt, ')
          ..write('handedOverBy: $handedOverBy, ')
          ..write('photoPath: $photoPath, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    borrowerId,
    title,
    requestedAt,
    handedOverAt,
    handedOverBy,
    photoPath,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Borrow &&
          other.id == this.id &&
          other.borrowerId == this.borrowerId &&
          other.title == this.title &&
          other.requestedAt == this.requestedAt &&
          other.handedOverAt == this.handedOverAt &&
          other.handedOverBy == this.handedOverBy &&
          other.photoPath == this.photoPath &&
          other.status == this.status);
}

class BorrowsCompanion extends UpdateCompanion<Borrow> {
  final Value<String> id;
  final Value<String> borrowerId;
  final Value<String> title;
  final Value<DateTime> requestedAt;
  final Value<DateTime> handedOverAt;
  final Value<String> handedOverBy;
  final Value<String?> photoPath;
  final Value<String> status;
  final Value<int> rowid;
  const BorrowsCompanion({
    this.id = const Value.absent(),
    this.borrowerId = const Value.absent(),
    this.title = const Value.absent(),
    this.requestedAt = const Value.absent(),
    this.handedOverAt = const Value.absent(),
    this.handedOverBy = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BorrowsCompanion.insert({
    required String id,
    required String borrowerId,
    required String title,
    required DateTime requestedAt,
    required DateTime handedOverAt,
    required String handedOverBy,
    this.photoPath = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       borrowerId = Value(borrowerId),
       title = Value(title),
       requestedAt = Value(requestedAt),
       handedOverAt = Value(handedOverAt),
       handedOverBy = Value(handedOverBy),
       status = Value(status);
  static Insertable<Borrow> custom({
    Expression<String>? id,
    Expression<String>? borrowerId,
    Expression<String>? title,
    Expression<DateTime>? requestedAt,
    Expression<DateTime>? handedOverAt,
    Expression<String>? handedOverBy,
    Expression<String>? photoPath,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (borrowerId != null) 'borrower_id': borrowerId,
      if (title != null) 'title': title,
      if (requestedAt != null) 'requested_at': requestedAt,
      if (handedOverAt != null) 'handed_over_at': handedOverAt,
      if (handedOverBy != null) 'handed_over_by': handedOverBy,
      if (photoPath != null) 'photo_path': photoPath,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BorrowsCompanion copyWith({
    Value<String>? id,
    Value<String>? borrowerId,
    Value<String>? title,
    Value<DateTime>? requestedAt,
    Value<DateTime>? handedOverAt,
    Value<String>? handedOverBy,
    Value<String?>? photoPath,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return BorrowsCompanion(
      id: id ?? this.id,
      borrowerId: borrowerId ?? this.borrowerId,
      title: title ?? this.title,
      requestedAt: requestedAt ?? this.requestedAt,
      handedOverAt: handedOverAt ?? this.handedOverAt,
      handedOverBy: handedOverBy ?? this.handedOverBy,
      photoPath: photoPath ?? this.photoPath,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (borrowerId.present) {
      map['borrower_id'] = Variable<String>(borrowerId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (requestedAt.present) {
      map['requested_at'] = Variable<DateTime>(requestedAt.value);
    }
    if (handedOverAt.present) {
      map['handed_over_at'] = Variable<DateTime>(handedOverAt.value);
    }
    if (handedOverBy.present) {
      map['handed_over_by'] = Variable<String>(handedOverBy.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorrowsCompanion(')
          ..write('id: $id, ')
          ..write('borrowerId: $borrowerId, ')
          ..write('title: $title, ')
          ..write('requestedAt: $requestedAt, ')
          ..write('handedOverAt: $handedOverAt, ')
          ..write('handedOverBy: $handedOverBy, ')
          ..write('photoPath: $photoPath, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BorrowItemsTable extends BorrowItems
    with TableInfo<$BorrowItemsTable, BorrowItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorrowItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _borrowIdMeta = const VerificationMeta(
    'borrowId',
  );
  @override
  late final GeneratedColumn<String> borrowId = GeneratedColumn<String>(
    'borrow_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentIdMeta = const VerificationMeta(
    'equipmentId',
  );
  @override
  late final GeneratedColumn<String> equipmentId = GeneratedColumn<String>(
    'equipment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _returnedAtMeta = const VerificationMeta(
    'returnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> returnedAt = GeneratedColumn<DateTime>(
    'returned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _returnedToMeta = const VerificationMeta(
    'returnedTo',
  );
  @override
  late final GeneratedColumn<String> returnedTo = GeneratedColumn<String>(
    'returned_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conditionMeta = const VerificationMeta(
    'condition',
  );
  @override
  late final GeneratedColumn<String> condition = GeneratedColumn<String>(
    'condition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    borrowId,
    equipmentId,
    returnedAt,
    returnedTo,
    condition,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'borrow_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<BorrowItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('borrow_id')) {
      context.handle(
        _borrowIdMeta,
        borrowId.isAcceptableOrUnknown(data['borrow_id']!, _borrowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowIdMeta);
    }
    if (data.containsKey('equipment_id')) {
      context.handle(
        _equipmentIdMeta,
        equipmentId.isAcceptableOrUnknown(
          data['equipment_id']!,
          _equipmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_equipmentIdMeta);
    }
    if (data.containsKey('returned_at')) {
      context.handle(
        _returnedAtMeta,
        returnedAt.isAcceptableOrUnknown(data['returned_at']!, _returnedAtMeta),
      );
    }
    if (data.containsKey('returned_to')) {
      context.handle(
        _returnedToMeta,
        returnedTo.isAcceptableOrUnknown(data['returned_to']!, _returnedToMeta),
      );
    }
    if (data.containsKey('condition')) {
      context.handle(
        _conditionMeta,
        condition.isAcceptableOrUnknown(data['condition']!, _conditionMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {borrowId, equipmentId};
  @override
  BorrowItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BorrowItem(
      borrowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}borrow_id'],
      )!,
      equipmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment_id'],
      )!,
      returnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}returned_at'],
      ),
      returnedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}returned_to'],
      ),
      condition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condition'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $BorrowItemsTable createAlias(String alias) {
    return $BorrowItemsTable(attachedDatabase, alias);
  }
}

class BorrowItem extends DataClass implements Insertable<BorrowItem> {
  final String borrowId;
  final String equipmentId;
  final DateTime? returnedAt;
  final String? returnedTo;
  final String? condition;
  final String? note;
  const BorrowItem({
    required this.borrowId,
    required this.equipmentId,
    this.returnedAt,
    this.returnedTo,
    this.condition,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['borrow_id'] = Variable<String>(borrowId);
    map['equipment_id'] = Variable<String>(equipmentId);
    if (!nullToAbsent || returnedAt != null) {
      map['returned_at'] = Variable<DateTime>(returnedAt);
    }
    if (!nullToAbsent || returnedTo != null) {
      map['returned_to'] = Variable<String>(returnedTo);
    }
    if (!nullToAbsent || condition != null) {
      map['condition'] = Variable<String>(condition);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  BorrowItemsCompanion toCompanion(bool nullToAbsent) {
    return BorrowItemsCompanion(
      borrowId: Value(borrowId),
      equipmentId: Value(equipmentId),
      returnedAt: returnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(returnedAt),
      returnedTo: returnedTo == null && nullToAbsent
          ? const Value.absent()
          : Value(returnedTo),
      condition: condition == null && nullToAbsent
          ? const Value.absent()
          : Value(condition),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory BorrowItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BorrowItem(
      borrowId: serializer.fromJson<String>(json['borrow_id']),
      equipmentId: serializer.fromJson<String>(json['equipment_id']),
      returnedAt: serializer.fromJson<DateTime?>(json['returned_at']),
      returnedTo: serializer.fromJson<String?>(json['returned_to']),
      condition: serializer.fromJson<String?>(json['condition']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'borrow_id': serializer.toJson<String>(borrowId),
      'equipment_id': serializer.toJson<String>(equipmentId),
      'returned_at': serializer.toJson<DateTime?>(returnedAt),
      'returned_to': serializer.toJson<String?>(returnedTo),
      'condition': serializer.toJson<String?>(condition),
      'note': serializer.toJson<String?>(note),
    };
  }

  BorrowItem copyWith({
    String? borrowId,
    String? equipmentId,
    Value<DateTime?> returnedAt = const Value.absent(),
    Value<String?> returnedTo = const Value.absent(),
    Value<String?> condition = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => BorrowItem(
    borrowId: borrowId ?? this.borrowId,
    equipmentId: equipmentId ?? this.equipmentId,
    returnedAt: returnedAt.present ? returnedAt.value : this.returnedAt,
    returnedTo: returnedTo.present ? returnedTo.value : this.returnedTo,
    condition: condition.present ? condition.value : this.condition,
    note: note.present ? note.value : this.note,
  );
  BorrowItem copyWithCompanion(BorrowItemsCompanion data) {
    return BorrowItem(
      borrowId: data.borrowId.present ? data.borrowId.value : this.borrowId,
      equipmentId: data.equipmentId.present
          ? data.equipmentId.value
          : this.equipmentId,
      returnedAt: data.returnedAt.present
          ? data.returnedAt.value
          : this.returnedAt,
      returnedTo: data.returnedTo.present
          ? data.returnedTo.value
          : this.returnedTo,
      condition: data.condition.present ? data.condition.value : this.condition,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BorrowItem(')
          ..write('borrowId: $borrowId, ')
          ..write('equipmentId: $equipmentId, ')
          ..write('returnedAt: $returnedAt, ')
          ..write('returnedTo: $returnedTo, ')
          ..write('condition: $condition, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    borrowId,
    equipmentId,
    returnedAt,
    returnedTo,
    condition,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BorrowItem &&
          other.borrowId == this.borrowId &&
          other.equipmentId == this.equipmentId &&
          other.returnedAt == this.returnedAt &&
          other.returnedTo == this.returnedTo &&
          other.condition == this.condition &&
          other.note == this.note);
}

class BorrowItemsCompanion extends UpdateCompanion<BorrowItem> {
  final Value<String> borrowId;
  final Value<String> equipmentId;
  final Value<DateTime?> returnedAt;
  final Value<String?> returnedTo;
  final Value<String?> condition;
  final Value<String?> note;
  final Value<int> rowid;
  const BorrowItemsCompanion({
    this.borrowId = const Value.absent(),
    this.equipmentId = const Value.absent(),
    this.returnedAt = const Value.absent(),
    this.returnedTo = const Value.absent(),
    this.condition = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BorrowItemsCompanion.insert({
    required String borrowId,
    required String equipmentId,
    this.returnedAt = const Value.absent(),
    this.returnedTo = const Value.absent(),
    this.condition = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : borrowId = Value(borrowId),
       equipmentId = Value(equipmentId);
  static Insertable<BorrowItem> custom({
    Expression<String>? borrowId,
    Expression<String>? equipmentId,
    Expression<DateTime>? returnedAt,
    Expression<String>? returnedTo,
    Expression<String>? condition,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (borrowId != null) 'borrow_id': borrowId,
      if (equipmentId != null) 'equipment_id': equipmentId,
      if (returnedAt != null) 'returned_at': returnedAt,
      if (returnedTo != null) 'returned_to': returnedTo,
      if (condition != null) 'condition': condition,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BorrowItemsCompanion copyWith({
    Value<String>? borrowId,
    Value<String>? equipmentId,
    Value<DateTime?>? returnedAt,
    Value<String?>? returnedTo,
    Value<String?>? condition,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return BorrowItemsCompanion(
      borrowId: borrowId ?? this.borrowId,
      equipmentId: equipmentId ?? this.equipmentId,
      returnedAt: returnedAt ?? this.returnedAt,
      returnedTo: returnedTo ?? this.returnedTo,
      condition: condition ?? this.condition,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (borrowId.present) {
      map['borrow_id'] = Variable<String>(borrowId.value);
    }
    if (equipmentId.present) {
      map['equipment_id'] = Variable<String>(equipmentId.value);
    }
    if (returnedAt.present) {
      map['returned_at'] = Variable<DateTime>(returnedAt.value);
    }
    if (returnedTo.present) {
      map['returned_to'] = Variable<String>(returnedTo.value);
    }
    if (condition.present) {
      map['condition'] = Variable<String>(condition.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorrowItemsCompanion(')
          ..write('borrowId: $borrowId, ')
          ..write('equipmentId: $equipmentId, ')
          ..write('returnedAt: $returnedAt, ')
          ..write('returnedTo: $returnedTo, ')
          ..write('condition: $condition, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutCacheTable extends OutCache
    with TableInfo<$OutCacheTable, OutCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _equipmentIdMeta = const VerificationMeta(
    'equipmentId',
  );
  @override
  late final GeneratedColumn<String> equipmentId = GeneratedColumn<String>(
    'equipment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [equipmentId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'out_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('equipment_id')) {
      context.handle(
        _equipmentIdMeta,
        equipmentId.isAcceptableOrUnknown(
          data['equipment_id']!,
          _equipmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_equipmentIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {equipmentId};
  @override
  OutCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutCacheData(
      equipmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment_id'],
      )!,
    );
  }

  @override
  $OutCacheTable createAlias(String alias) {
    return $OutCacheTable(attachedDatabase, alias);
  }
}

class OutCacheData extends DataClass implements Insertable<OutCacheData> {
  final String equipmentId;
  const OutCacheData({required this.equipmentId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['equipment_id'] = Variable<String>(equipmentId);
    return map;
  }

  OutCacheCompanion toCompanion(bool nullToAbsent) {
    return OutCacheCompanion(equipmentId: Value(equipmentId));
  }

  factory OutCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutCacheData(
      equipmentId: serializer.fromJson<String>(json['equipment_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'equipment_id': serializer.toJson<String>(equipmentId),
    };
  }

  OutCacheData copyWith({String? equipmentId}) =>
      OutCacheData(equipmentId: equipmentId ?? this.equipmentId);
  OutCacheData copyWithCompanion(OutCacheCompanion data) {
    return OutCacheData(
      equipmentId: data.equipmentId.present
          ? data.equipmentId.value
          : this.equipmentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutCacheData(')
          ..write('equipmentId: $equipmentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => equipmentId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutCacheData && other.equipmentId == this.equipmentId);
}

class OutCacheCompanion extends UpdateCompanion<OutCacheData> {
  final Value<String> equipmentId;
  final Value<int> rowid;
  const OutCacheCompanion({
    this.equipmentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutCacheCompanion.insert({
    required String equipmentId,
    this.rowid = const Value.absent(),
  }) : equipmentId = Value(equipmentId);
  static Insertable<OutCacheData> custom({
    Expression<String>? equipmentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (equipmentId != null) 'equipment_id': equipmentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutCacheCompanion copyWith({Value<String>? equipmentId, Value<int>? rowid}) {
    return OutCacheCompanion(
      equipmentId: equipmentId ?? this.equipmentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (equipmentId.present) {
      map['equipment_id'] = Variable<String>(equipmentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutCacheCompanion(')
          ..write('equipmentId: $equipmentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _borrowIdMeta = const VerificationMeta(
    'borrowId',
  );
  @override
  late final GeneratedColumn<String> borrowId = GeneratedColumn<String>(
    'borrow_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    borrowId,
    payload,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('borrow_id')) {
      context.handle(
        _borrowIdMeta,
        borrowId.isAcceptableOrUnknown(data['borrow_id']!, _borrowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      borrowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}borrow_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int id;
  final String kind;
  final String borrowId;
  final String payload;
  final DateTime createdAt;
  const OutboxEntry({
    required this.id,
    required this.kind,
    required this.borrowId,
    required this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['borrow_id'] = Variable<String>(borrowId);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      kind: Value(kind),
      borrowId: Value(borrowId),
      payload: Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      borrowId: serializer.fromJson<String>(json['borrow_id']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'borrow_id': serializer.toJson<String>(borrowId),
      'payload': serializer.toJson<String>(payload),
      'created_at': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxEntry copyWith({
    int? id,
    String? kind,
    String? borrowId,
    String? payload,
    DateTime? createdAt,
  }) => OutboxEntry(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    borrowId: borrowId ?? this.borrowId,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxEntry copyWithCompanion(OutboxCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      borrowId: data.borrowId.present ? data.borrowId.value : this.borrowId,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('borrowId: $borrowId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, borrowId, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.borrowId == this.borrowId &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> borrowId;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.borrowId = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String borrowId,
    required String payload,
    this.createdAt = const Value.absent(),
  }) : kind = Value(kind),
       borrowId = Value(borrowId),
       payload = Value(payload);
  static Insertable<OutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? borrowId,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (borrowId != null) 'borrow_id': borrowId,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? borrowId,
    Value<String>? payload,
    Value<DateTime>? createdAt,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      borrowId: borrowId ?? this.borrowId,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (borrowId.present) {
      map['borrow_id'] = Variable<String>(borrowId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('borrowId: $borrowId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDb extends GeneratedDatabase {
  _$LocalDb(QueryExecutor e) : super(e);
  $LocalDbManager get managers => $LocalDbManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $EquipmentTable equipment = $EquipmentTable(this);
  late final $BorrowsTable borrows = $BorrowsTable(this);
  late final $BorrowItemsTable borrowItems = $BorrowItemsTable(this);
  late final $OutCacheTable outCache = $OutCacheTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    equipment,
    borrows,
    borrowItems,
    outCache,
    outbox,
  ];
}

typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      required String id,
      required String email,
      Value<String?> fullName,
      Value<String?> avatarPath,
      required String role,
      required String status,
      Value<int> rowid,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<String> id,
      Value<String> email,
      Value<String?> fullName,
      Value<String?> avatarPath,
      Value<String> role,
      Value<String> status,
      Value<int> rowid,
    });

class $$ProfilesTableFilterComposer
    extends Composer<_$LocalDb, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$LocalDb, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$LocalDb, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (ProfileRow, BaseReferences<_$LocalDb, $ProfilesTable, ProfileRow>),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$LocalDb db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> fullName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                email: email,
                fullName: fullName,
                avatarPath: avatarPath,
                role: role,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String email,
                Value<String?> fullName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                required String role,
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                email: email,
                fullName: fullName,
                avatarPath: avatarPath,
                role: role,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  BaseReferences<_$LocalDb, $ProfilesTable, ProfileRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, BaseReferences<_$LocalDb, $ProfilesTable, ProfileRow>),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$EquipmentTableCreateCompanionBuilder =
    EquipmentCompanion Function({
      required String id,
      required String name,
      Value<String?> category,
      Value<String?> photoPath,
      required String status,
      Value<int> rowid,
    });
typedef $$EquipmentTableUpdateCompanionBuilder =
    EquipmentCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> category,
      Value<String?> photoPath,
      Value<String> status,
      Value<int> rowid,
    });

class $$EquipmentTableFilterComposer
    extends Composer<_$LocalDb, $EquipmentTable> {
  $$EquipmentTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EquipmentTableOrderingComposer
    extends Composer<_$LocalDb, $EquipmentTable> {
  $$EquipmentTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EquipmentTableAnnotationComposer
    extends Composer<_$LocalDb, $EquipmentTable> {
  $$EquipmentTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$EquipmentTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $EquipmentTable,
          EquipmentRow,
          $$EquipmentTableFilterComposer,
          $$EquipmentTableOrderingComposer,
          $$EquipmentTableAnnotationComposer,
          $$EquipmentTableCreateCompanionBuilder,
          $$EquipmentTableUpdateCompanionBuilder,
          (
            EquipmentRow,
            BaseReferences<_$LocalDb, $EquipmentTable, EquipmentRow>,
          ),
          EquipmentRow,
          PrefetchHooks Function()
        > {
  $$EquipmentTableTableManager(_$LocalDb db, $EquipmentTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EquipmentTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EquipmentTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EquipmentTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EquipmentCompanion(
                id: id,
                name: name,
                category: category,
                photoPath: photoPath,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> category = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => EquipmentCompanion.insert(
                id: id,
                name: name,
                category: category,
                photoPath: photoPath,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EquipmentTable, EquipmentRow>(table),
                  BaseReferences<_$LocalDb, $EquipmentTable, EquipmentRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EquipmentTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $EquipmentTable,
      EquipmentRow,
      $$EquipmentTableFilterComposer,
      $$EquipmentTableOrderingComposer,
      $$EquipmentTableAnnotationComposer,
      $$EquipmentTableCreateCompanionBuilder,
      $$EquipmentTableUpdateCompanionBuilder,
      (EquipmentRow, BaseReferences<_$LocalDb, $EquipmentTable, EquipmentRow>),
      EquipmentRow,
      PrefetchHooks Function()
    >;
typedef $$BorrowsTableCreateCompanionBuilder =
    BorrowsCompanion Function({
      required String id,
      required String borrowerId,
      required String title,
      required DateTime requestedAt,
      required DateTime handedOverAt,
      required String handedOverBy,
      Value<String?> photoPath,
      required String status,
      Value<int> rowid,
    });
typedef $$BorrowsTableUpdateCompanionBuilder =
    BorrowsCompanion Function({
      Value<String> id,
      Value<String> borrowerId,
      Value<String> title,
      Value<DateTime> requestedAt,
      Value<DateTime> handedOverAt,
      Value<String> handedOverBy,
      Value<String?> photoPath,
      Value<String> status,
      Value<int> rowid,
    });

class $$BorrowsTableFilterComposer extends Composer<_$LocalDb, $BorrowsTable> {
  $$BorrowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get borrowerId => $composableBuilder(
    column: $table.borrowerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get handedOverAt => $composableBuilder(
    column: $table.handedOverAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get handedOverBy => $composableBuilder(
    column: $table.handedOverBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BorrowsTableOrderingComposer
    extends Composer<_$LocalDb, $BorrowsTable> {
  $$BorrowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get borrowerId => $composableBuilder(
    column: $table.borrowerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get handedOverAt => $composableBuilder(
    column: $table.handedOverAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get handedOverBy => $composableBuilder(
    column: $table.handedOverBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BorrowsTableAnnotationComposer
    extends Composer<_$LocalDb, $BorrowsTable> {
  $$BorrowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get borrowerId => $composableBuilder(
    column: $table.borrowerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get handedOverAt => $composableBuilder(
    column: $table.handedOverAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get handedOverBy => $composableBuilder(
    column: $table.handedOverBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$BorrowsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $BorrowsTable,
          Borrow,
          $$BorrowsTableFilterComposer,
          $$BorrowsTableOrderingComposer,
          $$BorrowsTableAnnotationComposer,
          $$BorrowsTableCreateCompanionBuilder,
          $$BorrowsTableUpdateCompanionBuilder,
          (Borrow, BaseReferences<_$LocalDb, $BorrowsTable, Borrow>),
          Borrow,
          PrefetchHooks Function()
        > {
  $$BorrowsTableTableManager(_$LocalDb db, $BorrowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorrowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorrowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorrowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> borrowerId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> requestedAt = const Value.absent(),
                Value<DateTime> handedOverAt = const Value.absent(),
                Value<String> handedOverBy = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BorrowsCompanion(
                id: id,
                borrowerId: borrowerId,
                title: title,
                requestedAt: requestedAt,
                handedOverAt: handedOverAt,
                handedOverBy: handedOverBy,
                photoPath: photoPath,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String borrowerId,
                required String title,
                required DateTime requestedAt,
                required DateTime handedOverAt,
                required String handedOverBy,
                Value<String?> photoPath = const Value.absent(),
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => BorrowsCompanion.insert(
                id: id,
                borrowerId: borrowerId,
                title: title,
                requestedAt: requestedAt,
                handedOverAt: handedOverAt,
                handedOverBy: handedOverBy,
                photoPath: photoPath,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorrowsTable, Borrow>(table),
                  BaseReferences<_$LocalDb, $BorrowsTable, Borrow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BorrowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $BorrowsTable,
      Borrow,
      $$BorrowsTableFilterComposer,
      $$BorrowsTableOrderingComposer,
      $$BorrowsTableAnnotationComposer,
      $$BorrowsTableCreateCompanionBuilder,
      $$BorrowsTableUpdateCompanionBuilder,
      (Borrow, BaseReferences<_$LocalDb, $BorrowsTable, Borrow>),
      Borrow,
      PrefetchHooks Function()
    >;
typedef $$BorrowItemsTableCreateCompanionBuilder =
    BorrowItemsCompanion Function({
      required String borrowId,
      required String equipmentId,
      Value<DateTime?> returnedAt,
      Value<String?> returnedTo,
      Value<String?> condition,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$BorrowItemsTableUpdateCompanionBuilder =
    BorrowItemsCompanion Function({
      Value<String> borrowId,
      Value<String> equipmentId,
      Value<DateTime?> returnedAt,
      Value<String?> returnedTo,
      Value<String?> condition,
      Value<String?> note,
      Value<int> rowid,
    });

class $$BorrowItemsTableFilterComposer
    extends Composer<_$LocalDb, $BorrowItemsTable> {
  $$BorrowItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get borrowId => $composableBuilder(
    column: $table.borrowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get returnedAt => $composableBuilder(
    column: $table.returnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get returnedTo => $composableBuilder(
    column: $table.returnedTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BorrowItemsTableOrderingComposer
    extends Composer<_$LocalDb, $BorrowItemsTable> {
  $$BorrowItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get borrowId => $composableBuilder(
    column: $table.borrowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get returnedAt => $composableBuilder(
    column: $table.returnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get returnedTo => $composableBuilder(
    column: $table.returnedTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BorrowItemsTableAnnotationComposer
    extends Composer<_$LocalDb, $BorrowItemsTable> {
  $$BorrowItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get borrowId =>
      $composableBuilder(column: $table.borrowId, builder: (column) => column);

  GeneratedColumn<String> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get returnedAt => $composableBuilder(
    column: $table.returnedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get returnedTo => $composableBuilder(
    column: $table.returnedTo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get condition =>
      $composableBuilder(column: $table.condition, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$BorrowItemsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $BorrowItemsTable,
          BorrowItem,
          $$BorrowItemsTableFilterComposer,
          $$BorrowItemsTableOrderingComposer,
          $$BorrowItemsTableAnnotationComposer,
          $$BorrowItemsTableCreateCompanionBuilder,
          $$BorrowItemsTableUpdateCompanionBuilder,
          (
            BorrowItem,
            BaseReferences<_$LocalDb, $BorrowItemsTable, BorrowItem>,
          ),
          BorrowItem,
          PrefetchHooks Function()
        > {
  $$BorrowItemsTableTableManager(_$LocalDb db, $BorrowItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorrowItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorrowItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorrowItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> borrowId = const Value.absent(),
                Value<String> equipmentId = const Value.absent(),
                Value<DateTime?> returnedAt = const Value.absent(),
                Value<String?> returnedTo = const Value.absent(),
                Value<String?> condition = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BorrowItemsCompanion(
                borrowId: borrowId,
                equipmentId: equipmentId,
                returnedAt: returnedAt,
                returnedTo: returnedTo,
                condition: condition,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String borrowId,
                required String equipmentId,
                Value<DateTime?> returnedAt = const Value.absent(),
                Value<String?> returnedTo = const Value.absent(),
                Value<String?> condition = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BorrowItemsCompanion.insert(
                borrowId: borrowId,
                equipmentId: equipmentId,
                returnedAt: returnedAt,
                returnedTo: returnedTo,
                condition: condition,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorrowItemsTable, BorrowItem>(table),
                  BaseReferences<_$LocalDb, $BorrowItemsTable, BorrowItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BorrowItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $BorrowItemsTable,
      BorrowItem,
      $$BorrowItemsTableFilterComposer,
      $$BorrowItemsTableOrderingComposer,
      $$BorrowItemsTableAnnotationComposer,
      $$BorrowItemsTableCreateCompanionBuilder,
      $$BorrowItemsTableUpdateCompanionBuilder,
      (BorrowItem, BaseReferences<_$LocalDb, $BorrowItemsTable, BorrowItem>),
      BorrowItem,
      PrefetchHooks Function()
    >;
typedef $$OutCacheTableCreateCompanionBuilder =
    OutCacheCompanion Function({required String equipmentId, Value<int> rowid});
typedef $$OutCacheTableUpdateCompanionBuilder =
    OutCacheCompanion Function({Value<String> equipmentId, Value<int> rowid});

class $$OutCacheTableFilterComposer
    extends Composer<_$LocalDb, $OutCacheTable> {
  $$OutCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutCacheTableOrderingComposer
    extends Composer<_$LocalDb, $OutCacheTable> {
  $$OutCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutCacheTableAnnotationComposer
    extends Composer<_$LocalDb, $OutCacheTable> {
  $$OutCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => column,
  );
}

class $$OutCacheTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $OutCacheTable,
          OutCacheData,
          $$OutCacheTableFilterComposer,
          $$OutCacheTableOrderingComposer,
          $$OutCacheTableAnnotationComposer,
          $$OutCacheTableCreateCompanionBuilder,
          $$OutCacheTableUpdateCompanionBuilder,
          (
            OutCacheData,
            BaseReferences<_$LocalDb, $OutCacheTable, OutCacheData>,
          ),
          OutCacheData,
          PrefetchHooks Function()
        > {
  $$OutCacheTableTableManager(_$LocalDb db, $OutCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> equipmentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutCacheCompanion(equipmentId: equipmentId, rowid: rowid),
          createCompanionCallback:
              ({
                required String equipmentId,
                Value<int> rowid = const Value.absent(),
              }) => OutCacheCompanion.insert(
                equipmentId: equipmentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutCacheTable, OutCacheData>(table),
                  BaseReferences<_$LocalDb, $OutCacheTable, OutCacheData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $OutCacheTable,
      OutCacheData,
      $$OutCacheTableFilterComposer,
      $$OutCacheTableOrderingComposer,
      $$OutCacheTableAnnotationComposer,
      $$OutCacheTableCreateCompanionBuilder,
      $$OutCacheTableUpdateCompanionBuilder,
      (OutCacheData, BaseReferences<_$LocalDb, $OutCacheTable, OutCacheData>),
      OutCacheData,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      required String kind,
      required String borrowId,
      required String payload,
      Value<DateTime> createdAt,
    });
typedef $$OutboxTableUpdateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> borrowId,
      Value<String> payload,
      Value<DateTime> createdAt,
    });

class $$OutboxTableFilterComposer extends Composer<_$LocalDb, $OutboxTable> {
  $$OutboxTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get borrowId => $composableBuilder(
    column: $table.borrowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer extends Composer<_$LocalDb, $OutboxTable> {
  $$OutboxTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get borrowId => $composableBuilder(
    column: $table.borrowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$LocalDb, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get borrowId =>
      $composableBuilder(column: $table.borrowId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $OutboxTable,
          OutboxEntry,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxEntry, BaseReferences<_$LocalDb, $OutboxTable, OutboxEntry>),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDb db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> borrowId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                kind: kind,
                borrowId: borrowId,
                payload: payload,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String borrowId,
                required String payload,
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                kind: kind,
                borrowId: borrowId,
                payload: payload,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxEntry>(table),
                  BaseReferences<_$LocalDb, $OutboxTable, OutboxEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $OutboxTable,
      OutboxEntry,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxEntry, BaseReferences<_$LocalDb, $OutboxTable, OutboxEntry>),
      OutboxEntry,
      PrefetchHooks Function()
    >;

class $LocalDbManager {
  final _$LocalDb _db;
  $LocalDbManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$EquipmentTableTableManager get equipment =>
      $$EquipmentTableTableManager(_db, _db.equipment);
  $$BorrowsTableTableManager get borrows =>
      $$BorrowsTableTableManager(_db, _db.borrows);
  $$BorrowItemsTableTableManager get borrowItems =>
      $$BorrowItemsTableTableManager(_db, _db.borrowItems);
  $$OutCacheTableTableManager get outCache =>
      $$OutCacheTableTableManager(_db, _db.outCache);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
}
