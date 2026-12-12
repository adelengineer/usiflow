// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $RolesTable extends Roles with TableInfo<$RolesTable, Role> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RolesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeleMeta = const VerificationMeta('modele');
  @override
  late final GeneratedColumn<String> modele = GeneratedColumn<String>(
    'modele',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _permissionsMeta = const VerificationMeta(
    'permissions',
  );
  @override
  late final GeneratedColumn<String> permissions = GeneratedColumn<String>(
    'permissions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _systemeMeta = const VerificationMeta(
    'systeme',
  );
  @override
  late final GeneratedColumn<bool> systeme = GeneratedColumn<bool>(
    'systeme',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("systeme" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    modele,
    permissions,
    systeme,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'role';
  @override
  VerificationContext validateIntegrity(
    Insertable<Role> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    }
    if (data.containsKey('modele')) {
      context.handle(
        _modeleMeta,
        modele.isAcceptableOrUnknown(data['modele']!, _modeleMeta),
      );
    }
    if (data.containsKey('permissions')) {
      context.handle(
        _permissionsMeta,
        permissions.isAcceptableOrUnknown(
          data['permissions']!,
          _permissionsMeta,
        ),
      );
    }
    if (data.containsKey('systeme')) {
      context.handle(
        _systemeMeta,
        systeme.isAcceptableOrUnknown(data['systeme']!, _systemeMeta),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Role map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Role(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      ),
      modele: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modele'],
      ),
      permissions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permissions'],
      )!,
      systeme: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}systeme'],
      )!,
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $RolesTable createAlias(String alias) {
    return $RolesTable(attachedDatabase, alias);
  }
}

class Role extends DataClass implements Insertable<Role> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;

  /// Nom libre ; null = nom traduit du modèle (ex. « Responsable » / « المسؤول »).
  final String? nom;

  /// Code du modèle de base (`ModeleRole`), null pour un rôle personnalisé.
  final String? modele;

  /// Permissions en JSON (voir `Permissions.toJson`).
  final String permissions;

  /// Rôle système (Responsable) : ses droits ne peuvent pas être réduits.
  final bool systeme;
  final bool actif;
  const Role({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    this.nom,
    this.modele,
    required this.permissions,
    required this.systeme,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    if (!nullToAbsent || nom != null) {
      map['nom'] = Variable<String>(nom);
    }
    if (!nullToAbsent || modele != null) {
      map['modele'] = Variable<String>(modele);
    }
    map['permissions'] = Variable<String>(permissions);
    map['systeme'] = Variable<bool>(systeme);
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  RolesCompanion toCompanion(bool nullToAbsent) {
    return RolesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      nom: nom == null && nullToAbsent ? const Value.absent() : Value(nom),
      modele: modele == null && nullToAbsent
          ? const Value.absent()
          : Value(modele),
      permissions: Value(permissions),
      systeme: Value(systeme),
      actif: Value(actif),
    );
  }

  factory Role.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Role(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      nom: serializer.fromJson<String?>(json['nom']),
      modele: serializer.fromJson<String?>(json['modele']),
      permissions: serializer.fromJson<String>(json['permissions']),
      systeme: serializer.fromJson<bool>(json['systeme']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'nom': serializer.toJson<String?>(nom),
      'modele': serializer.toJson<String?>(modele),
      'permissions': serializer.toJson<String>(permissions),
      'systeme': serializer.toJson<bool>(systeme),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  Role copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    Value<String?> nom = const Value.absent(),
    Value<String?> modele = const Value.absent(),
    String? permissions,
    bool? systeme,
    bool? actif,
  }) => Role(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    nom: nom.present ? nom.value : this.nom,
    modele: modele.present ? modele.value : this.modele,
    permissions: permissions ?? this.permissions,
    systeme: systeme ?? this.systeme,
    actif: actif ?? this.actif,
  );
  Role copyWithCompanion(RolesCompanion data) {
    return Role(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      nom: data.nom.present ? data.nom.value : this.nom,
      modele: data.modele.present ? data.modele.value : this.modele,
      permissions: data.permissions.present
          ? data.permissions.value
          : this.permissions,
      systeme: data.systeme.present ? data.systeme.value : this.systeme,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Role(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('modele: $modele, ')
          ..write('permissions: $permissions, ')
          ..write('systeme: $systeme, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    modele,
    permissions,
    systeme,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Role &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.nom == this.nom &&
          other.modele == this.modele &&
          other.permissions == this.permissions &&
          other.systeme == this.systeme &&
          other.actif == this.actif);
}

class RolesCompanion extends UpdateCompanion<Role> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String?> nom;
  final Value<String?> modele;
  final Value<String> permissions;
  final Value<bool> systeme;
  final Value<bool> actif;
  final Value<int> rowid;
  const RolesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.nom = const Value.absent(),
    this.modele = const Value.absent(),
    this.permissions = const Value.absent(),
    this.systeme = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RolesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.nom = const Value.absent(),
    this.modele = const Value.absent(),
    this.permissions = const Value.absent(),
    this.systeme = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<Role> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? nom,
    Expression<String>? modele,
    Expression<String>? permissions,
    Expression<bool>? systeme,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (nom != null) 'nom': nom,
      if (modele != null) 'modele': modele,
      if (permissions != null) 'permissions': permissions,
      if (systeme != null) 'systeme': systeme,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RolesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String?>? nom,
    Value<String?>? modele,
    Value<String>? permissions,
    Value<bool>? systeme,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return RolesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      nom: nom ?? this.nom,
      modele: modele ?? this.modele,
      permissions: permissions ?? this.permissions,
      systeme: systeme ?? this.systeme,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (modele.present) {
      map['modele'] = Variable<String>(modele.value);
    }
    if (permissions.present) {
      map['permissions'] = Variable<String>(permissions.value);
    }
    if (systeme.present) {
      map['systeme'] = Variable<bool>(systeme.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RolesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('modele: $modele, ')
          ..write('permissions: $permissions, ')
          ..write('systeme: $systeme, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UtilisateursTable extends Utilisateurs
    with TableInfo<$UtilisateursTable, Utilisateur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UtilisateursTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identifiantMeta = const VerificationMeta(
    'identifiant',
  );
  @override
  late final GeneratedColumn<String> identifiant = GeneratedColumn<String>(
    'identifiant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motDePasseHashMeta = const VerificationMeta(
    'motDePasseHash',
  );
  @override
  late final GeneratedColumn<String> motDePasseHash = GeneratedColumn<String>(
    'mot_de_passe_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fonctionMeta = const VerificationMeta(
    'fonction',
  );
  @override
  late final GeneratedColumn<String> fonction = GeneratedColumn<String>(
    'fonction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _langueMeta = const VerificationMeta('langue');
  @override
  late final GeneratedColumn<String> langue = GeneratedColumn<String>(
    'langue',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fr'),
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fichePapierDefautMeta = const VerificationMeta(
    'fichePapierDefaut',
  );
  @override
  late final GeneratedColumn<bool> fichePapierDefaut = GeneratedColumn<bool>(
    'fiche_papier_defaut',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fiche_papier_defaut" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _echecsConnexionMeta = const VerificationMeta(
    'echecsConnexion',
  );
  @override
  late final GeneratedColumn<int> echecsConnexion = GeneratedColumn<int>(
    'echecs_connexion',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _verrouilleJusquaMeta = const VerificationMeta(
    'verrouilleJusqua',
  );
  @override
  late final GeneratedColumn<DateTime> verrouilleJusqua =
      GeneratedColumn<DateTime>(
        'verrouille_jusqua',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _derniereConnexionMeta = const VerificationMeta(
    'derniereConnexion',
  );
  @override
  late final GeneratedColumn<DateTime> derniereConnexion =
      GeneratedColumn<DateTime>(
        'derniere_connexion',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    identifiant,
    pinHash,
    motDePasseHash,
    fonction,
    langue,
    photo,
    fichePapierDefaut,
    actif,
    echecsConnexion,
    verrouilleJusqua,
    derniereConnexion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'utilisateur';
  @override
  VerificationContext validateIntegrity(
    Insertable<Utilisateur> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('identifiant')) {
      context.handle(
        _identifiantMeta,
        identifiant.isAcceptableOrUnknown(
          data['identifiant']!,
          _identifiantMeta,
        ),
      );
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    }
    if (data.containsKey('mot_de_passe_hash')) {
      context.handle(
        _motDePasseHashMeta,
        motDePasseHash.isAcceptableOrUnknown(
          data['mot_de_passe_hash']!,
          _motDePasseHashMeta,
        ),
      );
    }
    if (data.containsKey('fonction')) {
      context.handle(
        _fonctionMeta,
        fonction.isAcceptableOrUnknown(data['fonction']!, _fonctionMeta),
      );
    }
    if (data.containsKey('langue')) {
      context.handle(
        _langueMeta,
        langue.isAcceptableOrUnknown(data['langue']!, _langueMeta),
      );
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('fiche_papier_defaut')) {
      context.handle(
        _fichePapierDefautMeta,
        fichePapierDefaut.isAcceptableOrUnknown(
          data['fiche_papier_defaut']!,
          _fichePapierDefautMeta,
        ),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    if (data.containsKey('echecs_connexion')) {
      context.handle(
        _echecsConnexionMeta,
        echecsConnexion.isAcceptableOrUnknown(
          data['echecs_connexion']!,
          _echecsConnexionMeta,
        ),
      );
    }
    if (data.containsKey('verrouille_jusqua')) {
      context.handle(
        _verrouilleJusquaMeta,
        verrouilleJusqua.isAcceptableOrUnknown(
          data['verrouille_jusqua']!,
          _verrouilleJusquaMeta,
        ),
      );
    }
    if (data.containsKey('derniere_connexion')) {
      context.handle(
        _derniereConnexionMeta,
        derniereConnexion.isAcceptableOrUnknown(
          data['derniere_connexion']!,
          _derniereConnexionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Utilisateur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Utilisateur(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      identifiant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identifiant'],
      ),
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      ),
      motDePasseHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mot_de_passe_hash'],
      ),
      fonction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fonction'],
      ),
      langue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}langue'],
      )!,
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      ),
      fichePapierDefaut: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fiche_papier_defaut'],
      )!,
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
      echecsConnexion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}echecs_connexion'],
      )!,
      verrouilleJusqua: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verrouille_jusqua'],
      ),
      derniereConnexion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}derniere_connexion'],
      ),
    );
  }

  @override
  $UtilisateursTable createAlias(String alias) {
    return $UtilisateursTable(attachedDatabase, alias);
  }
}

class Utilisateur extends DataClass implements Insertable<Utilisateur> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String nom;

  /// Identifiant de connexion PC (unique, insensible à la casse : stocké en minuscules).
  final String? identifiant;
  final String? pinHash;
  final String? motDePasseHash;

  /// Fonction affichée, texte libre (les droits viennent des rôles).
  final String? fonction;

  /// Langue de l'interface choisie par l'utilisateur : fr, ar ou en.
  final String langue;
  final String? photo;

  /// Ouvre automatiquement l'impression de la fiche suiveuse à l'affectation.
  final bool fichePapierDefaut;
  final bool actif;
  final int echecsConnexion;
  final DateTime? verrouilleJusqua;
  final DateTime? derniereConnexion;
  const Utilisateur({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.nom,
    this.identifiant,
    this.pinHash,
    this.motDePasseHash,
    this.fonction,
    required this.langue,
    this.photo,
    required this.fichePapierDefaut,
    required this.actif,
    required this.echecsConnexion,
    this.verrouilleJusqua,
    this.derniereConnexion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || identifiant != null) {
      map['identifiant'] = Variable<String>(identifiant);
    }
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    if (!nullToAbsent || motDePasseHash != null) {
      map['mot_de_passe_hash'] = Variable<String>(motDePasseHash);
    }
    if (!nullToAbsent || fonction != null) {
      map['fonction'] = Variable<String>(fonction);
    }
    map['langue'] = Variable<String>(langue);
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<String>(photo);
    }
    map['fiche_papier_defaut'] = Variable<bool>(fichePapierDefaut);
    map['actif'] = Variable<bool>(actif);
    map['echecs_connexion'] = Variable<int>(echecsConnexion);
    if (!nullToAbsent || verrouilleJusqua != null) {
      map['verrouille_jusqua'] = Variable<DateTime>(verrouilleJusqua);
    }
    if (!nullToAbsent || derniereConnexion != null) {
      map['derniere_connexion'] = Variable<DateTime>(derniereConnexion);
    }
    return map;
  }

  UtilisateursCompanion toCompanion(bool nullToAbsent) {
    return UtilisateursCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      nom: Value(nom),
      identifiant: identifiant == null && nullToAbsent
          ? const Value.absent()
          : Value(identifiant),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      motDePasseHash: motDePasseHash == null && nullToAbsent
          ? const Value.absent()
          : Value(motDePasseHash),
      fonction: fonction == null && nullToAbsent
          ? const Value.absent()
          : Value(fonction),
      langue: Value(langue),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
      fichePapierDefaut: Value(fichePapierDefaut),
      actif: Value(actif),
      echecsConnexion: Value(echecsConnexion),
      verrouilleJusqua: verrouilleJusqua == null && nullToAbsent
          ? const Value.absent()
          : Value(verrouilleJusqua),
      derniereConnexion: derniereConnexion == null && nullToAbsent
          ? const Value.absent()
          : Value(derniereConnexion),
    );
  }

  factory Utilisateur.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Utilisateur(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      nom: serializer.fromJson<String>(json['nom']),
      identifiant: serializer.fromJson<String?>(json['identifiant']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      motDePasseHash: serializer.fromJson<String?>(json['motDePasseHash']),
      fonction: serializer.fromJson<String?>(json['fonction']),
      langue: serializer.fromJson<String>(json['langue']),
      photo: serializer.fromJson<String?>(json['photo']),
      fichePapierDefaut: serializer.fromJson<bool>(json['fichePapierDefaut']),
      actif: serializer.fromJson<bool>(json['actif']),
      echecsConnexion: serializer.fromJson<int>(json['echecsConnexion']),
      verrouilleJusqua: serializer.fromJson<DateTime?>(
        json['verrouilleJusqua'],
      ),
      derniereConnexion: serializer.fromJson<DateTime?>(
        json['derniereConnexion'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'nom': serializer.toJson<String>(nom),
      'identifiant': serializer.toJson<String?>(identifiant),
      'pinHash': serializer.toJson<String?>(pinHash),
      'motDePasseHash': serializer.toJson<String?>(motDePasseHash),
      'fonction': serializer.toJson<String?>(fonction),
      'langue': serializer.toJson<String>(langue),
      'photo': serializer.toJson<String?>(photo),
      'fichePapierDefaut': serializer.toJson<bool>(fichePapierDefaut),
      'actif': serializer.toJson<bool>(actif),
      'echecsConnexion': serializer.toJson<int>(echecsConnexion),
      'verrouilleJusqua': serializer.toJson<DateTime?>(verrouilleJusqua),
      'derniereConnexion': serializer.toJson<DateTime?>(derniereConnexion),
    };
  }

  Utilisateur copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? nom,
    Value<String?> identifiant = const Value.absent(),
    Value<String?> pinHash = const Value.absent(),
    Value<String?> motDePasseHash = const Value.absent(),
    Value<String?> fonction = const Value.absent(),
    String? langue,
    Value<String?> photo = const Value.absent(),
    bool? fichePapierDefaut,
    bool? actif,
    int? echecsConnexion,
    Value<DateTime?> verrouilleJusqua = const Value.absent(),
    Value<DateTime?> derniereConnexion = const Value.absent(),
  }) => Utilisateur(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    nom: nom ?? this.nom,
    identifiant: identifiant.present ? identifiant.value : this.identifiant,
    pinHash: pinHash.present ? pinHash.value : this.pinHash,
    motDePasseHash: motDePasseHash.present
        ? motDePasseHash.value
        : this.motDePasseHash,
    fonction: fonction.present ? fonction.value : this.fonction,
    langue: langue ?? this.langue,
    photo: photo.present ? photo.value : this.photo,
    fichePapierDefaut: fichePapierDefaut ?? this.fichePapierDefaut,
    actif: actif ?? this.actif,
    echecsConnexion: echecsConnexion ?? this.echecsConnexion,
    verrouilleJusqua: verrouilleJusqua.present
        ? verrouilleJusqua.value
        : this.verrouilleJusqua,
    derniereConnexion: derniereConnexion.present
        ? derniereConnexion.value
        : this.derniereConnexion,
  );
  Utilisateur copyWithCompanion(UtilisateursCompanion data) {
    return Utilisateur(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      nom: data.nom.present ? data.nom.value : this.nom,
      identifiant: data.identifiant.present
          ? data.identifiant.value
          : this.identifiant,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      motDePasseHash: data.motDePasseHash.present
          ? data.motDePasseHash.value
          : this.motDePasseHash,
      fonction: data.fonction.present ? data.fonction.value : this.fonction,
      langue: data.langue.present ? data.langue.value : this.langue,
      photo: data.photo.present ? data.photo.value : this.photo,
      fichePapierDefaut: data.fichePapierDefaut.present
          ? data.fichePapierDefaut.value
          : this.fichePapierDefaut,
      actif: data.actif.present ? data.actif.value : this.actif,
      echecsConnexion: data.echecsConnexion.present
          ? data.echecsConnexion.value
          : this.echecsConnexion,
      verrouilleJusqua: data.verrouilleJusqua.present
          ? data.verrouilleJusqua.value
          : this.verrouilleJusqua,
      derniereConnexion: data.derniereConnexion.present
          ? data.derniereConnexion.value
          : this.derniereConnexion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Utilisateur(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('identifiant: $identifiant, ')
          ..write('pinHash: $pinHash, ')
          ..write('motDePasseHash: $motDePasseHash, ')
          ..write('fonction: $fonction, ')
          ..write('langue: $langue, ')
          ..write('photo: $photo, ')
          ..write('fichePapierDefaut: $fichePapierDefaut, ')
          ..write('actif: $actif, ')
          ..write('echecsConnexion: $echecsConnexion, ')
          ..write('verrouilleJusqua: $verrouilleJusqua, ')
          ..write('derniereConnexion: $derniereConnexion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    identifiant,
    pinHash,
    motDePasseHash,
    fonction,
    langue,
    photo,
    fichePapierDefaut,
    actif,
    echecsConnexion,
    verrouilleJusqua,
    derniereConnexion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Utilisateur &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.nom == this.nom &&
          other.identifiant == this.identifiant &&
          other.pinHash == this.pinHash &&
          other.motDePasseHash == this.motDePasseHash &&
          other.fonction == this.fonction &&
          other.langue == this.langue &&
          other.photo == this.photo &&
          other.fichePapierDefaut == this.fichePapierDefaut &&
          other.actif == this.actif &&
          other.echecsConnexion == this.echecsConnexion &&
          other.verrouilleJusqua == this.verrouilleJusqua &&
          other.derniereConnexion == this.derniereConnexion);
}

class UtilisateursCompanion extends UpdateCompanion<Utilisateur> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> nom;
  final Value<String?> identifiant;
  final Value<String?> pinHash;
  final Value<String?> motDePasseHash;
  final Value<String?> fonction;
  final Value<String> langue;
  final Value<String?> photo;
  final Value<bool> fichePapierDefaut;
  final Value<bool> actif;
  final Value<int> echecsConnexion;
  final Value<DateTime?> verrouilleJusqua;
  final Value<DateTime?> derniereConnexion;
  final Value<int> rowid;
  const UtilisateursCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.nom = const Value.absent(),
    this.identifiant = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.motDePasseHash = const Value.absent(),
    this.fonction = const Value.absent(),
    this.langue = const Value.absent(),
    this.photo = const Value.absent(),
    this.fichePapierDefaut = const Value.absent(),
    this.actif = const Value.absent(),
    this.echecsConnexion = const Value.absent(),
    this.verrouilleJusqua = const Value.absent(),
    this.derniereConnexion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UtilisateursCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String nom,
    this.identifiant = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.motDePasseHash = const Value.absent(),
    this.fonction = const Value.absent(),
    this.langue = const Value.absent(),
    this.photo = const Value.absent(),
    this.fichePapierDefaut = const Value.absent(),
    this.actif = const Value.absent(),
    this.echecsConnexion = const Value.absent(),
    this.verrouilleJusqua = const Value.absent(),
    this.derniereConnexion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Utilisateur> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? nom,
    Expression<String>? identifiant,
    Expression<String>? pinHash,
    Expression<String>? motDePasseHash,
    Expression<String>? fonction,
    Expression<String>? langue,
    Expression<String>? photo,
    Expression<bool>? fichePapierDefaut,
    Expression<bool>? actif,
    Expression<int>? echecsConnexion,
    Expression<DateTime>? verrouilleJusqua,
    Expression<DateTime>? derniereConnexion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (nom != null) 'nom': nom,
      if (identifiant != null) 'identifiant': identifiant,
      if (pinHash != null) 'pin_hash': pinHash,
      if (motDePasseHash != null) 'mot_de_passe_hash': motDePasseHash,
      if (fonction != null) 'fonction': fonction,
      if (langue != null) 'langue': langue,
      if (photo != null) 'photo': photo,
      if (fichePapierDefaut != null) 'fiche_papier_defaut': fichePapierDefaut,
      if (actif != null) 'actif': actif,
      if (echecsConnexion != null) 'echecs_connexion': echecsConnexion,
      if (verrouilleJusqua != null) 'verrouille_jusqua': verrouilleJusqua,
      if (derniereConnexion != null) 'derniere_connexion': derniereConnexion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UtilisateursCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? nom,
    Value<String?>? identifiant,
    Value<String?>? pinHash,
    Value<String?>? motDePasseHash,
    Value<String?>? fonction,
    Value<String>? langue,
    Value<String?>? photo,
    Value<bool>? fichePapierDefaut,
    Value<bool>? actif,
    Value<int>? echecsConnexion,
    Value<DateTime?>? verrouilleJusqua,
    Value<DateTime?>? derniereConnexion,
    Value<int>? rowid,
  }) {
    return UtilisateursCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      nom: nom ?? this.nom,
      identifiant: identifiant ?? this.identifiant,
      pinHash: pinHash ?? this.pinHash,
      motDePasseHash: motDePasseHash ?? this.motDePasseHash,
      fonction: fonction ?? this.fonction,
      langue: langue ?? this.langue,
      photo: photo ?? this.photo,
      fichePapierDefaut: fichePapierDefaut ?? this.fichePapierDefaut,
      actif: actif ?? this.actif,
      echecsConnexion: echecsConnexion ?? this.echecsConnexion,
      verrouilleJusqua: verrouilleJusqua ?? this.verrouilleJusqua,
      derniereConnexion: derniereConnexion ?? this.derniereConnexion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (identifiant.present) {
      map['identifiant'] = Variable<String>(identifiant.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (motDePasseHash.present) {
      map['mot_de_passe_hash'] = Variable<String>(motDePasseHash.value);
    }
    if (fonction.present) {
      map['fonction'] = Variable<String>(fonction.value);
    }
    if (langue.present) {
      map['langue'] = Variable<String>(langue.value);
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (fichePapierDefaut.present) {
      map['fiche_papier_defaut'] = Variable<bool>(fichePapierDefaut.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (echecsConnexion.present) {
      map['echecs_connexion'] = Variable<int>(echecsConnexion.value);
    }
    if (verrouilleJusqua.present) {
      map['verrouille_jusqua'] = Variable<DateTime>(verrouilleJusqua.value);
    }
    if (derniereConnexion.present) {
      map['derniere_connexion'] = Variable<DateTime>(derniereConnexion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UtilisateursCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('identifiant: $identifiant, ')
          ..write('pinHash: $pinHash, ')
          ..write('motDePasseHash: $motDePasseHash, ')
          ..write('fonction: $fonction, ')
          ..write('langue: $langue, ')
          ..write('photo: $photo, ')
          ..write('fichePapierDefaut: $fichePapierDefaut, ')
          ..write('actif: $actif, ')
          ..write('echecsConnexion: $echecsConnexion, ')
          ..write('verrouilleJusqua: $verrouilleJusqua, ')
          ..write('derniereConnexion: $derniereConnexion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UtilisateurRolesTable extends UtilisateurRoles
    with TableInfo<$UtilisateurRolesTable, UtilisateurRole> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UtilisateurRolesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _roleIdMeta = const VerificationMeta('roleId');
  @override
  late final GeneratedColumn<String> roleId = GeneratedColumn<String>(
    'role_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES role (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    utilisateurId,
    roleId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'utilisateur_role';
  @override
  VerificationContext validateIntegrity(
    Insertable<UtilisateurRole> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utilisateurIdMeta);
    }
    if (data.containsKey('role_id')) {
      context.handle(
        _roleIdMeta,
        roleId.isAcceptableOrUnknown(data['role_id']!, _roleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roleIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {utilisateurId, roleId},
  ];
  @override
  UtilisateurRole map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UtilisateurRole(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      )!,
      roleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_id'],
      )!,
    );
  }

  @override
  $UtilisateurRolesTable createAlias(String alias) {
    return $UtilisateurRolesTable(attachedDatabase, alias);
  }
}

class UtilisateurRole extends DataClass implements Insertable<UtilisateurRole> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String utilisateurId;
  final String roleId;
  const UtilisateurRole({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.utilisateurId,
    required this.roleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['utilisateur_id'] = Variable<String>(utilisateurId);
    map['role_id'] = Variable<String>(roleId);
    return map;
  }

  UtilisateurRolesCompanion toCompanion(bool nullToAbsent) {
    return UtilisateurRolesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      utilisateurId: Value(utilisateurId),
      roleId: Value(roleId),
    );
  }

  factory UtilisateurRole.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UtilisateurRole(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      utilisateurId: serializer.fromJson<String>(json['utilisateurId']),
      roleId: serializer.fromJson<String>(json['roleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'utilisateurId': serializer.toJson<String>(utilisateurId),
      'roleId': serializer.toJson<String>(roleId),
    };
  }

  UtilisateurRole copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? utilisateurId,
    String? roleId,
  }) => UtilisateurRole(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    utilisateurId: utilisateurId ?? this.utilisateurId,
    roleId: roleId ?? this.roleId,
  );
  UtilisateurRole copyWithCompanion(UtilisateurRolesCompanion data) {
    return UtilisateurRole(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      roleId: data.roleId.present ? data.roleId.value : this.roleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UtilisateurRole(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('roleId: $roleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    utilisateurId,
    roleId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UtilisateurRole &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.utilisateurId == this.utilisateurId &&
          other.roleId == this.roleId);
}

class UtilisateurRolesCompanion extends UpdateCompanion<UtilisateurRole> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> utilisateurId;
  final Value<String> roleId;
  final Value<int> rowid;
  const UtilisateurRolesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.roleId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UtilisateurRolesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String utilisateurId,
    required String roleId,
    this.rowid = const Value.absent(),
  }) : utilisateurId = Value(utilisateurId),
       roleId = Value(roleId);
  static Insertable<UtilisateurRole> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? utilisateurId,
    Expression<String>? roleId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (roleId != null) 'role_id': roleId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UtilisateurRolesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? utilisateurId,
    Value<String>? roleId,
    Value<int>? rowid,
  }) {
    return UtilisateurRolesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      roleId: roleId ?? this.roleId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (roleId.present) {
      map['role_id'] = Variable<String>(roleId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UtilisateurRolesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('roleId: $roleId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MachinesTable extends Machines with TableInfo<$MachinesTable, Machine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MachinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandeNumMeta = const VerificationMeta(
    'commandeNum',
  );
  @override
  late final GeneratedColumn<String> commandeNum = GeneratedColumn<String>(
    'commande_num',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tauxHoraireMeta = const VerificationMeta(
    'tauxHoraire',
  );
  @override
  late final GeneratedColumn<double> tauxHoraire = GeneratedColumn<double>(
    'taux_horaire',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    type,
    commandeNum,
    tauxHoraire,
    statut,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'machine';
  @override
  VerificationContext validateIntegrity(
    Insertable<Machine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('commande_num')) {
      context.handle(
        _commandeNumMeta,
        commandeNum.isAcceptableOrUnknown(
          data['commande_num']!,
          _commandeNumMeta,
        ),
      );
    }
    if (data.containsKey('taux_horaire')) {
      context.handle(
        _tauxHoraireMeta,
        tauxHoraire.isAcceptableOrUnknown(
          data['taux_horaire']!,
          _tauxHoraireMeta,
        ),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Machine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Machine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      commandeNum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}commande_num'],
      ),
      tauxHoraire: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}taux_horaire'],
      ),
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $MachinesTable createAlias(String alias) {
    return $MachinesTable(attachedDatabase, alias);
  }
}

class Machine extends DataClass implements Insertable<Machine> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String nom;

  /// Type libre défini par l'atelier (tour, fraiseuse, …).
  final String type;

  /// Commande numérique (Fanuc, …) ou null = conventionnelle.
  final String? commandeNum;

  /// Taux horaire en DA/h ; aucune valeur par défaut (saisi par l'atelier).
  final double? tauxHoraire;

  /// `active` ou `en_panne` (une machine en panne refuse les affectations).
  final String statut;
  final bool actif;
  const Machine({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.nom,
    required this.type,
    this.commandeNum,
    this.tauxHoraire,
    required this.statut,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['nom'] = Variable<String>(nom);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || commandeNum != null) {
      map['commande_num'] = Variable<String>(commandeNum);
    }
    if (!nullToAbsent || tauxHoraire != null) {
      map['taux_horaire'] = Variable<double>(tauxHoraire);
    }
    map['statut'] = Variable<String>(statut);
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  MachinesCompanion toCompanion(bool nullToAbsent) {
    return MachinesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      nom: Value(nom),
      type: Value(type),
      commandeNum: commandeNum == null && nullToAbsent
          ? const Value.absent()
          : Value(commandeNum),
      tauxHoraire: tauxHoraire == null && nullToAbsent
          ? const Value.absent()
          : Value(tauxHoraire),
      statut: Value(statut),
      actif: Value(actif),
    );
  }

  factory Machine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Machine(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      nom: serializer.fromJson<String>(json['nom']),
      type: serializer.fromJson<String>(json['type']),
      commandeNum: serializer.fromJson<String?>(json['commandeNum']),
      tauxHoraire: serializer.fromJson<double?>(json['tauxHoraire']),
      statut: serializer.fromJson<String>(json['statut']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'nom': serializer.toJson<String>(nom),
      'type': serializer.toJson<String>(type),
      'commandeNum': serializer.toJson<String?>(commandeNum),
      'tauxHoraire': serializer.toJson<double?>(tauxHoraire),
      'statut': serializer.toJson<String>(statut),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  Machine copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? nom,
    String? type,
    Value<String?> commandeNum = const Value.absent(),
    Value<double?> tauxHoraire = const Value.absent(),
    String? statut,
    bool? actif,
  }) => Machine(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    nom: nom ?? this.nom,
    type: type ?? this.type,
    commandeNum: commandeNum.present ? commandeNum.value : this.commandeNum,
    tauxHoraire: tauxHoraire.present ? tauxHoraire.value : this.tauxHoraire,
    statut: statut ?? this.statut,
    actif: actif ?? this.actif,
  );
  Machine copyWithCompanion(MachinesCompanion data) {
    return Machine(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      nom: data.nom.present ? data.nom.value : this.nom,
      type: data.type.present ? data.type.value : this.type,
      commandeNum: data.commandeNum.present
          ? data.commandeNum.value
          : this.commandeNum,
      tauxHoraire: data.tauxHoraire.present
          ? data.tauxHoraire.value
          : this.tauxHoraire,
      statut: data.statut.present ? data.statut.value : this.statut,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Machine(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('type: $type, ')
          ..write('commandeNum: $commandeNum, ')
          ..write('tauxHoraire: $tauxHoraire, ')
          ..write('statut: $statut, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    type,
    commandeNum,
    tauxHoraire,
    statut,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Machine &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.nom == this.nom &&
          other.type == this.type &&
          other.commandeNum == this.commandeNum &&
          other.tauxHoraire == this.tauxHoraire &&
          other.statut == this.statut &&
          other.actif == this.actif);
}

class MachinesCompanion extends UpdateCompanion<Machine> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> nom;
  final Value<String> type;
  final Value<String?> commandeNum;
  final Value<double?> tauxHoraire;
  final Value<String> statut;
  final Value<bool> actif;
  final Value<int> rowid;
  const MachinesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.nom = const Value.absent(),
    this.type = const Value.absent(),
    this.commandeNum = const Value.absent(),
    this.tauxHoraire = const Value.absent(),
    this.statut = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MachinesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String nom,
    required String type,
    this.commandeNum = const Value.absent(),
    this.tauxHoraire = const Value.absent(),
    this.statut = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nom = Value(nom),
       type = Value(type);
  static Insertable<Machine> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? nom,
    Expression<String>? type,
    Expression<String>? commandeNum,
    Expression<double>? tauxHoraire,
    Expression<String>? statut,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (nom != null) 'nom': nom,
      if (type != null) 'type': type,
      if (commandeNum != null) 'commande_num': commandeNum,
      if (tauxHoraire != null) 'taux_horaire': tauxHoraire,
      if (statut != null) 'statut': statut,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MachinesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? nom,
    Value<String>? type,
    Value<String?>? commandeNum,
    Value<double?>? tauxHoraire,
    Value<String>? statut,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return MachinesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      nom: nom ?? this.nom,
      type: type ?? this.type,
      commandeNum: commandeNum ?? this.commandeNum,
      tauxHoraire: tauxHoraire ?? this.tauxHoraire,
      statut: statut ?? this.statut,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (commandeNum.present) {
      map['commande_num'] = Variable<String>(commandeNum.value);
    }
    if (tauxHoraire.present) {
      map['taux_horaire'] = Variable<double>(tauxHoraire.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MachinesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('type: $type, ')
          ..write('commandeNum: $commandeNum, ')
          ..write('tauxHoraire: $tauxHoraire, ')
          ..write('statut: $statut, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UtilisateurMachinesTable extends UtilisateurMachines
    with TableInfo<$UtilisateurMachinesTable, UtilisateurMachine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UtilisateurMachinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _machineIdMeta = const VerificationMeta(
    'machineId',
  );
  @override
  late final GeneratedColumn<String> machineId = GeneratedColumn<String>(
    'machine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES machine (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    utilisateurId,
    machineId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'utilisateur_machine';
  @override
  VerificationContext validateIntegrity(
    Insertable<UtilisateurMachine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utilisateurIdMeta);
    }
    if (data.containsKey('machine_id')) {
      context.handle(
        _machineIdMeta,
        machineId.isAcceptableOrUnknown(data['machine_id']!, _machineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_machineIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {utilisateurId, machineId},
  ];
  @override
  UtilisateurMachine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UtilisateurMachine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      )!,
      machineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}machine_id'],
      )!,
    );
  }

  @override
  $UtilisateurMachinesTable createAlias(String alias) {
    return $UtilisateurMachinesTable(attachedDatabase, alias);
  }
}

class UtilisateurMachine extends DataClass
    implements Insertable<UtilisateurMachine> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String utilisateurId;
  final String machineId;
  const UtilisateurMachine({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.utilisateurId,
    required this.machineId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['utilisateur_id'] = Variable<String>(utilisateurId);
    map['machine_id'] = Variable<String>(machineId);
    return map;
  }

  UtilisateurMachinesCompanion toCompanion(bool nullToAbsent) {
    return UtilisateurMachinesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      utilisateurId: Value(utilisateurId),
      machineId: Value(machineId),
    );
  }

  factory UtilisateurMachine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UtilisateurMachine(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      utilisateurId: serializer.fromJson<String>(json['utilisateurId']),
      machineId: serializer.fromJson<String>(json['machineId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'utilisateurId': serializer.toJson<String>(utilisateurId),
      'machineId': serializer.toJson<String>(machineId),
    };
  }

  UtilisateurMachine copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? utilisateurId,
    String? machineId,
  }) => UtilisateurMachine(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    utilisateurId: utilisateurId ?? this.utilisateurId,
    machineId: machineId ?? this.machineId,
  );
  UtilisateurMachine copyWithCompanion(UtilisateurMachinesCompanion data) {
    return UtilisateurMachine(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      machineId: data.machineId.present ? data.machineId.value : this.machineId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UtilisateurMachine(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('machineId: $machineId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    utilisateurId,
    machineId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UtilisateurMachine &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.utilisateurId == this.utilisateurId &&
          other.machineId == this.machineId);
}

class UtilisateurMachinesCompanion extends UpdateCompanion<UtilisateurMachine> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> utilisateurId;
  final Value<String> machineId;
  final Value<int> rowid;
  const UtilisateurMachinesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.machineId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UtilisateurMachinesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String utilisateurId,
    required String machineId,
    this.rowid = const Value.absent(),
  }) : utilisateurId = Value(utilisateurId),
       machineId = Value(machineId);
  static Insertable<UtilisateurMachine> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? utilisateurId,
    Expression<String>? machineId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (machineId != null) 'machine_id': machineId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UtilisateurMachinesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? utilisateurId,
    Value<String>? machineId,
    Value<int>? rowid,
  }) {
    return UtilisateurMachinesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      machineId: machineId ?? this.machineId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (machineId.present) {
      map['machine_id'] = Variable<String>(machineId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UtilisateurMachinesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('machineId: $machineId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClientsTable extends Clients with TableInfo<$ClientsTable, Client> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _societeMeta = const VerificationMeta(
    'societe',
  );
  @override
  late final GeneratedColumn<String> societe = GeneratedColumn<String>(
    'societe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _societeNormaliseeMeta = const VerificationMeta(
    'societeNormalisee',
  );
  @override
  late final GeneratedColumn<String> societeNormalisee =
      GeneratedColumn<String>(
        'societe_normalisee',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nifMeta = const VerificationMeta('nif');
  @override
  late final GeneratedColumn<String> nif = GeneratedColumn<String>(
    'nif',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rcMeta = const VerificationMeta('rc');
  @override
  late final GeneratedColumn<String> rc = GeneratedColumn<String>(
    'rc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nisMeta = const VerificationMeta('nis');
  @override
  late final GeneratedColumn<String> nis = GeneratedColumn<String>(
    'nis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _articleImpositionMeta = const VerificationMeta(
    'articleImposition',
  );
  @override
  late final GeneratedColumn<String> articleImposition =
      GeneratedColumn<String>(
        'article_imposition',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _margePctMeta = const VerificationMeta(
    'margePct',
  );
  @override
  late final GeneratedColumn<double> margePct = GeneratedColumn<double>(
    'marge_pct',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fusionneDansMeta = const VerificationMeta(
    'fusionneDans',
  );
  @override
  late final GeneratedColumn<String> fusionneDans = GeneratedColumn<String>(
    'fusionne_dans',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    societe,
    societeNormalisee,
    telephone,
    adresse,
    nif,
    rc,
    nis,
    articleImposition,
    margePct,
    fusionneDans,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'client';
  @override
  VerificationContext validateIntegrity(
    Insertable<Client> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('societe')) {
      context.handle(
        _societeMeta,
        societe.isAcceptableOrUnknown(data['societe']!, _societeMeta),
      );
    } else if (isInserting) {
      context.missing(_societeMeta);
    }
    if (data.containsKey('societe_normalisee')) {
      context.handle(
        _societeNormaliseeMeta,
        societeNormalisee.isAcceptableOrUnknown(
          data['societe_normalisee']!,
          _societeNormaliseeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_societeNormaliseeMeta);
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    if (data.containsKey('nif')) {
      context.handle(
        _nifMeta,
        nif.isAcceptableOrUnknown(data['nif']!, _nifMeta),
      );
    }
    if (data.containsKey('rc')) {
      context.handle(_rcMeta, rc.isAcceptableOrUnknown(data['rc']!, _rcMeta));
    }
    if (data.containsKey('nis')) {
      context.handle(
        _nisMeta,
        nis.isAcceptableOrUnknown(data['nis']!, _nisMeta),
      );
    }
    if (data.containsKey('article_imposition')) {
      context.handle(
        _articleImpositionMeta,
        articleImposition.isAcceptableOrUnknown(
          data['article_imposition']!,
          _articleImpositionMeta,
        ),
      );
    }
    if (data.containsKey('marge_pct')) {
      context.handle(
        _margePctMeta,
        margePct.isAcceptableOrUnknown(data['marge_pct']!, _margePctMeta),
      );
    }
    if (data.containsKey('fusionne_dans')) {
      context.handle(
        _fusionneDansMeta,
        fusionneDans.isAcceptableOrUnknown(
          data['fusionne_dans']!,
          _fusionneDansMeta,
        ),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Client map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Client(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      societe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}societe'],
      )!,
      societeNormalisee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}societe_normalisee'],
      )!,
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
      nif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nif'],
      ),
      rc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rc'],
      ),
      nis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nis'],
      ),
      articleImposition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_imposition'],
      ),
      margePct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}marge_pct'],
      ),
      fusionneDans: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fusionne_dans'],
      ),
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }
}

class Client extends DataClass implements Insertable<Client> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String societe;

  /// Nom en minuscules sans espaces superflus : recherche et détection de doublons.
  final String societeNormalisee;
  final String? telephone;
  final String? adresse;
  final String? nif;
  final String? rc;
  final String? nis;
  final String? articleImposition;

  /// Marge spécifique à ce client (%), sinon celle de la méthode de tarification.
  final double? margePct;

  /// Si le client a été fusionné dans un autre (Fusion de clients), id du client conservé.
  final String? fusionneDans;
  final bool actif;
  const Client({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.societe,
    required this.societeNormalisee,
    this.telephone,
    this.adresse,
    this.nif,
    this.rc,
    this.nis,
    this.articleImposition,
    this.margePct,
    this.fusionneDans,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['societe'] = Variable<String>(societe);
    map['societe_normalisee'] = Variable<String>(societeNormalisee);
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    if (!nullToAbsent || nif != null) {
      map['nif'] = Variable<String>(nif);
    }
    if (!nullToAbsent || rc != null) {
      map['rc'] = Variable<String>(rc);
    }
    if (!nullToAbsent || nis != null) {
      map['nis'] = Variable<String>(nis);
    }
    if (!nullToAbsent || articleImposition != null) {
      map['article_imposition'] = Variable<String>(articleImposition);
    }
    if (!nullToAbsent || margePct != null) {
      map['marge_pct'] = Variable<double>(margePct);
    }
    if (!nullToAbsent || fusionneDans != null) {
      map['fusionne_dans'] = Variable<String>(fusionneDans);
    }
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      societe: Value(societe),
      societeNormalisee: Value(societeNormalisee),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      nif: nif == null && nullToAbsent ? const Value.absent() : Value(nif),
      rc: rc == null && nullToAbsent ? const Value.absent() : Value(rc),
      nis: nis == null && nullToAbsent ? const Value.absent() : Value(nis),
      articleImposition: articleImposition == null && nullToAbsent
          ? const Value.absent()
          : Value(articleImposition),
      margePct: margePct == null && nullToAbsent
          ? const Value.absent()
          : Value(margePct),
      fusionneDans: fusionneDans == null && nullToAbsent
          ? const Value.absent()
          : Value(fusionneDans),
      actif: Value(actif),
    );
  }

  factory Client.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Client(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      societe: serializer.fromJson<String>(json['societe']),
      societeNormalisee: serializer.fromJson<String>(json['societeNormalisee']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      nif: serializer.fromJson<String?>(json['nif']),
      rc: serializer.fromJson<String?>(json['rc']),
      nis: serializer.fromJson<String?>(json['nis']),
      articleImposition: serializer.fromJson<String?>(
        json['articleImposition'],
      ),
      margePct: serializer.fromJson<double?>(json['margePct']),
      fusionneDans: serializer.fromJson<String?>(json['fusionneDans']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'societe': serializer.toJson<String>(societe),
      'societeNormalisee': serializer.toJson<String>(societeNormalisee),
      'telephone': serializer.toJson<String?>(telephone),
      'adresse': serializer.toJson<String?>(adresse),
      'nif': serializer.toJson<String?>(nif),
      'rc': serializer.toJson<String?>(rc),
      'nis': serializer.toJson<String?>(nis),
      'articleImposition': serializer.toJson<String?>(articleImposition),
      'margePct': serializer.toJson<double?>(margePct),
      'fusionneDans': serializer.toJson<String?>(fusionneDans),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  Client copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? societe,
    String? societeNormalisee,
    Value<String?> telephone = const Value.absent(),
    Value<String?> adresse = const Value.absent(),
    Value<String?> nif = const Value.absent(),
    Value<String?> rc = const Value.absent(),
    Value<String?> nis = const Value.absent(),
    Value<String?> articleImposition = const Value.absent(),
    Value<double?> margePct = const Value.absent(),
    Value<String?> fusionneDans = const Value.absent(),
    bool? actif,
  }) => Client(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    societe: societe ?? this.societe,
    societeNormalisee: societeNormalisee ?? this.societeNormalisee,
    telephone: telephone.present ? telephone.value : this.telephone,
    adresse: adresse.present ? adresse.value : this.adresse,
    nif: nif.present ? nif.value : this.nif,
    rc: rc.present ? rc.value : this.rc,
    nis: nis.present ? nis.value : this.nis,
    articleImposition: articleImposition.present
        ? articleImposition.value
        : this.articleImposition,
    margePct: margePct.present ? margePct.value : this.margePct,
    fusionneDans: fusionneDans.present ? fusionneDans.value : this.fusionneDans,
    actif: actif ?? this.actif,
  );
  Client copyWithCompanion(ClientsCompanion data) {
    return Client(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      societe: data.societe.present ? data.societe.value : this.societe,
      societeNormalisee: data.societeNormalisee.present
          ? data.societeNormalisee.value
          : this.societeNormalisee,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      nif: data.nif.present ? data.nif.value : this.nif,
      rc: data.rc.present ? data.rc.value : this.rc,
      nis: data.nis.present ? data.nis.value : this.nis,
      articleImposition: data.articleImposition.present
          ? data.articleImposition.value
          : this.articleImposition,
      margePct: data.margePct.present ? data.margePct.value : this.margePct,
      fusionneDans: data.fusionneDans.present
          ? data.fusionneDans.value
          : this.fusionneDans,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Client(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('societe: $societe, ')
          ..write('societeNormalisee: $societeNormalisee, ')
          ..write('telephone: $telephone, ')
          ..write('adresse: $adresse, ')
          ..write('nif: $nif, ')
          ..write('rc: $rc, ')
          ..write('nis: $nis, ')
          ..write('articleImposition: $articleImposition, ')
          ..write('margePct: $margePct, ')
          ..write('fusionneDans: $fusionneDans, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    societe,
    societeNormalisee,
    telephone,
    adresse,
    nif,
    rc,
    nis,
    articleImposition,
    margePct,
    fusionneDans,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Client &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.societe == this.societe &&
          other.societeNormalisee == this.societeNormalisee &&
          other.telephone == this.telephone &&
          other.adresse == this.adresse &&
          other.nif == this.nif &&
          other.rc == this.rc &&
          other.nis == this.nis &&
          other.articleImposition == this.articleImposition &&
          other.margePct == this.margePct &&
          other.fusionneDans == this.fusionneDans &&
          other.actif == this.actif);
}

class ClientsCompanion extends UpdateCompanion<Client> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> societe;
  final Value<String> societeNormalisee;
  final Value<String?> telephone;
  final Value<String?> adresse;
  final Value<String?> nif;
  final Value<String?> rc;
  final Value<String?> nis;
  final Value<String?> articleImposition;
  final Value<double?> margePct;
  final Value<String?> fusionneDans;
  final Value<bool> actif;
  final Value<int> rowid;
  const ClientsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.societe = const Value.absent(),
    this.societeNormalisee = const Value.absent(),
    this.telephone = const Value.absent(),
    this.adresse = const Value.absent(),
    this.nif = const Value.absent(),
    this.rc = const Value.absent(),
    this.nis = const Value.absent(),
    this.articleImposition = const Value.absent(),
    this.margePct = const Value.absent(),
    this.fusionneDans = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String societe,
    required String societeNormalisee,
    this.telephone = const Value.absent(),
    this.adresse = const Value.absent(),
    this.nif = const Value.absent(),
    this.rc = const Value.absent(),
    this.nis = const Value.absent(),
    this.articleImposition = const Value.absent(),
    this.margePct = const Value.absent(),
    this.fusionneDans = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : societe = Value(societe),
       societeNormalisee = Value(societeNormalisee);
  static Insertable<Client> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? societe,
    Expression<String>? societeNormalisee,
    Expression<String>? telephone,
    Expression<String>? adresse,
    Expression<String>? nif,
    Expression<String>? rc,
    Expression<String>? nis,
    Expression<String>? articleImposition,
    Expression<double>? margePct,
    Expression<String>? fusionneDans,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (societe != null) 'societe': societe,
      if (societeNormalisee != null) 'societe_normalisee': societeNormalisee,
      if (telephone != null) 'telephone': telephone,
      if (adresse != null) 'adresse': adresse,
      if (nif != null) 'nif': nif,
      if (rc != null) 'rc': rc,
      if (nis != null) 'nis': nis,
      if (articleImposition != null) 'article_imposition': articleImposition,
      if (margePct != null) 'marge_pct': margePct,
      if (fusionneDans != null) 'fusionne_dans': fusionneDans,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? societe,
    Value<String>? societeNormalisee,
    Value<String?>? telephone,
    Value<String?>? adresse,
    Value<String?>? nif,
    Value<String?>? rc,
    Value<String?>? nis,
    Value<String?>? articleImposition,
    Value<double?>? margePct,
    Value<String?>? fusionneDans,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return ClientsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      societe: societe ?? this.societe,
      societeNormalisee: societeNormalisee ?? this.societeNormalisee,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      nif: nif ?? this.nif,
      rc: rc ?? this.rc,
      nis: nis ?? this.nis,
      articleImposition: articleImposition ?? this.articleImposition,
      margePct: margePct ?? this.margePct,
      fusionneDans: fusionneDans ?? this.fusionneDans,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (societe.present) {
      map['societe'] = Variable<String>(societe.value);
    }
    if (societeNormalisee.present) {
      map['societe_normalisee'] = Variable<String>(societeNormalisee.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (nif.present) {
      map['nif'] = Variable<String>(nif.value);
    }
    if (rc.present) {
      map['rc'] = Variable<String>(rc.value);
    }
    if (nis.present) {
      map['nis'] = Variable<String>(nis.value);
    }
    if (articleImposition.present) {
      map['article_imposition'] = Variable<String>(articleImposition.value);
    }
    if (margePct.present) {
      map['marge_pct'] = Variable<double>(margePct.value);
    }
    if (fusionneDans.present) {
      map['fusionne_dans'] = Variable<String>(fusionneDans.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('societe: $societe, ')
          ..write('societeNormalisee: $societeNormalisee, ')
          ..write('telephone: $telephone, ')
          ..write('adresse: $adresse, ')
          ..write('nif: $nif, ')
          ..write('rc: $rc, ')
          ..write('nis: $nis, ')
          ..write('articleImposition: $articleImposition, ')
          ..write('margePct: $margePct, ')
          ..write('fusionneDans: $fusionneDans, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClientContactsTable extends ClientContacts
    with TableInfo<$ClientContactsTable, ClientContact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client (id)',
    ),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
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
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    clientId,
    nom,
    telephone,
    email,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'client_contact';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClientContact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClientContact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClientContact(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $ClientContactsTable createAlias(String alias) {
    return $ClientContactsTable(attachedDatabase, alias);
  }
}

class ClientContact extends DataClass implements Insertable<ClientContact> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String clientId;
  final String nom;
  final String? telephone;
  final String? email;
  final bool actif;
  const ClientContact({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.clientId,
    required this.nom,
    this.telephone,
    this.email,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['client_id'] = Variable<String>(clientId);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  ClientContactsCompanion toCompanion(bool nullToAbsent) {
    return ClientContactsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      clientId: Value(clientId),
      nom: Value(nom),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      actif: Value(actif),
    );
  }

  factory ClientContact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClientContact(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      clientId: serializer.fromJson<String>(json['clientId']),
      nom: serializer.fromJson<String>(json['nom']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      email: serializer.fromJson<String?>(json['email']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'clientId': serializer.toJson<String>(clientId),
      'nom': serializer.toJson<String>(nom),
      'telephone': serializer.toJson<String?>(telephone),
      'email': serializer.toJson<String?>(email),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  ClientContact copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? clientId,
    String? nom,
    Value<String?> telephone = const Value.absent(),
    Value<String?> email = const Value.absent(),
    bool? actif,
  }) => ClientContact(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    clientId: clientId ?? this.clientId,
    nom: nom ?? this.nom,
    telephone: telephone.present ? telephone.value : this.telephone,
    email: email.present ? email.value : this.email,
    actif: actif ?? this.actif,
  );
  ClientContact copyWithCompanion(ClientContactsCompanion data) {
    return ClientContact(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      nom: data.nom.present ? data.nom.value : this.nom,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      email: data.email.present ? data.email.value : this.email,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClientContact(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('clientId: $clientId, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('email: $email, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    clientId,
    nom,
    telephone,
    email,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClientContact &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.clientId == this.clientId &&
          other.nom == this.nom &&
          other.telephone == this.telephone &&
          other.email == this.email &&
          other.actif == this.actif);
}

class ClientContactsCompanion extends UpdateCompanion<ClientContact> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> clientId;
  final Value<String> nom;
  final Value<String?> telephone;
  final Value<String?> email;
  final Value<bool> actif;
  final Value<int> rowid;
  const ClientContactsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.clientId = const Value.absent(),
    this.nom = const Value.absent(),
    this.telephone = const Value.absent(),
    this.email = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientContactsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String clientId,
    required String nom,
    this.telephone = const Value.absent(),
    this.email = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       nom = Value(nom);
  static Insertable<ClientContact> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? clientId,
    Expression<String>? nom,
    Expression<String>? telephone,
    Expression<String>? email,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (clientId != null) 'client_id': clientId,
      if (nom != null) 'nom': nom,
      if (telephone != null) 'telephone': telephone,
      if (email != null) 'email': email,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientContactsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? clientId,
    Value<String>? nom,
    Value<String?>? telephone,
    Value<String?>? email,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return ClientContactsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      clientId: clientId ?? this.clientId,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      email: email ?? this.email,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientContactsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('clientId: $clientId, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('email: $email, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatieresTable extends Matieres with TableInfo<$MatieresTable, Matiere> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatieresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formeMeta = const VerificationMeta('forme');
  @override
  late final GeneratedColumn<String> forme = GeneratedColumn<String>(
    'forme',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prixUnitaireMeta = const VerificationMeta(
    'prixUnitaire',
  );
  @override
  late final GeneratedColumn<double> prixUnitaire = GeneratedColumn<double>(
    'prix_unitaire',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uniteMeta = const VerificationMeta('unite');
  @override
  late final GeneratedColumn<String> unite = GeneratedColumn<String>(
    'unite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    forme,
    prixUnitaire,
    unite,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matiere';
  @override
  VerificationContext validateIntegrity(
    Insertable<Matiere> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('forme')) {
      context.handle(
        _formeMeta,
        forme.isAcceptableOrUnknown(data['forme']!, _formeMeta),
      );
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
        _prixUnitaireMeta,
        prixUnitaire.isAcceptableOrUnknown(
          data['prix_unitaire']!,
          _prixUnitaireMeta,
        ),
      );
    }
    if (data.containsKey('unite')) {
      context.handle(
        _uniteMeta,
        unite.isAcceptableOrUnknown(data['unite']!, _uniteMeta),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Matiere map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Matiere(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      forme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forme'],
      ),
      prixUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_unitaire'],
      ),
      unite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unite'],
      )!,
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $MatieresTable createAlias(String alias) {
    return $MatieresTable(attachedDatabase, alias);
  }
}

class Matiere extends DataClass implements Insertable<Matiere> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String nom;

  /// rond, plat, tube, … (texte libre).
  final String? forme;

  /// Dernier prix connu, en DA par `unite`.
  final double? prixUnitaire;

  /// Unité du prix : `kg` ou `m`.
  final String unite;
  final bool actif;
  const Matiere({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.nom,
    this.forme,
    this.prixUnitaire,
    required this.unite,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || forme != null) {
      map['forme'] = Variable<String>(forme);
    }
    if (!nullToAbsent || prixUnitaire != null) {
      map['prix_unitaire'] = Variable<double>(prixUnitaire);
    }
    map['unite'] = Variable<String>(unite);
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  MatieresCompanion toCompanion(bool nullToAbsent) {
    return MatieresCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      nom: Value(nom),
      forme: forme == null && nullToAbsent
          ? const Value.absent()
          : Value(forme),
      prixUnitaire: prixUnitaire == null && nullToAbsent
          ? const Value.absent()
          : Value(prixUnitaire),
      unite: Value(unite),
      actif: Value(actif),
    );
  }

  factory Matiere.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Matiere(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      nom: serializer.fromJson<String>(json['nom']),
      forme: serializer.fromJson<String?>(json['forme']),
      prixUnitaire: serializer.fromJson<double?>(json['prixUnitaire']),
      unite: serializer.fromJson<String>(json['unite']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'nom': serializer.toJson<String>(nom),
      'forme': serializer.toJson<String?>(forme),
      'prixUnitaire': serializer.toJson<double?>(prixUnitaire),
      'unite': serializer.toJson<String>(unite),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  Matiere copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? nom,
    Value<String?> forme = const Value.absent(),
    Value<double?> prixUnitaire = const Value.absent(),
    String? unite,
    bool? actif,
  }) => Matiere(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    nom: nom ?? this.nom,
    forme: forme.present ? forme.value : this.forme,
    prixUnitaire: prixUnitaire.present ? prixUnitaire.value : this.prixUnitaire,
    unite: unite ?? this.unite,
    actif: actif ?? this.actif,
  );
  Matiere copyWithCompanion(MatieresCompanion data) {
    return Matiere(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      nom: data.nom.present ? data.nom.value : this.nom,
      forme: data.forme.present ? data.forme.value : this.forme,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
      unite: data.unite.present ? data.unite.value : this.unite,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Matiere(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('forme: $forme, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('unite: $unite, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    nom,
    forme,
    prixUnitaire,
    unite,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Matiere &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.nom == this.nom &&
          other.forme == this.forme &&
          other.prixUnitaire == this.prixUnitaire &&
          other.unite == this.unite &&
          other.actif == this.actif);
}

class MatieresCompanion extends UpdateCompanion<Matiere> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> nom;
  final Value<String?> forme;
  final Value<double?> prixUnitaire;
  final Value<String> unite;
  final Value<bool> actif;
  final Value<int> rowid;
  const MatieresCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.nom = const Value.absent(),
    this.forme = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.unite = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatieresCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String nom,
    this.forme = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.unite = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Matiere> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? nom,
    Expression<String>? forme,
    Expression<double>? prixUnitaire,
    Expression<String>? unite,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (nom != null) 'nom': nom,
      if (forme != null) 'forme': forme,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
      if (unite != null) 'unite': unite,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatieresCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? nom,
    Value<String?>? forme,
    Value<double?>? prixUnitaire,
    Value<String>? unite,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return MatieresCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      nom: nom ?? this.nom,
      forme: forme ?? this.forme,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      unite: unite ?? this.unite,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (forme.present) {
      map['forme'] = Variable<String>(forme.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<double>(prixUnitaire.value);
    }
    if (unite.present) {
      map['unite'] = Variable<String>(unite.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatieresCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('nom: $nom, ')
          ..write('forme: $forme, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('unite: $unite, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EtapesTable extends Etapes with TableInfo<$EtapesTable, Etape> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EtapesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ordreMeta = const VerificationMeta('ordre');
  @override
  late final GeneratedColumn<int> ordre = GeneratedColumn<int>(
    'ordre',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleResponsableIdMeta = const VerificationMeta(
    'roleResponsableId',
  );
  @override
  late final GeneratedColumn<String> roleResponsableId =
      GeneratedColumn<String>(
        'role_responsable_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES role (id)',
        ),
      );
  static const VerificationMeta _obligatoireMeta = const VerificationMeta(
    'obligatoire',
  );
  @override
  late final GeneratedColumn<bool> obligatoire = GeneratedColumn<bool>(
    'obligatoire',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("obligatoire" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _visibleMeta = const VerificationMeta(
    'visible',
  );
  @override
  late final GeneratedColumn<bool> visible = GeneratedColumn<bool>(
    'visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("visible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    code,
    nom,
    ordre,
    roleResponsableId,
    obligatoire,
    visible,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'etape';
  @override
  VerificationContext validateIntegrity(
    Insertable<Etape> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    }
    if (data.containsKey('ordre')) {
      context.handle(
        _ordreMeta,
        ordre.isAcceptableOrUnknown(data['ordre']!, _ordreMeta),
      );
    } else if (isInserting) {
      context.missing(_ordreMeta);
    }
    if (data.containsKey('role_responsable_id')) {
      context.handle(
        _roleResponsableIdMeta,
        roleResponsableId.isAcceptableOrUnknown(
          data['role_responsable_id']!,
          _roleResponsableIdMeta,
        ),
      );
    }
    if (data.containsKey('obligatoire')) {
      context.handle(
        _obligatoireMeta,
        obligatoire.isAcceptableOrUnknown(
          data['obligatoire']!,
          _obligatoireMeta,
        ),
      );
    }
    if (data.containsKey('visible')) {
      context.handle(
        _visibleMeta,
        visible.isAcceptableOrUnknown(data['visible']!, _visibleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Etape map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Etape(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      ),
      ordre: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordre'],
      )!,
      roleResponsableId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_responsable_id'],
      ),
      obligatoire: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}obligatoire'],
      )!,
      visible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}visible'],
      )!,
    );
  }

  @override
  $EtapesTable createAlias(String alias) {
    return $EtapesTable(attachedDatabase, alias);
  }
}

class Etape extends DataClass implements Insertable<Etape> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String code;

  /// Nom personnalisé ; null = nom traduit par défaut.
  final String? nom;
  final int ordre;

  /// Rôle responsable par défaut de l'étape (optionnel).
  final String? roleResponsableId;
  final bool obligatoire;
  final bool visible;
  const Etape({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.code,
    this.nom,
    required this.ordre,
    this.roleResponsableId,
    required this.obligatoire,
    required this.visible,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || nom != null) {
      map['nom'] = Variable<String>(nom);
    }
    map['ordre'] = Variable<int>(ordre);
    if (!nullToAbsent || roleResponsableId != null) {
      map['role_responsable_id'] = Variable<String>(roleResponsableId);
    }
    map['obligatoire'] = Variable<bool>(obligatoire);
    map['visible'] = Variable<bool>(visible);
    return map;
  }

  EtapesCompanion toCompanion(bool nullToAbsent) {
    return EtapesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      code: Value(code),
      nom: nom == null && nullToAbsent ? const Value.absent() : Value(nom),
      ordre: Value(ordre),
      roleResponsableId: roleResponsableId == null && nullToAbsent
          ? const Value.absent()
          : Value(roleResponsableId),
      obligatoire: Value(obligatoire),
      visible: Value(visible),
    );
  }

  factory Etape.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Etape(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      code: serializer.fromJson<String>(json['code']),
      nom: serializer.fromJson<String?>(json['nom']),
      ordre: serializer.fromJson<int>(json['ordre']),
      roleResponsableId: serializer.fromJson<String?>(
        json['roleResponsableId'],
      ),
      obligatoire: serializer.fromJson<bool>(json['obligatoire']),
      visible: serializer.fromJson<bool>(json['visible']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'code': serializer.toJson<String>(code),
      'nom': serializer.toJson<String?>(nom),
      'ordre': serializer.toJson<int>(ordre),
      'roleResponsableId': serializer.toJson<String?>(roleResponsableId),
      'obligatoire': serializer.toJson<bool>(obligatoire),
      'visible': serializer.toJson<bool>(visible),
    };
  }

  Etape copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? code,
    Value<String?> nom = const Value.absent(),
    int? ordre,
    Value<String?> roleResponsableId = const Value.absent(),
    bool? obligatoire,
    bool? visible,
  }) => Etape(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    code: code ?? this.code,
    nom: nom.present ? nom.value : this.nom,
    ordre: ordre ?? this.ordre,
    roleResponsableId: roleResponsableId.present
        ? roleResponsableId.value
        : this.roleResponsableId,
    obligatoire: obligatoire ?? this.obligatoire,
    visible: visible ?? this.visible,
  );
  Etape copyWithCompanion(EtapesCompanion data) {
    return Etape(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      code: data.code.present ? data.code.value : this.code,
      nom: data.nom.present ? data.nom.value : this.nom,
      ordre: data.ordre.present ? data.ordre.value : this.ordre,
      roleResponsableId: data.roleResponsableId.present
          ? data.roleResponsableId.value
          : this.roleResponsableId,
      obligatoire: data.obligatoire.present
          ? data.obligatoire.value
          : this.obligatoire,
      visible: data.visible.present ? data.visible.value : this.visible,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Etape(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('code: $code, ')
          ..write('nom: $nom, ')
          ..write('ordre: $ordre, ')
          ..write('roleResponsableId: $roleResponsableId, ')
          ..write('obligatoire: $obligatoire, ')
          ..write('visible: $visible')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    code,
    nom,
    ordre,
    roleResponsableId,
    obligatoire,
    visible,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Etape &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.code == this.code &&
          other.nom == this.nom &&
          other.ordre == this.ordre &&
          other.roleResponsableId == this.roleResponsableId &&
          other.obligatoire == this.obligatoire &&
          other.visible == this.visible);
}

class EtapesCompanion extends UpdateCompanion<Etape> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> code;
  final Value<String?> nom;
  final Value<int> ordre;
  final Value<String?> roleResponsableId;
  final Value<bool> obligatoire;
  final Value<bool> visible;
  final Value<int> rowid;
  const EtapesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.code = const Value.absent(),
    this.nom = const Value.absent(),
    this.ordre = const Value.absent(),
    this.roleResponsableId = const Value.absent(),
    this.obligatoire = const Value.absent(),
    this.visible = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EtapesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String code,
    this.nom = const Value.absent(),
    required int ordre,
    this.roleResponsableId = const Value.absent(),
    this.obligatoire = const Value.absent(),
    this.visible = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       ordre = Value(ordre);
  static Insertable<Etape> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? code,
    Expression<String>? nom,
    Expression<int>? ordre,
    Expression<String>? roleResponsableId,
    Expression<bool>? obligatoire,
    Expression<bool>? visible,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (code != null) 'code': code,
      if (nom != null) 'nom': nom,
      if (ordre != null) 'ordre': ordre,
      if (roleResponsableId != null) 'role_responsable_id': roleResponsableId,
      if (obligatoire != null) 'obligatoire': obligatoire,
      if (visible != null) 'visible': visible,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EtapesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? code,
    Value<String?>? nom,
    Value<int>? ordre,
    Value<String?>? roleResponsableId,
    Value<bool>? obligatoire,
    Value<bool>? visible,
    Value<int>? rowid,
  }) {
    return EtapesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      code: code ?? this.code,
      nom: nom ?? this.nom,
      ordre: ordre ?? this.ordre,
      roleResponsableId: roleResponsableId ?? this.roleResponsableId,
      obligatoire: obligatoire ?? this.obligatoire,
      visible: visible ?? this.visible,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (ordre.present) {
      map['ordre'] = Variable<int>(ordre.value);
    }
    if (roleResponsableId.present) {
      map['role_responsable_id'] = Variable<String>(roleResponsableId.value);
    }
    if (obligatoire.present) {
      map['obligatoire'] = Variable<bool>(obligatoire.value);
    }
    if (visible.present) {
      map['visible'] = Variable<bool>(visible.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EtapesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('code: $code, ')
          ..write('nom: $nom, ')
          ..write('ordre: $ordre, ')
          ..write('roleResponsableId: $roleResponsableId, ')
          ..write('obligatoire: $obligatoire, ')
          ..write('visible: $visible, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MotifsTable extends Motifs with TableInfo<$MotifsTable, Motif> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MotifsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ordreMeta = const VerificationMeta('ordre');
  @override
  late final GeneratedColumn<int> ordre = GeneratedColumn<int>(
    'ordre',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    type,
    code,
    libelle,
    ordre,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'motif';
  @override
  VerificationContext validateIntegrity(
    Insertable<Motif> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    }
    if (data.containsKey('ordre')) {
      context.handle(
        _ordreMeta,
        ordre.isAcceptableOrUnknown(data['ordre']!, _ordreMeta),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Motif map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Motif(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      ),
      ordre: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordre'],
      )!,
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $MotifsTable createAlias(String alias) {
    return $MotifsTable(attachedDatabase, alias);
  }
}

class Motif extends DataClass implements Insertable<Motif> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;

  /// `pause`, `rejet`, `retour`, `annulation`.
  final String type;

  /// Code d'un motif fourni d'origine (traduit), null pour un motif créé par l'atelier.
  final String? code;

  /// Libellé saisi par l'atelier ; null = libellé traduit du code.
  final String? libelle;
  final int ordre;
  final bool actif;
  const Motif({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.type,
    this.code,
    this.libelle,
    required this.ordre,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    if (!nullToAbsent || libelle != null) {
      map['libelle'] = Variable<String>(libelle);
    }
    map['ordre'] = Variable<int>(ordre);
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  MotifsCompanion toCompanion(bool nullToAbsent) {
    return MotifsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      type: Value(type),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      libelle: libelle == null && nullToAbsent
          ? const Value.absent()
          : Value(libelle),
      ordre: Value(ordre),
      actif: Value(actif),
    );
  }

  factory Motif.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Motif(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      type: serializer.fromJson<String>(json['type']),
      code: serializer.fromJson<String?>(json['code']),
      libelle: serializer.fromJson<String?>(json['libelle']),
      ordre: serializer.fromJson<int>(json['ordre']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'type': serializer.toJson<String>(type),
      'code': serializer.toJson<String?>(code),
      'libelle': serializer.toJson<String?>(libelle),
      'ordre': serializer.toJson<int>(ordre),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  Motif copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? type,
    Value<String?> code = const Value.absent(),
    Value<String?> libelle = const Value.absent(),
    int? ordre,
    bool? actif,
  }) => Motif(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    type: type ?? this.type,
    code: code.present ? code.value : this.code,
    libelle: libelle.present ? libelle.value : this.libelle,
    ordre: ordre ?? this.ordre,
    actif: actif ?? this.actif,
  );
  Motif copyWithCompanion(MotifsCompanion data) {
    return Motif(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      type: data.type.present ? data.type.value : this.type,
      code: data.code.present ? data.code.value : this.code,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      ordre: data.ordre.present ? data.ordre.value : this.ordre,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Motif(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('type: $type, ')
          ..write('code: $code, ')
          ..write('libelle: $libelle, ')
          ..write('ordre: $ordre, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    type,
    code,
    libelle,
    ordre,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Motif &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.type == this.type &&
          other.code == this.code &&
          other.libelle == this.libelle &&
          other.ordre == this.ordre &&
          other.actif == this.actif);
}

class MotifsCompanion extends UpdateCompanion<Motif> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> type;
  final Value<String?> code;
  final Value<String?> libelle;
  final Value<int> ordre;
  final Value<bool> actif;
  final Value<int> rowid;
  const MotifsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.type = const Value.absent(),
    this.code = const Value.absent(),
    this.libelle = const Value.absent(),
    this.ordre = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MotifsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String type,
    this.code = const Value.absent(),
    this.libelle = const Value.absent(),
    this.ordre = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : type = Value(type);
  static Insertable<Motif> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? type,
    Expression<String>? code,
    Expression<String>? libelle,
    Expression<int>? ordre,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (type != null) 'type': type,
      if (code != null) 'code': code,
      if (libelle != null) 'libelle': libelle,
      if (ordre != null) 'ordre': ordre,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MotifsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? type,
    Value<String?>? code,
    Value<String?>? libelle,
    Value<int>? ordre,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return MotifsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      type: type ?? this.type,
      code: code ?? this.code,
      libelle: libelle ?? this.libelle,
      ordre: ordre ?? this.ordre,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (ordre.present) {
      map['ordre'] = Variable<int>(ordre.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MotifsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('type: $type, ')
          ..write('code: $code, ')
          ..write('libelle: $libelle, ')
          ..write('ordre: $ordre, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NiveauxPrioriteTable extends NiveauxPriorite
    with TableInfo<$NiveauxPrioriteTable, NiveauxPrioriteData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NiveauxPrioriteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rangMeta = const VerificationMeta('rang');
  @override
  late final GeneratedColumn<int> rang = GeneratedColumn<int>(
    'rang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    code,
    libelle,
    rang,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'niveau_priorite';
  @override
  VerificationContext validateIntegrity(
    Insertable<NiveauxPrioriteData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    }
    if (data.containsKey('rang')) {
      context.handle(
        _rangMeta,
        rang.isAcceptableOrUnknown(data['rang']!, _rangMeta),
      );
    } else if (isInserting) {
      context.missing(_rangMeta);
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NiveauxPrioriteData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NiveauxPrioriteData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      ),
      rang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rang'],
      )!,
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $NiveauxPrioriteTable createAlias(String alias) {
    return $NiveauxPrioriteTable(attachedDatabase, alias);
  }
}

class NiveauxPrioriteData extends DataClass
    implements Insertable<NiveauxPrioriteData> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String code;
  final String? libelle;

  /// Plus petit = plus prioritaire.
  final int rang;
  final bool actif;
  const NiveauxPrioriteData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.code,
    this.libelle,
    required this.rang,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || libelle != null) {
      map['libelle'] = Variable<String>(libelle);
    }
    map['rang'] = Variable<int>(rang);
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  NiveauxPrioriteCompanion toCompanion(bool nullToAbsent) {
    return NiveauxPrioriteCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      code: Value(code),
      libelle: libelle == null && nullToAbsent
          ? const Value.absent()
          : Value(libelle),
      rang: Value(rang),
      actif: Value(actif),
    );
  }

  factory NiveauxPrioriteData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NiveauxPrioriteData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      code: serializer.fromJson<String>(json['code']),
      libelle: serializer.fromJson<String?>(json['libelle']),
      rang: serializer.fromJson<int>(json['rang']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'code': serializer.toJson<String>(code),
      'libelle': serializer.toJson<String?>(libelle),
      'rang': serializer.toJson<int>(rang),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  NiveauxPrioriteData copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? code,
    Value<String?> libelle = const Value.absent(),
    int? rang,
    bool? actif,
  }) => NiveauxPrioriteData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    code: code ?? this.code,
    libelle: libelle.present ? libelle.value : this.libelle,
    rang: rang ?? this.rang,
    actif: actif ?? this.actif,
  );
  NiveauxPrioriteData copyWithCompanion(NiveauxPrioriteCompanion data) {
    return NiveauxPrioriteData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      code: data.code.present ? data.code.value : this.code,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      rang: data.rang.present ? data.rang.value : this.rang,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NiveauxPrioriteData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('code: $code, ')
          ..write('libelle: $libelle, ')
          ..write('rang: $rang, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    code,
    libelle,
    rang,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NiveauxPrioriteData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.code == this.code &&
          other.libelle == this.libelle &&
          other.rang == this.rang &&
          other.actif == this.actif);
}

class NiveauxPrioriteCompanion extends UpdateCompanion<NiveauxPrioriteData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> code;
  final Value<String?> libelle;
  final Value<int> rang;
  final Value<bool> actif;
  final Value<int> rowid;
  const NiveauxPrioriteCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.code = const Value.absent(),
    this.libelle = const Value.absent(),
    this.rang = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NiveauxPrioriteCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String code,
    this.libelle = const Value.absent(),
    required int rang,
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       rang = Value(rang);
  static Insertable<NiveauxPrioriteData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? code,
    Expression<String>? libelle,
    Expression<int>? rang,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (code != null) 'code': code,
      if (libelle != null) 'libelle': libelle,
      if (rang != null) 'rang': rang,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NiveauxPrioriteCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? code,
    Value<String?>? libelle,
    Value<int>? rang,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return NiveauxPrioriteCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      code: code ?? this.code,
      libelle: libelle ?? this.libelle,
      rang: rang ?? this.rang,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (rang.present) {
      map['rang'] = Variable<int>(rang.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NiveauxPrioriteCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('code: $code, ')
          ..write('libelle: $libelle, ')
          ..write('rang: $rang, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParametresTable extends Parametres
    with TableInfo<$ParametresTable, Parametre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParametresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cleMeta = const VerificationMeta('cle');
  @override
  late final GeneratedColumn<String> cle = GeneratedColumn<String>(
    'cle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valeurMeta = const VerificationMeta('valeur');
  @override
  late final GeneratedColumn<String> valeur = GeneratedColumn<String>(
    'valeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    cle,
    valeur,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parametre';
  @override
  VerificationContext validateIntegrity(
    Insertable<Parametre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('cle')) {
      context.handle(
        _cleMeta,
        cle.isAcceptableOrUnknown(data['cle']!, _cleMeta),
      );
    } else if (isInserting) {
      context.missing(_cleMeta);
    }
    if (data.containsKey('valeur')) {
      context.handle(
        _valeurMeta,
        valeur.isAcceptableOrUnknown(data['valeur']!, _valeurMeta),
      );
    } else if (isInserting) {
      context.missing(_valeurMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Parametre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Parametre(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      cle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cle'],
      )!,
      valeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valeur'],
      )!,
    );
  }

  @override
  $ParametresTable createAlias(String alias) {
    return $ParametresTable(attachedDatabase, alias);
  }
}

class Parametre extends DataClass implements Insertable<Parametre> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String cle;
  final String valeur;
  const Parametre({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.cle,
    required this.valeur,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['cle'] = Variable<String>(cle);
    map['valeur'] = Variable<String>(valeur);
    return map;
  }

  ParametresCompanion toCompanion(bool nullToAbsent) {
    return ParametresCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      cle: Value(cle),
      valeur: Value(valeur),
    );
  }

  factory Parametre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Parametre(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      cle: serializer.fromJson<String>(json['cle']),
      valeur: serializer.fromJson<String>(json['valeur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'cle': serializer.toJson<String>(cle),
      'valeur': serializer.toJson<String>(valeur),
    };
  }

  Parametre copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? cle,
    String? valeur,
  }) => Parametre(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    cle: cle ?? this.cle,
    valeur: valeur ?? this.valeur,
  );
  Parametre copyWithCompanion(ParametresCompanion data) {
    return Parametre(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      cle: data.cle.present ? data.cle.value : this.cle,
      valeur: data.valeur.present ? data.valeur.value : this.valeur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Parametre(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    cle,
    valeur,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Parametre &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.cle == this.cle &&
          other.valeur == this.valeur);
}

class ParametresCompanion extends UpdateCompanion<Parametre> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> cle;
  final Value<String> valeur;
  final Value<int> rowid;
  const ParametresCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.cle = const Value.absent(),
    this.valeur = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParametresCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String cle,
    required String valeur,
    this.rowid = const Value.absent(),
  }) : cle = Value(cle),
       valeur = Value(valeur);
  static Insertable<Parametre> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? cle,
    Expression<String>? valeur,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (cle != null) 'cle': cle,
      if (valeur != null) 'valeur': valeur,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParametresCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? cle,
    Value<String>? valeur,
    Value<int>? rowid,
  }) {
    return ParametresCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      cle: cle ?? this.cle,
      valeur: valeur ?? this.valeur,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (cle.present) {
      map['cle'] = Variable<String>(cle.value);
    }
    if (valeur.present) {
      map['valeur'] = Variable<String>(valeur.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParametresCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesUtilisateurTable extends PreferencesUtilisateur
    with TableInfo<$PreferencesUtilisateurTable, PreferencesUtilisateurData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesUtilisateurTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _cleMeta = const VerificationMeta('cle');
  @override
  late final GeneratedColumn<String> cle = GeneratedColumn<String>(
    'cle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valeurMeta = const VerificationMeta('valeur');
  @override
  late final GeneratedColumn<String> valeur = GeneratedColumn<String>(
    'valeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    utilisateurId,
    cle,
    valeur,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preference_utilisateur';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreferencesUtilisateurData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utilisateurIdMeta);
    }
    if (data.containsKey('cle')) {
      context.handle(
        _cleMeta,
        cle.isAcceptableOrUnknown(data['cle']!, _cleMeta),
      );
    } else if (isInserting) {
      context.missing(_cleMeta);
    }
    if (data.containsKey('valeur')) {
      context.handle(
        _valeurMeta,
        valeur.isAcceptableOrUnknown(data['valeur']!, _valeurMeta),
      );
    } else if (isInserting) {
      context.missing(_valeurMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {utilisateurId, cle},
  ];
  @override
  PreferencesUtilisateurData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreferencesUtilisateurData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      )!,
      cle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cle'],
      )!,
      valeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valeur'],
      )!,
    );
  }

  @override
  $PreferencesUtilisateurTable createAlias(String alias) {
    return $PreferencesUtilisateurTable(attachedDatabase, alias);
  }
}

class PreferencesUtilisateurData extends DataClass
    implements Insertable<PreferencesUtilisateurData> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String utilisateurId;
  final String cle;
  final String valeur;
  const PreferencesUtilisateurData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.utilisateurId,
    required this.cle,
    required this.valeur,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['utilisateur_id'] = Variable<String>(utilisateurId);
    map['cle'] = Variable<String>(cle);
    map['valeur'] = Variable<String>(valeur);
    return map;
  }

  PreferencesUtilisateurCompanion toCompanion(bool nullToAbsent) {
    return PreferencesUtilisateurCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      utilisateurId: Value(utilisateurId),
      cle: Value(cle),
      valeur: Value(valeur),
    );
  }

  factory PreferencesUtilisateurData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreferencesUtilisateurData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      utilisateurId: serializer.fromJson<String>(json['utilisateurId']),
      cle: serializer.fromJson<String>(json['cle']),
      valeur: serializer.fromJson<String>(json['valeur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'utilisateurId': serializer.toJson<String>(utilisateurId),
      'cle': serializer.toJson<String>(cle),
      'valeur': serializer.toJson<String>(valeur),
    };
  }

  PreferencesUtilisateurData copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? utilisateurId,
    String? cle,
    String? valeur,
  }) => PreferencesUtilisateurData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    utilisateurId: utilisateurId ?? this.utilisateurId,
    cle: cle ?? this.cle,
    valeur: valeur ?? this.valeur,
  );
  PreferencesUtilisateurData copyWithCompanion(
    PreferencesUtilisateurCompanion data,
  ) {
    return PreferencesUtilisateurData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      cle: data.cle.present ? data.cle.value : this.cle,
      valeur: data.valeur.present ? data.valeur.value : this.valeur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesUtilisateurData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    utilisateurId,
    cle,
    valeur,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreferencesUtilisateurData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.utilisateurId == this.utilisateurId &&
          other.cle == this.cle &&
          other.valeur == this.valeur);
}

class PreferencesUtilisateurCompanion
    extends UpdateCompanion<PreferencesUtilisateurData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> utilisateurId;
  final Value<String> cle;
  final Value<String> valeur;
  final Value<int> rowid;
  const PreferencesUtilisateurCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.cle = const Value.absent(),
    this.valeur = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesUtilisateurCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String utilisateurId,
    required String cle,
    required String valeur,
    this.rowid = const Value.absent(),
  }) : utilisateurId = Value(utilisateurId),
       cle = Value(cle),
       valeur = Value(valeur);
  static Insertable<PreferencesUtilisateurData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? utilisateurId,
    Expression<String>? cle,
    Expression<String>? valeur,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (cle != null) 'cle': cle,
      if (valeur != null) 'valeur': valeur,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesUtilisateurCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? utilisateurId,
    Value<String>? cle,
    Value<String>? valeur,
    Value<int>? rowid,
  }) {
    return PreferencesUtilisateurCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      cle: cle ?? this.cle,
      valeur: valeur ?? this.valeur,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (cle.present) {
      map['cle'] = Variable<String>(cle.value);
    }
    if (valeur.present) {
      map['valeur'] = Variable<String>(valeur.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesUtilisateurCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppareilsTable extends Appareils
    with TableInfo<$AppareilsTable, Appareil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppareilsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _jetonHashMeta = const VerificationMeta(
    'jetonHash',
  );
  @override
  late final GeneratedColumn<String> jetonHash = GeneratedColumn<String>(
    'jeton_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionAppMeta = const VerificationMeta(
    'versionApp',
  );
  @override
  late final GeneratedColumn<String> versionApp = GeneratedColumn<String>(
    'version_app',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _derniereSynchroMeta = const VerificationMeta(
    'derniereSynchro',
  );
  @override
  late final GeneratedColumn<DateTime> derniereSynchro =
      GeneratedColumn<DateTime>(
        'derniere_synchro',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    type,
    nom,
    utilisateurId,
    jetonHash,
    versionApp,
    derniereSynchro,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appareil';
  @override
  VerificationContext validateIntegrity(
    Insertable<Appareil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    }
    if (data.containsKey('jeton_hash')) {
      context.handle(
        _jetonHashMeta,
        jetonHash.isAcceptableOrUnknown(data['jeton_hash']!, _jetonHashMeta),
      );
    }
    if (data.containsKey('version_app')) {
      context.handle(
        _versionAppMeta,
        versionApp.isAcceptableOrUnknown(data['version_app']!, _versionAppMeta),
      );
    }
    if (data.containsKey('derniere_synchro')) {
      context.handle(
        _derniereSynchroMeta,
        derniereSynchro.isAcceptableOrUnknown(
          data['derniere_synchro']!,
          _derniereSynchroMeta,
        ),
      );
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Appareil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Appareil(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      ),
      jetonHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jeton_hash'],
      ),
      versionApp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_app'],
      ),
      derniereSynchro: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}derniere_synchro'],
      ),
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $AppareilsTable createAlias(String alias) {
    return $AppareilsTable(attachedDatabase, alias);
  }
}

class Appareil extends DataClass implements Insertable<Appareil> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;

  /// `telephone`, `poste_client`, `poste_admin`, `serveur`.
  final String type;
  final String nom;
  final String? utilisateurId;

  /// Hash du jeton d'accès remis à l'appairage (jamais le jeton en clair).
  final String? jetonHash;
  final String? versionApp;
  final DateTime? derniereSynchro;

  /// Désactivé = l'appareil ne peut plus synchroniser (téléphone perdu).
  final bool actif;
  const Appareil({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.type,
    required this.nom,
    this.utilisateurId,
    this.jetonHash,
    this.versionApp,
    this.derniereSynchro,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['type'] = Variable<String>(type);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || utilisateurId != null) {
      map['utilisateur_id'] = Variable<String>(utilisateurId);
    }
    if (!nullToAbsent || jetonHash != null) {
      map['jeton_hash'] = Variable<String>(jetonHash);
    }
    if (!nullToAbsent || versionApp != null) {
      map['version_app'] = Variable<String>(versionApp);
    }
    if (!nullToAbsent || derniereSynchro != null) {
      map['derniere_synchro'] = Variable<DateTime>(derniereSynchro);
    }
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  AppareilsCompanion toCompanion(bool nullToAbsent) {
    return AppareilsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      type: Value(type),
      nom: Value(nom),
      utilisateurId: utilisateurId == null && nullToAbsent
          ? const Value.absent()
          : Value(utilisateurId),
      jetonHash: jetonHash == null && nullToAbsent
          ? const Value.absent()
          : Value(jetonHash),
      versionApp: versionApp == null && nullToAbsent
          ? const Value.absent()
          : Value(versionApp),
      derniereSynchro: derniereSynchro == null && nullToAbsent
          ? const Value.absent()
          : Value(derniereSynchro),
      actif: Value(actif),
    );
  }

  factory Appareil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Appareil(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      type: serializer.fromJson<String>(json['type']),
      nom: serializer.fromJson<String>(json['nom']),
      utilisateurId: serializer.fromJson<String?>(json['utilisateurId']),
      jetonHash: serializer.fromJson<String?>(json['jetonHash']),
      versionApp: serializer.fromJson<String?>(json['versionApp']),
      derniereSynchro: serializer.fromJson<DateTime?>(json['derniereSynchro']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'type': serializer.toJson<String>(type),
      'nom': serializer.toJson<String>(nom),
      'utilisateurId': serializer.toJson<String?>(utilisateurId),
      'jetonHash': serializer.toJson<String?>(jetonHash),
      'versionApp': serializer.toJson<String?>(versionApp),
      'derniereSynchro': serializer.toJson<DateTime?>(derniereSynchro),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  Appareil copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? type,
    String? nom,
    Value<String?> utilisateurId = const Value.absent(),
    Value<String?> jetonHash = const Value.absent(),
    Value<String?> versionApp = const Value.absent(),
    Value<DateTime?> derniereSynchro = const Value.absent(),
    bool? actif,
  }) => Appareil(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    type: type ?? this.type,
    nom: nom ?? this.nom,
    utilisateurId: utilisateurId.present
        ? utilisateurId.value
        : this.utilisateurId,
    jetonHash: jetonHash.present ? jetonHash.value : this.jetonHash,
    versionApp: versionApp.present ? versionApp.value : this.versionApp,
    derniereSynchro: derniereSynchro.present
        ? derniereSynchro.value
        : this.derniereSynchro,
    actif: actif ?? this.actif,
  );
  Appareil copyWithCompanion(AppareilsCompanion data) {
    return Appareil(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      type: data.type.present ? data.type.value : this.type,
      nom: data.nom.present ? data.nom.value : this.nom,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      jetonHash: data.jetonHash.present ? data.jetonHash.value : this.jetonHash,
      versionApp: data.versionApp.present
          ? data.versionApp.value
          : this.versionApp,
      derniereSynchro: data.derniereSynchro.present
          ? data.derniereSynchro.value
          : this.derniereSynchro,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Appareil(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('type: $type, ')
          ..write('nom: $nom, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('jetonHash: $jetonHash, ')
          ..write('versionApp: $versionApp, ')
          ..write('derniereSynchro: $derniereSynchro, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    type,
    nom,
    utilisateurId,
    jetonHash,
    versionApp,
    derniereSynchro,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Appareil &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.type == this.type &&
          other.nom == this.nom &&
          other.utilisateurId == this.utilisateurId &&
          other.jetonHash == this.jetonHash &&
          other.versionApp == this.versionApp &&
          other.derniereSynchro == this.derniereSynchro &&
          other.actif == this.actif);
}

class AppareilsCompanion extends UpdateCompanion<Appareil> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> type;
  final Value<String> nom;
  final Value<String?> utilisateurId;
  final Value<String?> jetonHash;
  final Value<String?> versionApp;
  final Value<DateTime?> derniereSynchro;
  final Value<bool> actif;
  final Value<int> rowid;
  const AppareilsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.type = const Value.absent(),
    this.nom = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.jetonHash = const Value.absent(),
    this.versionApp = const Value.absent(),
    this.derniereSynchro = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppareilsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String type,
    required String nom,
    this.utilisateurId = const Value.absent(),
    this.jetonHash = const Value.absent(),
    this.versionApp = const Value.absent(),
    this.derniereSynchro = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : type = Value(type),
       nom = Value(nom);
  static Insertable<Appareil> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? type,
    Expression<String>? nom,
    Expression<String>? utilisateurId,
    Expression<String>? jetonHash,
    Expression<String>? versionApp,
    Expression<DateTime>? derniereSynchro,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (type != null) 'type': type,
      if (nom != null) 'nom': nom,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (jetonHash != null) 'jeton_hash': jetonHash,
      if (versionApp != null) 'version_app': versionApp,
      if (derniereSynchro != null) 'derniere_synchro': derniereSynchro,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppareilsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? type,
    Value<String>? nom,
    Value<String?>? utilisateurId,
    Value<String?>? jetonHash,
    Value<String?>? versionApp,
    Value<DateTime?>? derniereSynchro,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return AppareilsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      type: type ?? this.type,
      nom: nom ?? this.nom,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      jetonHash: jetonHash ?? this.jetonHash,
      versionApp: versionApp ?? this.versionApp,
      derniereSynchro: derniereSynchro ?? this.derniereSynchro,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (jetonHash.present) {
      map['jeton_hash'] = Variable<String>(jetonHash.value);
    }
    if (versionApp.present) {
      map['version_app'] = Variable<String>(versionApp.value);
    }
    if (derniereSynchro.present) {
      map['derniere_synchro'] = Variable<DateTime>(derniereSynchro.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppareilsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('type: $type, ')
          ..write('nom: $nom, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('jetonHash: $jetonHash, ')
          ..write('versionApp: $versionApp, ')
          ..write('derniereSynchro: $derniereSynchro, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SequencesTable extends Sequences
    with TableInfo<$SequencesTable, Sequence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SequencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serieMeta = const VerificationMeta('serie');
  @override
  late final GeneratedColumn<String> serie = GeneratedColumn<String>(
    'serie',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anneeMeta = const VerificationMeta('annee');
  @override
  late final GeneratedColumn<int> annee = GeneratedColumn<int>(
    'annee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dernierNumeroMeta = const VerificationMeta(
    'dernierNumero',
  );
  @override
  late final GeneratedColumn<int> dernierNumero = GeneratedColumn<int>(
    'dernier_numero',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    serie,
    annee,
    dernierNumero,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sequence';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sequence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('serie')) {
      context.handle(
        _serieMeta,
        serie.isAcceptableOrUnknown(data['serie']!, _serieMeta),
      );
    } else if (isInserting) {
      context.missing(_serieMeta);
    }
    if (data.containsKey('annee')) {
      context.handle(
        _anneeMeta,
        annee.isAcceptableOrUnknown(data['annee']!, _anneeMeta),
      );
    } else if (isInserting) {
      context.missing(_anneeMeta);
    }
    if (data.containsKey('dernier_numero')) {
      context.handle(
        _dernierNumeroMeta,
        dernierNumero.isAcceptableOrUnknown(
          data['dernier_numero']!,
          _dernierNumeroMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {serie, annee},
  ];
  @override
  Sequence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sequence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      serie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serie'],
      )!,
      annee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annee'],
      )!,
      dernierNumero: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dernier_numero'],
      )!,
    );
  }

  @override
  $SequencesTable createAlias(String alias) {
    return $SequencesTable(attachedDatabase, alias);
  }
}

class Sequence extends DataClass implements Insertable<Sequence> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String serie;
  final int annee;
  final int dernierNumero;
  const Sequence({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.serie,
    required this.annee,
    required this.dernierNumero,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['serie'] = Variable<String>(serie);
    map['annee'] = Variable<int>(annee);
    map['dernier_numero'] = Variable<int>(dernierNumero);
    return map;
  }

  SequencesCompanion toCompanion(bool nullToAbsent) {
    return SequencesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      serie: Value(serie),
      annee: Value(annee),
      dernierNumero: Value(dernierNumero),
    );
  }

  factory Sequence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sequence(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      serie: serializer.fromJson<String>(json['serie']),
      annee: serializer.fromJson<int>(json['annee']),
      dernierNumero: serializer.fromJson<int>(json['dernierNumero']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'serie': serializer.toJson<String>(serie),
      'annee': serializer.toJson<int>(annee),
      'dernierNumero': serializer.toJson<int>(dernierNumero),
    };
  }

  Sequence copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? serie,
    int? annee,
    int? dernierNumero,
  }) => Sequence(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    serie: serie ?? this.serie,
    annee: annee ?? this.annee,
    dernierNumero: dernierNumero ?? this.dernierNumero,
  );
  Sequence copyWithCompanion(SequencesCompanion data) {
    return Sequence(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      serie: data.serie.present ? data.serie.value : this.serie,
      annee: data.annee.present ? data.annee.value : this.annee,
      dernierNumero: data.dernierNumero.present
          ? data.dernierNumero.value
          : this.dernierNumero,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sequence(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('serie: $serie, ')
          ..write('annee: $annee, ')
          ..write('dernierNumero: $dernierNumero')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    serie,
    annee,
    dernierNumero,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sequence &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.serie == this.serie &&
          other.annee == this.annee &&
          other.dernierNumero == this.dernierNumero);
}

class SequencesCompanion extends UpdateCompanion<Sequence> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> serie;
  final Value<int> annee;
  final Value<int> dernierNumero;
  final Value<int> rowid;
  const SequencesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.serie = const Value.absent(),
    this.annee = const Value.absent(),
    this.dernierNumero = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SequencesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String serie,
    required int annee,
    this.dernierNumero = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : serie = Value(serie),
       annee = Value(annee);
  static Insertable<Sequence> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? serie,
    Expression<int>? annee,
    Expression<int>? dernierNumero,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (serie != null) 'serie': serie,
      if (annee != null) 'annee': annee,
      if (dernierNumero != null) 'dernier_numero': dernierNumero,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SequencesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? serie,
    Value<int>? annee,
    Value<int>? dernierNumero,
    Value<int>? rowid,
  }) {
    return SequencesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      serie: serie ?? this.serie,
      annee: annee ?? this.annee,
      dernierNumero: dernierNumero ?? this.dernierNumero,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (serie.present) {
      map['serie'] = Variable<String>(serie.value);
    }
    if (annee.present) {
      map['annee'] = Variable<int>(annee.value);
    }
    if (dernierNumero.present) {
      map['dernier_numero'] = Variable<int>(dernierNumero.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SequencesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('serie: $serie, ')
          ..write('annee: $annee, ')
          ..write('dernierNumero: $dernierNumero, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MethodesTarificationTable extends MethodesTarification
    with TableInfo<$MethodesTarificationTable, MethodesTarificationData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MethodesTarificationTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    version,
    definition,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'methode_tarification';
  @override
  VerificationContext validateIntegrity(
    Insertable<MethodesTarificationData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
      );
    } else if (isInserting) {
      context.missing(_definitionMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MethodesTarificationData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MethodesTarificationData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $MethodesTarificationTable createAlias(String alias) {
    return $MethodesTarificationTable(attachedDatabase, alias);
  }
}

class MethodesTarificationData extends DataClass
    implements Insertable<MethodesTarificationData> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final int version;

  /// Éléments activés et coefficients (JSON). Aucune valeur par défaut de taux ni de marge.
  final String definition;
  final bool active;
  const MethodesTarificationData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.version,
    required this.definition,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['version'] = Variable<int>(version);
    map['definition'] = Variable<String>(definition);
    map['active'] = Variable<bool>(active);
    return map;
  }

  MethodesTarificationCompanion toCompanion(bool nullToAbsent) {
    return MethodesTarificationCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      version: Value(version),
      definition: Value(definition),
      active: Value(active),
    );
  }

  factory MethodesTarificationData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MethodesTarificationData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      version: serializer.fromJson<int>(json['version']),
      definition: serializer.fromJson<String>(json['definition']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'version': serializer.toJson<int>(version),
      'definition': serializer.toJson<String>(definition),
      'active': serializer.toJson<bool>(active),
    };
  }

  MethodesTarificationData copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    int? version,
    String? definition,
    bool? active,
  }) => MethodesTarificationData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    version: version ?? this.version,
    definition: definition ?? this.definition,
    active: active ?? this.active,
  );
  MethodesTarificationData copyWithCompanion(
    MethodesTarificationCompanion data,
  ) {
    return MethodesTarificationData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      version: data.version.present ? data.version.value : this.version,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MethodesTarificationData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('version: $version, ')
          ..write('definition: $definition, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    version,
    definition,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MethodesTarificationData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.version == this.version &&
          other.definition == this.definition &&
          other.active == this.active);
}

class MethodesTarificationCompanion
    extends UpdateCompanion<MethodesTarificationData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<int> version;
  final Value<String> definition;
  final Value<bool> active;
  final Value<int> rowid;
  const MethodesTarificationCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.version = const Value.absent(),
    this.definition = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MethodesTarificationCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required int version,
    required String definition,
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       definition = Value(definition);
  static Insertable<MethodesTarificationData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<int>? version,
    Expression<String>? definition,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (version != null) 'version': version,
      if (definition != null) 'definition': definition,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MethodesTarificationCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<int>? version,
    Value<String>? definition,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return MethodesTarificationCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      version: version ?? this.version,
      definition: definition ?? this.definition,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MethodesTarificationCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('version: $version, ')
          ..write('definition: $definition, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArticlesClientTable extends ArticlesClient
    with TableInfo<$ArticlesClientTable, ArticlesClientData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArticlesClientTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client (id)',
    ),
  );
  static const VerificationMeta _designationMeta = const VerificationMeta(
    'designation',
  );
  @override
  late final GeneratedColumn<String> designation = GeneratedColumn<String>(
    'designation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matiereIdMeta = const VerificationMeta(
    'matiereId',
  );
  @override
  late final GeneratedColumn<String> matiereId = GeneratedColumn<String>(
    'matiere_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matiere (id)',
    ),
  );
  static const VerificationMeta _brutMeta = const VerificationMeta('brut');
  @override
  late final GeneratedColumn<String> brut = GeneratedColumn<String>(
    'brut',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gammeTypeMeta = const VerificationMeta(
    'gammeType',
  );
  @override
  late final GeneratedColumn<String> gammeType = GeneratedColumn<String>(
    'gamme_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoFichierMeta = const VerificationMeta(
    'photoFichier',
  );
  @override
  late final GeneratedColumn<String> photoFichier = GeneratedColumn<String>(
    'photo_fichier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    clientId,
    designation,
    reference,
    matiereId,
    brut,
    gammeType,
    photoFichier,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'article_client';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArticlesClientData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('designation')) {
      context.handle(
        _designationMeta,
        designation.isAcceptableOrUnknown(
          data['designation']!,
          _designationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_designationMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('matiere_id')) {
      context.handle(
        _matiereIdMeta,
        matiereId.isAcceptableOrUnknown(data['matiere_id']!, _matiereIdMeta),
      );
    }
    if (data.containsKey('brut')) {
      context.handle(
        _brutMeta,
        brut.isAcceptableOrUnknown(data['brut']!, _brutMeta),
      );
    }
    if (data.containsKey('gamme_type')) {
      context.handle(
        _gammeTypeMeta,
        gammeType.isAcceptableOrUnknown(data['gamme_type']!, _gammeTypeMeta),
      );
    }
    if (data.containsKey('photo_fichier')) {
      context.handle(
        _photoFichierMeta,
        photoFichier.isAcceptableOrUnknown(
          data['photo_fichier']!,
          _photoFichierMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArticlesClientData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArticlesClientData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      designation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}designation'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      matiereId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matiere_id'],
      ),
      brut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brut'],
      ),
      gammeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gamme_type'],
      ),
      photoFichier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_fichier'],
      ),
    );
  }

  @override
  $ArticlesClientTable createAlias(String alias) {
    return $ArticlesClientTable(attachedDatabase, alias);
  }
}

class ArticlesClientData extends DataClass
    implements Insertable<ArticlesClientData> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String clientId;
  final String designation;
  final String? reference;
  final String? matiereId;
  final String? brut;

  /// Gamme type (JSON : liste d'opérations) copiée dans une nouvelle pièce.
  final String? gammeType;
  final String? photoFichier;
  const ArticlesClientData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.clientId,
    required this.designation,
    this.reference,
    this.matiereId,
    this.brut,
    this.gammeType,
    this.photoFichier,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['client_id'] = Variable<String>(clientId);
    map['designation'] = Variable<String>(designation);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || matiereId != null) {
      map['matiere_id'] = Variable<String>(matiereId);
    }
    if (!nullToAbsent || brut != null) {
      map['brut'] = Variable<String>(brut);
    }
    if (!nullToAbsent || gammeType != null) {
      map['gamme_type'] = Variable<String>(gammeType);
    }
    if (!nullToAbsent || photoFichier != null) {
      map['photo_fichier'] = Variable<String>(photoFichier);
    }
    return map;
  }

  ArticlesClientCompanion toCompanion(bool nullToAbsent) {
    return ArticlesClientCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      clientId: Value(clientId),
      designation: Value(designation),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      matiereId: matiereId == null && nullToAbsent
          ? const Value.absent()
          : Value(matiereId),
      brut: brut == null && nullToAbsent ? const Value.absent() : Value(brut),
      gammeType: gammeType == null && nullToAbsent
          ? const Value.absent()
          : Value(gammeType),
      photoFichier: photoFichier == null && nullToAbsent
          ? const Value.absent()
          : Value(photoFichier),
    );
  }

  factory ArticlesClientData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArticlesClientData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      clientId: serializer.fromJson<String>(json['clientId']),
      designation: serializer.fromJson<String>(json['designation']),
      reference: serializer.fromJson<String?>(json['reference']),
      matiereId: serializer.fromJson<String?>(json['matiereId']),
      brut: serializer.fromJson<String?>(json['brut']),
      gammeType: serializer.fromJson<String?>(json['gammeType']),
      photoFichier: serializer.fromJson<String?>(json['photoFichier']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'clientId': serializer.toJson<String>(clientId),
      'designation': serializer.toJson<String>(designation),
      'reference': serializer.toJson<String?>(reference),
      'matiereId': serializer.toJson<String?>(matiereId),
      'brut': serializer.toJson<String?>(brut),
      'gammeType': serializer.toJson<String?>(gammeType),
      'photoFichier': serializer.toJson<String?>(photoFichier),
    };
  }

  ArticlesClientData copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? clientId,
    String? designation,
    Value<String?> reference = const Value.absent(),
    Value<String?> matiereId = const Value.absent(),
    Value<String?> brut = const Value.absent(),
    Value<String?> gammeType = const Value.absent(),
    Value<String?> photoFichier = const Value.absent(),
  }) => ArticlesClientData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    clientId: clientId ?? this.clientId,
    designation: designation ?? this.designation,
    reference: reference.present ? reference.value : this.reference,
    matiereId: matiereId.present ? matiereId.value : this.matiereId,
    brut: brut.present ? brut.value : this.brut,
    gammeType: gammeType.present ? gammeType.value : this.gammeType,
    photoFichier: photoFichier.present ? photoFichier.value : this.photoFichier,
  );
  ArticlesClientData copyWithCompanion(ArticlesClientCompanion data) {
    return ArticlesClientData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      designation: data.designation.present
          ? data.designation.value
          : this.designation,
      reference: data.reference.present ? data.reference.value : this.reference,
      matiereId: data.matiereId.present ? data.matiereId.value : this.matiereId,
      brut: data.brut.present ? data.brut.value : this.brut,
      gammeType: data.gammeType.present ? data.gammeType.value : this.gammeType,
      photoFichier: data.photoFichier.present
          ? data.photoFichier.value
          : this.photoFichier,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesClientData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('clientId: $clientId, ')
          ..write('designation: $designation, ')
          ..write('reference: $reference, ')
          ..write('matiereId: $matiereId, ')
          ..write('brut: $brut, ')
          ..write('gammeType: $gammeType, ')
          ..write('photoFichier: $photoFichier')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    clientId,
    designation,
    reference,
    matiereId,
    brut,
    gammeType,
    photoFichier,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArticlesClientData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.clientId == this.clientId &&
          other.designation == this.designation &&
          other.reference == this.reference &&
          other.matiereId == this.matiereId &&
          other.brut == this.brut &&
          other.gammeType == this.gammeType &&
          other.photoFichier == this.photoFichier);
}

class ArticlesClientCompanion extends UpdateCompanion<ArticlesClientData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> clientId;
  final Value<String> designation;
  final Value<String?> reference;
  final Value<String?> matiereId;
  final Value<String?> brut;
  final Value<String?> gammeType;
  final Value<String?> photoFichier;
  final Value<int> rowid;
  const ArticlesClientCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.clientId = const Value.absent(),
    this.designation = const Value.absent(),
    this.reference = const Value.absent(),
    this.matiereId = const Value.absent(),
    this.brut = const Value.absent(),
    this.gammeType = const Value.absent(),
    this.photoFichier = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticlesClientCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String clientId,
    required String designation,
    this.reference = const Value.absent(),
    this.matiereId = const Value.absent(),
    this.brut = const Value.absent(),
    this.gammeType = const Value.absent(),
    this.photoFichier = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       designation = Value(designation);
  static Insertable<ArticlesClientData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? clientId,
    Expression<String>? designation,
    Expression<String>? reference,
    Expression<String>? matiereId,
    Expression<String>? brut,
    Expression<String>? gammeType,
    Expression<String>? photoFichier,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (clientId != null) 'client_id': clientId,
      if (designation != null) 'designation': designation,
      if (reference != null) 'reference': reference,
      if (matiereId != null) 'matiere_id': matiereId,
      if (brut != null) 'brut': brut,
      if (gammeType != null) 'gamme_type': gammeType,
      if (photoFichier != null) 'photo_fichier': photoFichier,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticlesClientCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? clientId,
    Value<String>? designation,
    Value<String?>? reference,
    Value<String?>? matiereId,
    Value<String?>? brut,
    Value<String?>? gammeType,
    Value<String?>? photoFichier,
    Value<int>? rowid,
  }) {
    return ArticlesClientCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      clientId: clientId ?? this.clientId,
      designation: designation ?? this.designation,
      reference: reference ?? this.reference,
      matiereId: matiereId ?? this.matiereId,
      brut: brut ?? this.brut,
      gammeType: gammeType ?? this.gammeType,
      photoFichier: photoFichier ?? this.photoFichier,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (designation.present) {
      map['designation'] = Variable<String>(designation.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (matiereId.present) {
      map['matiere_id'] = Variable<String>(matiereId.value);
    }
    if (brut.present) {
      map['brut'] = Variable<String>(brut.value);
    }
    if (gammeType.present) {
      map['gamme_type'] = Variable<String>(gammeType.value);
    }
    if (photoFichier.present) {
      map['photo_fichier'] = Variable<String>(photoFichier.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesClientCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('clientId: $clientId, ')
          ..write('designation: $designation, ')
          ..write('reference: $reference, ')
          ..write('matiereId: $matiereId, ')
          ..write('brut: $brut, ')
          ..write('gammeType: $gammeType, ')
          ..write('photoFichier: $photoFichier, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlansTable extends Plans with TableInfo<$PlansTable, Plan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _articleClientIdMeta = const VerificationMeta(
    'articleClientId',
  );
  @override
  late final GeneratedColumn<String> articleClientId = GeneratedColumn<String>(
    'article_client_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES article_client (id)',
    ),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nomOriginalMeta = const VerificationMeta(
    'nomOriginal',
  );
  @override
  late final GeneratedColumn<String> nomOriginal = GeneratedColumn<String>(
    'nom_original',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fichierMeta = const VerificationMeta(
    'fichier',
  );
  @override
  late final GeneratedColumn<String> fichier = GeneratedColumn<String>(
    'fichier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeFichierMeta = const VerificationMeta(
    'typeFichier',
  );
  @override
  late final GeneratedColumn<String> typeFichier = GeneratedColumn<String>(
    'type_fichier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miniatureMeta = const VerificationMeta(
    'miniature',
  );
  @override
  late final GeneratedColumn<String> miniature = GeneratedColumn<String>(
    'miniature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _indiceMeta = const VerificationMeta('indice');
  @override
  late final GeneratedColumn<String> indice = GeneratedColumn<String>(
    'indice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('A'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    articleClientId,
    pieceId,
    nomOriginal,
    fichier,
    typeFichier,
    miniature,
    indice,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan';
  @override
  VerificationContext validateIntegrity(
    Insertable<Plan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('article_client_id')) {
      context.handle(
        _articleClientIdMeta,
        articleClientId.isAcceptableOrUnknown(
          data['article_client_id']!,
          _articleClientIdMeta,
        ),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    }
    if (data.containsKey('nom_original')) {
      context.handle(
        _nomOriginalMeta,
        nomOriginal.isAcceptableOrUnknown(
          data['nom_original']!,
          _nomOriginalMeta,
        ),
      );
    }
    if (data.containsKey('fichier')) {
      context.handle(
        _fichierMeta,
        fichier.isAcceptableOrUnknown(data['fichier']!, _fichierMeta),
      );
    } else if (isInserting) {
      context.missing(_fichierMeta);
    }
    if (data.containsKey('type_fichier')) {
      context.handle(
        _typeFichierMeta,
        typeFichier.isAcceptableOrUnknown(
          data['type_fichier']!,
          _typeFichierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_typeFichierMeta);
    }
    if (data.containsKey('miniature')) {
      context.handle(
        _miniatureMeta,
        miniature.isAcceptableOrUnknown(data['miniature']!, _miniatureMeta),
      );
    }
    if (data.containsKey('indice')) {
      context.handle(
        _indiceMeta,
        indice.isAcceptableOrUnknown(data['indice']!, _indiceMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Plan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Plan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      articleClientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_client_id'],
      ),
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      ),
      nomOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_original'],
      ),
      fichier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fichier'],
      )!,
      typeFichier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_fichier'],
      )!,
      miniature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}miniature'],
      ),
      indice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}indice'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $PlansTable createAlias(String alias) {
    return $PlansTable(attachedDatabase, alias);
  }
}

class Plan extends DataClass implements Insertable<Plan> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String? articleClientId;

  /// Pièce à laquelle le fichier a été joint (v3). Les fichiers CAO restent attachés à la pièce
  /// sans devenir son plan affiché.
  final String? pieceId;

  /// Nom du fichier tel qu'il a été choisi (v3), pour l'export et le téléchargement.
  final String? nomOriginal;

  /// Chemin relatif du fichier dans le dossier des plans (hors base de données).
  final String fichier;

  /// `pdf`, `image` ou `cao` (DXF, DWG, STEP… : à ouvrir avec le logiciel du PC).
  final String typeFichier;
  final String? miniature;
  final String indice;
  final DateTime date;
  const Plan({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    this.articleClientId,
    this.pieceId,
    this.nomOriginal,
    required this.fichier,
    required this.typeFichier,
    this.miniature,
    required this.indice,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    if (!nullToAbsent || articleClientId != null) {
      map['article_client_id'] = Variable<String>(articleClientId);
    }
    if (!nullToAbsent || pieceId != null) {
      map['piece_id'] = Variable<String>(pieceId);
    }
    if (!nullToAbsent || nomOriginal != null) {
      map['nom_original'] = Variable<String>(nomOriginal);
    }
    map['fichier'] = Variable<String>(fichier);
    map['type_fichier'] = Variable<String>(typeFichier);
    if (!nullToAbsent || miniature != null) {
      map['miniature'] = Variable<String>(miniature);
    }
    map['indice'] = Variable<String>(indice);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  PlansCompanion toCompanion(bool nullToAbsent) {
    return PlansCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      articleClientId: articleClientId == null && nullToAbsent
          ? const Value.absent()
          : Value(articleClientId),
      pieceId: pieceId == null && nullToAbsent
          ? const Value.absent()
          : Value(pieceId),
      nomOriginal: nomOriginal == null && nullToAbsent
          ? const Value.absent()
          : Value(nomOriginal),
      fichier: Value(fichier),
      typeFichier: Value(typeFichier),
      miniature: miniature == null && nullToAbsent
          ? const Value.absent()
          : Value(miniature),
      indice: Value(indice),
      date: Value(date),
    );
  }

  factory Plan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Plan(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      articleClientId: serializer.fromJson<String?>(json['articleClientId']),
      pieceId: serializer.fromJson<String?>(json['pieceId']),
      nomOriginal: serializer.fromJson<String?>(json['nomOriginal']),
      fichier: serializer.fromJson<String>(json['fichier']),
      typeFichier: serializer.fromJson<String>(json['typeFichier']),
      miniature: serializer.fromJson<String?>(json['miniature']),
      indice: serializer.fromJson<String>(json['indice']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'articleClientId': serializer.toJson<String?>(articleClientId),
      'pieceId': serializer.toJson<String?>(pieceId),
      'nomOriginal': serializer.toJson<String?>(nomOriginal),
      'fichier': serializer.toJson<String>(fichier),
      'typeFichier': serializer.toJson<String>(typeFichier),
      'miniature': serializer.toJson<String?>(miniature),
      'indice': serializer.toJson<String>(indice),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Plan copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    Value<String?> articleClientId = const Value.absent(),
    Value<String?> pieceId = const Value.absent(),
    Value<String?> nomOriginal = const Value.absent(),
    String? fichier,
    String? typeFichier,
    Value<String?> miniature = const Value.absent(),
    String? indice,
    DateTime? date,
  }) => Plan(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    articleClientId: articleClientId.present
        ? articleClientId.value
        : this.articleClientId,
    pieceId: pieceId.present ? pieceId.value : this.pieceId,
    nomOriginal: nomOriginal.present ? nomOriginal.value : this.nomOriginal,
    fichier: fichier ?? this.fichier,
    typeFichier: typeFichier ?? this.typeFichier,
    miniature: miniature.present ? miniature.value : this.miniature,
    indice: indice ?? this.indice,
    date: date ?? this.date,
  );
  Plan copyWithCompanion(PlansCompanion data) {
    return Plan(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      articleClientId: data.articleClientId.present
          ? data.articleClientId.value
          : this.articleClientId,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      nomOriginal: data.nomOriginal.present
          ? data.nomOriginal.value
          : this.nomOriginal,
      fichier: data.fichier.present ? data.fichier.value : this.fichier,
      typeFichier: data.typeFichier.present
          ? data.typeFichier.value
          : this.typeFichier,
      miniature: data.miniature.present ? data.miniature.value : this.miniature,
      indice: data.indice.present ? data.indice.value : this.indice,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Plan(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('articleClientId: $articleClientId, ')
          ..write('pieceId: $pieceId, ')
          ..write('nomOriginal: $nomOriginal, ')
          ..write('fichier: $fichier, ')
          ..write('typeFichier: $typeFichier, ')
          ..write('miniature: $miniature, ')
          ..write('indice: $indice, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    articleClientId,
    pieceId,
    nomOriginal,
    fichier,
    typeFichier,
    miniature,
    indice,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Plan &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.articleClientId == this.articleClientId &&
          other.pieceId == this.pieceId &&
          other.nomOriginal == this.nomOriginal &&
          other.fichier == this.fichier &&
          other.typeFichier == this.typeFichier &&
          other.miniature == this.miniature &&
          other.indice == this.indice &&
          other.date == this.date);
}

class PlansCompanion extends UpdateCompanion<Plan> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String?> articleClientId;
  final Value<String?> pieceId;
  final Value<String?> nomOriginal;
  final Value<String> fichier;
  final Value<String> typeFichier;
  final Value<String?> miniature;
  final Value<String> indice;
  final Value<DateTime> date;
  final Value<int> rowid;
  const PlansCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.articleClientId = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.nomOriginal = const Value.absent(),
    this.fichier = const Value.absent(),
    this.typeFichier = const Value.absent(),
    this.miniature = const Value.absent(),
    this.indice = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlansCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.articleClientId = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.nomOriginal = const Value.absent(),
    required String fichier,
    required String typeFichier,
    this.miniature = const Value.absent(),
    this.indice = const Value.absent(),
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : fichier = Value(fichier),
       typeFichier = Value(typeFichier),
       date = Value(date);
  static Insertable<Plan> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? articleClientId,
    Expression<String>? pieceId,
    Expression<String>? nomOriginal,
    Expression<String>? fichier,
    Expression<String>? typeFichier,
    Expression<String>? miniature,
    Expression<String>? indice,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (articleClientId != null) 'article_client_id': articleClientId,
      if (pieceId != null) 'piece_id': pieceId,
      if (nomOriginal != null) 'nom_original': nomOriginal,
      if (fichier != null) 'fichier': fichier,
      if (typeFichier != null) 'type_fichier': typeFichier,
      if (miniature != null) 'miniature': miniature,
      if (indice != null) 'indice': indice,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlansCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String?>? articleClientId,
    Value<String?>? pieceId,
    Value<String?>? nomOriginal,
    Value<String>? fichier,
    Value<String>? typeFichier,
    Value<String?>? miniature,
    Value<String>? indice,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return PlansCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      articleClientId: articleClientId ?? this.articleClientId,
      pieceId: pieceId ?? this.pieceId,
      nomOriginal: nomOriginal ?? this.nomOriginal,
      fichier: fichier ?? this.fichier,
      typeFichier: typeFichier ?? this.typeFichier,
      miniature: miniature ?? this.miniature,
      indice: indice ?? this.indice,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (articleClientId.present) {
      map['article_client_id'] = Variable<String>(articleClientId.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (nomOriginal.present) {
      map['nom_original'] = Variable<String>(nomOriginal.value);
    }
    if (fichier.present) {
      map['fichier'] = Variable<String>(fichier.value);
    }
    if (typeFichier.present) {
      map['type_fichier'] = Variable<String>(typeFichier.value);
    }
    if (miniature.present) {
      map['miniature'] = Variable<String>(miniature.value);
    }
    if (indice.present) {
      map['indice'] = Variable<String>(indice.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlansCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('articleClientId: $articleClientId, ')
          ..write('pieceId: $pieceId, ')
          ..write('nomOriginal: $nomOriginal, ')
          ..write('fichier: $fichier, ')
          ..write('typeFichier: $typeFichier, ')
          ..write('miniature: $miniature, ')
          ..write('indice: $indice, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommandesTable extends Commandes
    with TableInfo<$CommandesTable, Commande> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommandesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _numeroProvisoireMeta = const VerificationMeta(
    'numeroProvisoire',
  );
  @override
  late final GeneratedColumn<String> numeroProvisoire = GeneratedColumn<String>(
    'numero_provisoire',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client (id)',
    ),
  );
  static const VerificationMeta _contactIdMeta = const VerificationMeta(
    'contactId',
  );
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
    'contact_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client_contact (id)',
    ),
  );
  static const VerificationMeta _dateCommandeMeta = const VerificationMeta(
    'dateCommande',
  );
  @override
  late final GeneratedColumn<DateTime> dateCommande = GeneratedColumn<DateTime>(
    'date_commande',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _delaiMeta = const VerificationMeta('delai');
  @override
  late final GeneratedColumn<DateTime> delai = GeneratedColumn<DateTime>(
    'delai',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matiereClientMeta = const VerificationMeta(
    'matiereClient',
  );
  @override
  late final GeneratedColumn<bool> matiereClient = GeneratedColumn<bool>(
    'matiere_client',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("matiere_client" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _motifAnnulationMeta = const VerificationMeta(
    'motifAnnulation',
  );
  @override
  late final GeneratedColumn<String> motifAnnulation = GeneratedColumn<String>(
    'motif_annulation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creeParIdMeta = const VerificationMeta(
    'creeParId',
  );
  @override
  late final GeneratedColumn<String> creeParId = GeneratedColumn<String>(
    'cree_par_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numero,
    numeroProvisoire,
    clientId,
    contactId,
    dateCommande,
    delai,
    matiereClient,
    statut,
    motifAnnulation,
    creeParId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commande';
  @override
  VerificationContext validateIntegrity(
    Insertable<Commande> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    }
    if (data.containsKey('numero_provisoire')) {
      context.handle(
        _numeroProvisoireMeta,
        numeroProvisoire.isAcceptableOrUnknown(
          data['numero_provisoire']!,
          _numeroProvisoireMeta,
        ),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(
        _contactIdMeta,
        contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta),
      );
    }
    if (data.containsKey('date_commande')) {
      context.handle(
        _dateCommandeMeta,
        dateCommande.isAcceptableOrUnknown(
          data['date_commande']!,
          _dateCommandeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateCommandeMeta);
    }
    if (data.containsKey('delai')) {
      context.handle(
        _delaiMeta,
        delai.isAcceptableOrUnknown(data['delai']!, _delaiMeta),
      );
    } else if (isInserting) {
      context.missing(_delaiMeta);
    }
    if (data.containsKey('matiere_client')) {
      context.handle(
        _matiereClientMeta,
        matiereClient.isAcceptableOrUnknown(
          data['matiere_client']!,
          _matiereClientMeta,
        ),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    if (data.containsKey('motif_annulation')) {
      context.handle(
        _motifAnnulationMeta,
        motifAnnulation.isAcceptableOrUnknown(
          data['motif_annulation']!,
          _motifAnnulationMeta,
        ),
      );
    }
    if (data.containsKey('cree_par_id')) {
      context.handle(
        _creeParIdMeta,
        creeParId.isAcceptableOrUnknown(data['cree_par_id']!, _creeParIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Commande map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Commande(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      ),
      numeroProvisoire: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_provisoire'],
      ),
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      contactId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_id'],
      ),
      dateCommande: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_commande'],
      )!,
      delai: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}delai'],
      )!,
      matiereClient: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}matiere_client'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
      motifAnnulation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif_annulation'],
      ),
      creeParId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cree_par_id'],
      ),
    );
  }

  @override
  $CommandesTable createAlias(String alias) {
    return $CommandesTable(attachedDatabase, alias);
  }
}

class Commande extends DataClass implements Insertable<Commande> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;

  /// Numéro définitif (CMD-2026-00123), attribué par le Serveur uniquement.
  final String? numero;

  /// Numéro provisoire d'une commande créée hors ligne.
  final String? numeroProvisoire;
  final String clientId;
  final String? contactId;
  final DateTime dateCommande;
  final DateTime delai;

  /// Matière fournie par le client : Achats est sauté et la matière n'est pas comptée.
  final bool matiereClient;

  /// `active`, `modifiee`, `annulee`.
  final String statut;
  final String? motifAnnulation;
  final String? creeParId;
  const Commande({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    this.numero,
    this.numeroProvisoire,
    required this.clientId,
    this.contactId,
    required this.dateCommande,
    required this.delai,
    required this.matiereClient,
    required this.statut,
    this.motifAnnulation,
    this.creeParId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    if (!nullToAbsent || numero != null) {
      map['numero'] = Variable<String>(numero);
    }
    if (!nullToAbsent || numeroProvisoire != null) {
      map['numero_provisoire'] = Variable<String>(numeroProvisoire);
    }
    map['client_id'] = Variable<String>(clientId);
    if (!nullToAbsent || contactId != null) {
      map['contact_id'] = Variable<String>(contactId);
    }
    map['date_commande'] = Variable<DateTime>(dateCommande);
    map['delai'] = Variable<DateTime>(delai);
    map['matiere_client'] = Variable<bool>(matiereClient);
    map['statut'] = Variable<String>(statut);
    if (!nullToAbsent || motifAnnulation != null) {
      map['motif_annulation'] = Variable<String>(motifAnnulation);
    }
    if (!nullToAbsent || creeParId != null) {
      map['cree_par_id'] = Variable<String>(creeParId);
    }
    return map;
  }

  CommandesCompanion toCompanion(bool nullToAbsent) {
    return CommandesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      numero: numero == null && nullToAbsent
          ? const Value.absent()
          : Value(numero),
      numeroProvisoire: numeroProvisoire == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroProvisoire),
      clientId: Value(clientId),
      contactId: contactId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactId),
      dateCommande: Value(dateCommande),
      delai: Value(delai),
      matiereClient: Value(matiereClient),
      statut: Value(statut),
      motifAnnulation: motifAnnulation == null && nullToAbsent
          ? const Value.absent()
          : Value(motifAnnulation),
      creeParId: creeParId == null && nullToAbsent
          ? const Value.absent()
          : Value(creeParId),
    );
  }

  factory Commande.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Commande(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      numero: serializer.fromJson<String?>(json['numero']),
      numeroProvisoire: serializer.fromJson<String?>(json['numeroProvisoire']),
      clientId: serializer.fromJson<String>(json['clientId']),
      contactId: serializer.fromJson<String?>(json['contactId']),
      dateCommande: serializer.fromJson<DateTime>(json['dateCommande']),
      delai: serializer.fromJson<DateTime>(json['delai']),
      matiereClient: serializer.fromJson<bool>(json['matiereClient']),
      statut: serializer.fromJson<String>(json['statut']),
      motifAnnulation: serializer.fromJson<String?>(json['motifAnnulation']),
      creeParId: serializer.fromJson<String?>(json['creeParId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'numero': serializer.toJson<String?>(numero),
      'numeroProvisoire': serializer.toJson<String?>(numeroProvisoire),
      'clientId': serializer.toJson<String>(clientId),
      'contactId': serializer.toJson<String?>(contactId),
      'dateCommande': serializer.toJson<DateTime>(dateCommande),
      'delai': serializer.toJson<DateTime>(delai),
      'matiereClient': serializer.toJson<bool>(matiereClient),
      'statut': serializer.toJson<String>(statut),
      'motifAnnulation': serializer.toJson<String?>(motifAnnulation),
      'creeParId': serializer.toJson<String?>(creeParId),
    };
  }

  Commande copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    Value<String?> numero = const Value.absent(),
    Value<String?> numeroProvisoire = const Value.absent(),
    String? clientId,
    Value<String?> contactId = const Value.absent(),
    DateTime? dateCommande,
    DateTime? delai,
    bool? matiereClient,
    String? statut,
    Value<String?> motifAnnulation = const Value.absent(),
    Value<String?> creeParId = const Value.absent(),
  }) => Commande(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    numero: numero.present ? numero.value : this.numero,
    numeroProvisoire: numeroProvisoire.present
        ? numeroProvisoire.value
        : this.numeroProvisoire,
    clientId: clientId ?? this.clientId,
    contactId: contactId.present ? contactId.value : this.contactId,
    dateCommande: dateCommande ?? this.dateCommande,
    delai: delai ?? this.delai,
    matiereClient: matiereClient ?? this.matiereClient,
    statut: statut ?? this.statut,
    motifAnnulation: motifAnnulation.present
        ? motifAnnulation.value
        : this.motifAnnulation,
    creeParId: creeParId.present ? creeParId.value : this.creeParId,
  );
  Commande copyWithCompanion(CommandesCompanion data) {
    return Commande(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      numero: data.numero.present ? data.numero.value : this.numero,
      numeroProvisoire: data.numeroProvisoire.present
          ? data.numeroProvisoire.value
          : this.numeroProvisoire,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      dateCommande: data.dateCommande.present
          ? data.dateCommande.value
          : this.dateCommande,
      delai: data.delai.present ? data.delai.value : this.delai,
      matiereClient: data.matiereClient.present
          ? data.matiereClient.value
          : this.matiereClient,
      statut: data.statut.present ? data.statut.value : this.statut,
      motifAnnulation: data.motifAnnulation.present
          ? data.motifAnnulation.value
          : this.motifAnnulation,
      creeParId: data.creeParId.present ? data.creeParId.value : this.creeParId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Commande(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numero: $numero, ')
          ..write('numeroProvisoire: $numeroProvisoire, ')
          ..write('clientId: $clientId, ')
          ..write('contactId: $contactId, ')
          ..write('dateCommande: $dateCommande, ')
          ..write('delai: $delai, ')
          ..write('matiereClient: $matiereClient, ')
          ..write('statut: $statut, ')
          ..write('motifAnnulation: $motifAnnulation, ')
          ..write('creeParId: $creeParId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numero,
    numeroProvisoire,
    clientId,
    contactId,
    dateCommande,
    delai,
    matiereClient,
    statut,
    motifAnnulation,
    creeParId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Commande &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.numero == this.numero &&
          other.numeroProvisoire == this.numeroProvisoire &&
          other.clientId == this.clientId &&
          other.contactId == this.contactId &&
          other.dateCommande == this.dateCommande &&
          other.delai == this.delai &&
          other.matiereClient == this.matiereClient &&
          other.statut == this.statut &&
          other.motifAnnulation == this.motifAnnulation &&
          other.creeParId == this.creeParId);
}

class CommandesCompanion extends UpdateCompanion<Commande> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String?> numero;
  final Value<String?> numeroProvisoire;
  final Value<String> clientId;
  final Value<String?> contactId;
  final Value<DateTime> dateCommande;
  final Value<DateTime> delai;
  final Value<bool> matiereClient;
  final Value<String> statut;
  final Value<String?> motifAnnulation;
  final Value<String?> creeParId;
  final Value<int> rowid;
  const CommandesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.numero = const Value.absent(),
    this.numeroProvisoire = const Value.absent(),
    this.clientId = const Value.absent(),
    this.contactId = const Value.absent(),
    this.dateCommande = const Value.absent(),
    this.delai = const Value.absent(),
    this.matiereClient = const Value.absent(),
    this.statut = const Value.absent(),
    this.motifAnnulation = const Value.absent(),
    this.creeParId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommandesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.numero = const Value.absent(),
    this.numeroProvisoire = const Value.absent(),
    required String clientId,
    this.contactId = const Value.absent(),
    required DateTime dateCommande,
    required DateTime delai,
    this.matiereClient = const Value.absent(),
    this.statut = const Value.absent(),
    this.motifAnnulation = const Value.absent(),
    this.creeParId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       dateCommande = Value(dateCommande),
       delai = Value(delai);
  static Insertable<Commande> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? numero,
    Expression<String>? numeroProvisoire,
    Expression<String>? clientId,
    Expression<String>? contactId,
    Expression<DateTime>? dateCommande,
    Expression<DateTime>? delai,
    Expression<bool>? matiereClient,
    Expression<String>? statut,
    Expression<String>? motifAnnulation,
    Expression<String>? creeParId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (numero != null) 'numero': numero,
      if (numeroProvisoire != null) 'numero_provisoire': numeroProvisoire,
      if (clientId != null) 'client_id': clientId,
      if (contactId != null) 'contact_id': contactId,
      if (dateCommande != null) 'date_commande': dateCommande,
      if (delai != null) 'delai': delai,
      if (matiereClient != null) 'matiere_client': matiereClient,
      if (statut != null) 'statut': statut,
      if (motifAnnulation != null) 'motif_annulation': motifAnnulation,
      if (creeParId != null) 'cree_par_id': creeParId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommandesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String?>? numero,
    Value<String?>? numeroProvisoire,
    Value<String>? clientId,
    Value<String?>? contactId,
    Value<DateTime>? dateCommande,
    Value<DateTime>? delai,
    Value<bool>? matiereClient,
    Value<String>? statut,
    Value<String?>? motifAnnulation,
    Value<String?>? creeParId,
    Value<int>? rowid,
  }) {
    return CommandesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      numero: numero ?? this.numero,
      numeroProvisoire: numeroProvisoire ?? this.numeroProvisoire,
      clientId: clientId ?? this.clientId,
      contactId: contactId ?? this.contactId,
      dateCommande: dateCommande ?? this.dateCommande,
      delai: delai ?? this.delai,
      matiereClient: matiereClient ?? this.matiereClient,
      statut: statut ?? this.statut,
      motifAnnulation: motifAnnulation ?? this.motifAnnulation,
      creeParId: creeParId ?? this.creeParId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (numeroProvisoire.present) {
      map['numero_provisoire'] = Variable<String>(numeroProvisoire.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (dateCommande.present) {
      map['date_commande'] = Variable<DateTime>(dateCommande.value);
    }
    if (delai.present) {
      map['delai'] = Variable<DateTime>(delai.value);
    }
    if (matiereClient.present) {
      map['matiere_client'] = Variable<bool>(matiereClient.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (motifAnnulation.present) {
      map['motif_annulation'] = Variable<String>(motifAnnulation.value);
    }
    if (creeParId.present) {
      map['cree_par_id'] = Variable<String>(creeParId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommandesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numero: $numero, ')
          ..write('numeroProvisoire: $numeroProvisoire, ')
          ..write('clientId: $clientId, ')
          ..write('contactId: $contactId, ')
          ..write('dateCommande: $dateCommande, ')
          ..write('delai: $delai, ')
          ..write('matiereClient: $matiereClient, ')
          ..write('statut: $statut, ')
          ..write('motifAnnulation: $motifAnnulation, ')
          ..write('creeParId: $creeParId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PiecesTable extends Pieces with TableInfo<$PiecesTable, Piece> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PiecesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _commandeIdMeta = const VerificationMeta(
    'commandeId',
  );
  @override
  late final GeneratedColumn<String> commandeId = GeneratedColumn<String>(
    'commande_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES commande (id)',
    ),
  );
  static const VerificationMeta _ligneMeta = const VerificationMeta('ligne');
  @override
  late final GeneratedColumn<int> ligne = GeneratedColumn<int>(
    'ligne',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _articleClientIdMeta = const VerificationMeta(
    'articleClientId',
  );
  @override
  late final GeneratedColumn<String> articleClientId = GeneratedColumn<String>(
    'article_client_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES article_client (id)',
    ),
  );
  static const VerificationMeta _designationMeta = const VerificationMeta(
    'designation',
  );
  @override
  late final GeneratedColumn<String> designation = GeneratedColumn<String>(
    'designation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etapeActuelleMeta = const VerificationMeta(
    'etapeActuelle',
  );
  @override
  late final GeneratedColumn<String> etapeActuelle = GeneratedColumn<String>(
    'etape_actuelle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('commande'),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES "plan" (id)',
    ),
  );
  static const VerificationMeta _photoFichierMeta = const VerificationMeta(
    'photoFichier',
  );
  @override
  late final GeneratedColumn<String> photoFichier = GeneratedColumn<String>(
    'photo_fichier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matiereIdMeta = const VerificationMeta(
    'matiereId',
  );
  @override
  late final GeneratedColumn<String> matiereId = GeneratedColumn<String>(
    'matiere_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matiere (id)',
    ),
  );
  static const VerificationMeta _brutMeta = const VerificationMeta('brut');
  @override
  late final GeneratedColumn<String> brut = GeneratedColumn<String>(
    'brut',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matiereDisponibleMeta = const VerificationMeta(
    'matiereDisponible',
  );
  @override
  late final GeneratedColumn<bool> matiereDisponible = GeneratedColumn<bool>(
    'matiere_disponible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("matiere_disponible" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _prioriteMeta = const VerificationMeta(
    'priorite',
  );
  @override
  late final GeneratedColumn<String> priorite = GeneratedColumn<String>(
    'priorite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normale'),
  );
  static const VerificationMeta _modeControleMeta = const VerificationMeta(
    'modeControle',
  );
  @override
  late final GeneratedColumn<String> modeControle = GeneratedColumn<String>(
    'mode_controle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('100'),
  );
  static const VerificationMeta _tempsNonSaisiMeta = const VerificationMeta(
    'tempsNonSaisi',
  );
  @override
  late final GeneratedColumn<bool> tempsNonSaisi = GeneratedColumn<bool>(
    'temps_non_saisi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("temps_non_saisi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _quantiteFaiteMeta = const VerificationMeta(
    'quantiteFaite',
  );
  @override
  late final GeneratedColumn<int> quantiteFaite = GeneratedColumn<int>(
    'quantite_faite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quantiteAccepteeMeta = const VerificationMeta(
    'quantiteAcceptee',
  );
  @override
  late final GeneratedColumn<int> quantiteAcceptee = GeneratedColumn<int>(
    'quantite_acceptee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quantiteLivreeMeta = const VerificationMeta(
    'quantiteLivree',
  );
  @override
  late final GeneratedColumn<int> quantiteLivree = GeneratedColumn<int>(
    'quantite_livree',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _prixFinalMeta = const VerificationMeta(
    'prixFinal',
  );
  @override
  late final GeneratedColumn<double> prixFinal = GeneratedColumn<double>(
    'prix_final',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numero,
    commandeId,
    ligne,
    articleClientId,
    designation,
    reference,
    quantite,
    etapeActuelle,
    planId,
    photoFichier,
    matiereId,
    brut,
    matiereDisponible,
    priorite,
    modeControle,
    tempsNonSaisi,
    quantiteFaite,
    quantiteAcceptee,
    quantiteLivree,
    prixFinal,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'piece';
  @override
  VerificationContext validateIntegrity(
    Insertable<Piece> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    }
    if (data.containsKey('commande_id')) {
      context.handle(
        _commandeIdMeta,
        commandeId.isAcceptableOrUnknown(data['commande_id']!, _commandeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandeIdMeta);
    }
    if (data.containsKey('ligne')) {
      context.handle(
        _ligneMeta,
        ligne.isAcceptableOrUnknown(data['ligne']!, _ligneMeta),
      );
    } else if (isInserting) {
      context.missing(_ligneMeta);
    }
    if (data.containsKey('article_client_id')) {
      context.handle(
        _articleClientIdMeta,
        articleClientId.isAcceptableOrUnknown(
          data['article_client_id']!,
          _articleClientIdMeta,
        ),
      );
    }
    if (data.containsKey('designation')) {
      context.handle(
        _designationMeta,
        designation.isAcceptableOrUnknown(
          data['designation']!,
          _designationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_designationMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('etape_actuelle')) {
      context.handle(
        _etapeActuelleMeta,
        etapeActuelle.isAcceptableOrUnknown(
          data['etape_actuelle']!,
          _etapeActuelleMeta,
        ),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    }
    if (data.containsKey('photo_fichier')) {
      context.handle(
        _photoFichierMeta,
        photoFichier.isAcceptableOrUnknown(
          data['photo_fichier']!,
          _photoFichierMeta,
        ),
      );
    }
    if (data.containsKey('matiere_id')) {
      context.handle(
        _matiereIdMeta,
        matiereId.isAcceptableOrUnknown(data['matiere_id']!, _matiereIdMeta),
      );
    }
    if (data.containsKey('brut')) {
      context.handle(
        _brutMeta,
        brut.isAcceptableOrUnknown(data['brut']!, _brutMeta),
      );
    }
    if (data.containsKey('matiere_disponible')) {
      context.handle(
        _matiereDisponibleMeta,
        matiereDisponible.isAcceptableOrUnknown(
          data['matiere_disponible']!,
          _matiereDisponibleMeta,
        ),
      );
    }
    if (data.containsKey('priorite')) {
      context.handle(
        _prioriteMeta,
        priorite.isAcceptableOrUnknown(data['priorite']!, _prioriteMeta),
      );
    }
    if (data.containsKey('mode_controle')) {
      context.handle(
        _modeControleMeta,
        modeControle.isAcceptableOrUnknown(
          data['mode_controle']!,
          _modeControleMeta,
        ),
      );
    }
    if (data.containsKey('temps_non_saisi')) {
      context.handle(
        _tempsNonSaisiMeta,
        tempsNonSaisi.isAcceptableOrUnknown(
          data['temps_non_saisi']!,
          _tempsNonSaisiMeta,
        ),
      );
    }
    if (data.containsKey('quantite_faite')) {
      context.handle(
        _quantiteFaiteMeta,
        quantiteFaite.isAcceptableOrUnknown(
          data['quantite_faite']!,
          _quantiteFaiteMeta,
        ),
      );
    }
    if (data.containsKey('quantite_acceptee')) {
      context.handle(
        _quantiteAccepteeMeta,
        quantiteAcceptee.isAcceptableOrUnknown(
          data['quantite_acceptee']!,
          _quantiteAccepteeMeta,
        ),
      );
    }
    if (data.containsKey('quantite_livree')) {
      context.handle(
        _quantiteLivreeMeta,
        quantiteLivree.isAcceptableOrUnknown(
          data['quantite_livree']!,
          _quantiteLivreeMeta,
        ),
      );
    }
    if (data.containsKey('prix_final')) {
      context.handle(
        _prixFinalMeta,
        prixFinal.isAcceptableOrUnknown(data['prix_final']!, _prixFinalMeta),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Piece map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Piece(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      ),
      commandeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}commande_id'],
      )!,
      ligne: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ligne'],
      )!,
      articleClientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_client_id'],
      ),
      designation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}designation'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      etapeActuelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etape_actuelle'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      ),
      photoFichier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_fichier'],
      ),
      matiereId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matiere_id'],
      ),
      brut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brut'],
      ),
      matiereDisponible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}matiere_disponible'],
      )!,
      priorite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priorite'],
      )!,
      modeControle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode_controle'],
      )!,
      tempsNonSaisi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}temps_non_saisi'],
      )!,
      quantiteFaite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_faite'],
      )!,
      quantiteAcceptee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_acceptee'],
      )!,
      quantiteLivree: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_livree'],
      )!,
      prixFinal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_final'],
      ),
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $PiecesTable createAlias(String alias) {
    return $PiecesTable(attachedDatabase, alias);
  }
}

class Piece extends DataClass implements Insertable<Piece> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;

  /// CMD-2026-00123-02 (null tant que la commande a un numéro provisoire).
  final String? numero;
  final String commandeId;
  final int ligne;
  final String? articleClientId;
  final String designation;
  final String? reference;

  /// Quantité commandée (pièces).
  final int quantite;

  /// Code de l'étape la plus en amont où se trouve la pièce (les lots peuvent être ailleurs).
  final String etapeActuelle;
  final String? planId;
  final String? photoFichier;
  final String? matiereId;

  /// Brut en texte libre, ex. « Ø50 × 120 mm ».
  final String? brut;
  final bool matiereDisponible;

  /// Code du niveau de priorité.
  final String priorite;

  /// `100` (contrôle 100 %) ou `echantillon`.
  final String modeControle;
  final bool tempsNonSaisi;
  final int quantiteFaite;
  final int quantiteAcceptee;
  final int quantiteLivree;

  /// Prix final en DA, écrit par une personne (la méthode ne fait que proposer).
  final double? prixFinal;

  /// `active`, `annulee`, `rebut`, `archivee`, `hors_atelier`.
  final String statut;
  const Piece({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    this.numero,
    required this.commandeId,
    required this.ligne,
    this.articleClientId,
    required this.designation,
    this.reference,
    required this.quantite,
    required this.etapeActuelle,
    this.planId,
    this.photoFichier,
    this.matiereId,
    this.brut,
    required this.matiereDisponible,
    required this.priorite,
    required this.modeControle,
    required this.tempsNonSaisi,
    required this.quantiteFaite,
    required this.quantiteAcceptee,
    required this.quantiteLivree,
    this.prixFinal,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    if (!nullToAbsent || numero != null) {
      map['numero'] = Variable<String>(numero);
    }
    map['commande_id'] = Variable<String>(commandeId);
    map['ligne'] = Variable<int>(ligne);
    if (!nullToAbsent || articleClientId != null) {
      map['article_client_id'] = Variable<String>(articleClientId);
    }
    map['designation'] = Variable<String>(designation);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['quantite'] = Variable<int>(quantite);
    map['etape_actuelle'] = Variable<String>(etapeActuelle);
    if (!nullToAbsent || planId != null) {
      map['plan_id'] = Variable<String>(planId);
    }
    if (!nullToAbsent || photoFichier != null) {
      map['photo_fichier'] = Variable<String>(photoFichier);
    }
    if (!nullToAbsent || matiereId != null) {
      map['matiere_id'] = Variable<String>(matiereId);
    }
    if (!nullToAbsent || brut != null) {
      map['brut'] = Variable<String>(brut);
    }
    map['matiere_disponible'] = Variable<bool>(matiereDisponible);
    map['priorite'] = Variable<String>(priorite);
    map['mode_controle'] = Variable<String>(modeControle);
    map['temps_non_saisi'] = Variable<bool>(tempsNonSaisi);
    map['quantite_faite'] = Variable<int>(quantiteFaite);
    map['quantite_acceptee'] = Variable<int>(quantiteAcceptee);
    map['quantite_livree'] = Variable<int>(quantiteLivree);
    if (!nullToAbsent || prixFinal != null) {
      map['prix_final'] = Variable<double>(prixFinal);
    }
    map['statut'] = Variable<String>(statut);
    return map;
  }

  PiecesCompanion toCompanion(bool nullToAbsent) {
    return PiecesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      numero: numero == null && nullToAbsent
          ? const Value.absent()
          : Value(numero),
      commandeId: Value(commandeId),
      ligne: Value(ligne),
      articleClientId: articleClientId == null && nullToAbsent
          ? const Value.absent()
          : Value(articleClientId),
      designation: Value(designation),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      quantite: Value(quantite),
      etapeActuelle: Value(etapeActuelle),
      planId: planId == null && nullToAbsent
          ? const Value.absent()
          : Value(planId),
      photoFichier: photoFichier == null && nullToAbsent
          ? const Value.absent()
          : Value(photoFichier),
      matiereId: matiereId == null && nullToAbsent
          ? const Value.absent()
          : Value(matiereId),
      brut: brut == null && nullToAbsent ? const Value.absent() : Value(brut),
      matiereDisponible: Value(matiereDisponible),
      priorite: Value(priorite),
      modeControle: Value(modeControle),
      tempsNonSaisi: Value(tempsNonSaisi),
      quantiteFaite: Value(quantiteFaite),
      quantiteAcceptee: Value(quantiteAcceptee),
      quantiteLivree: Value(quantiteLivree),
      prixFinal: prixFinal == null && nullToAbsent
          ? const Value.absent()
          : Value(prixFinal),
      statut: Value(statut),
    );
  }

  factory Piece.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Piece(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      numero: serializer.fromJson<String?>(json['numero']),
      commandeId: serializer.fromJson<String>(json['commandeId']),
      ligne: serializer.fromJson<int>(json['ligne']),
      articleClientId: serializer.fromJson<String?>(json['articleClientId']),
      designation: serializer.fromJson<String>(json['designation']),
      reference: serializer.fromJson<String?>(json['reference']),
      quantite: serializer.fromJson<int>(json['quantite']),
      etapeActuelle: serializer.fromJson<String>(json['etapeActuelle']),
      planId: serializer.fromJson<String?>(json['planId']),
      photoFichier: serializer.fromJson<String?>(json['photoFichier']),
      matiereId: serializer.fromJson<String?>(json['matiereId']),
      brut: serializer.fromJson<String?>(json['brut']),
      matiereDisponible: serializer.fromJson<bool>(json['matiereDisponible']),
      priorite: serializer.fromJson<String>(json['priorite']),
      modeControle: serializer.fromJson<String>(json['modeControle']),
      tempsNonSaisi: serializer.fromJson<bool>(json['tempsNonSaisi']),
      quantiteFaite: serializer.fromJson<int>(json['quantiteFaite']),
      quantiteAcceptee: serializer.fromJson<int>(json['quantiteAcceptee']),
      quantiteLivree: serializer.fromJson<int>(json['quantiteLivree']),
      prixFinal: serializer.fromJson<double?>(json['prixFinal']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'numero': serializer.toJson<String?>(numero),
      'commandeId': serializer.toJson<String>(commandeId),
      'ligne': serializer.toJson<int>(ligne),
      'articleClientId': serializer.toJson<String?>(articleClientId),
      'designation': serializer.toJson<String>(designation),
      'reference': serializer.toJson<String?>(reference),
      'quantite': serializer.toJson<int>(quantite),
      'etapeActuelle': serializer.toJson<String>(etapeActuelle),
      'planId': serializer.toJson<String?>(planId),
      'photoFichier': serializer.toJson<String?>(photoFichier),
      'matiereId': serializer.toJson<String?>(matiereId),
      'brut': serializer.toJson<String?>(brut),
      'matiereDisponible': serializer.toJson<bool>(matiereDisponible),
      'priorite': serializer.toJson<String>(priorite),
      'modeControle': serializer.toJson<String>(modeControle),
      'tempsNonSaisi': serializer.toJson<bool>(tempsNonSaisi),
      'quantiteFaite': serializer.toJson<int>(quantiteFaite),
      'quantiteAcceptee': serializer.toJson<int>(quantiteAcceptee),
      'quantiteLivree': serializer.toJson<int>(quantiteLivree),
      'prixFinal': serializer.toJson<double?>(prixFinal),
      'statut': serializer.toJson<String>(statut),
    };
  }

  Piece copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    Value<String?> numero = const Value.absent(),
    String? commandeId,
    int? ligne,
    Value<String?> articleClientId = const Value.absent(),
    String? designation,
    Value<String?> reference = const Value.absent(),
    int? quantite,
    String? etapeActuelle,
    Value<String?> planId = const Value.absent(),
    Value<String?> photoFichier = const Value.absent(),
    Value<String?> matiereId = const Value.absent(),
    Value<String?> brut = const Value.absent(),
    bool? matiereDisponible,
    String? priorite,
    String? modeControle,
    bool? tempsNonSaisi,
    int? quantiteFaite,
    int? quantiteAcceptee,
    int? quantiteLivree,
    Value<double?> prixFinal = const Value.absent(),
    String? statut,
  }) => Piece(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    numero: numero.present ? numero.value : this.numero,
    commandeId: commandeId ?? this.commandeId,
    ligne: ligne ?? this.ligne,
    articleClientId: articleClientId.present
        ? articleClientId.value
        : this.articleClientId,
    designation: designation ?? this.designation,
    reference: reference.present ? reference.value : this.reference,
    quantite: quantite ?? this.quantite,
    etapeActuelle: etapeActuelle ?? this.etapeActuelle,
    planId: planId.present ? planId.value : this.planId,
    photoFichier: photoFichier.present ? photoFichier.value : this.photoFichier,
    matiereId: matiereId.present ? matiereId.value : this.matiereId,
    brut: brut.present ? brut.value : this.brut,
    matiereDisponible: matiereDisponible ?? this.matiereDisponible,
    priorite: priorite ?? this.priorite,
    modeControle: modeControle ?? this.modeControle,
    tempsNonSaisi: tempsNonSaisi ?? this.tempsNonSaisi,
    quantiteFaite: quantiteFaite ?? this.quantiteFaite,
    quantiteAcceptee: quantiteAcceptee ?? this.quantiteAcceptee,
    quantiteLivree: quantiteLivree ?? this.quantiteLivree,
    prixFinal: prixFinal.present ? prixFinal.value : this.prixFinal,
    statut: statut ?? this.statut,
  );
  Piece copyWithCompanion(PiecesCompanion data) {
    return Piece(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      numero: data.numero.present ? data.numero.value : this.numero,
      commandeId: data.commandeId.present
          ? data.commandeId.value
          : this.commandeId,
      ligne: data.ligne.present ? data.ligne.value : this.ligne,
      articleClientId: data.articleClientId.present
          ? data.articleClientId.value
          : this.articleClientId,
      designation: data.designation.present
          ? data.designation.value
          : this.designation,
      reference: data.reference.present ? data.reference.value : this.reference,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      etapeActuelle: data.etapeActuelle.present
          ? data.etapeActuelle.value
          : this.etapeActuelle,
      planId: data.planId.present ? data.planId.value : this.planId,
      photoFichier: data.photoFichier.present
          ? data.photoFichier.value
          : this.photoFichier,
      matiereId: data.matiereId.present ? data.matiereId.value : this.matiereId,
      brut: data.brut.present ? data.brut.value : this.brut,
      matiereDisponible: data.matiereDisponible.present
          ? data.matiereDisponible.value
          : this.matiereDisponible,
      priorite: data.priorite.present ? data.priorite.value : this.priorite,
      modeControle: data.modeControle.present
          ? data.modeControle.value
          : this.modeControle,
      tempsNonSaisi: data.tempsNonSaisi.present
          ? data.tempsNonSaisi.value
          : this.tempsNonSaisi,
      quantiteFaite: data.quantiteFaite.present
          ? data.quantiteFaite.value
          : this.quantiteFaite,
      quantiteAcceptee: data.quantiteAcceptee.present
          ? data.quantiteAcceptee.value
          : this.quantiteAcceptee,
      quantiteLivree: data.quantiteLivree.present
          ? data.quantiteLivree.value
          : this.quantiteLivree,
      prixFinal: data.prixFinal.present ? data.prixFinal.value : this.prixFinal,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Piece(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numero: $numero, ')
          ..write('commandeId: $commandeId, ')
          ..write('ligne: $ligne, ')
          ..write('articleClientId: $articleClientId, ')
          ..write('designation: $designation, ')
          ..write('reference: $reference, ')
          ..write('quantite: $quantite, ')
          ..write('etapeActuelle: $etapeActuelle, ')
          ..write('planId: $planId, ')
          ..write('photoFichier: $photoFichier, ')
          ..write('matiereId: $matiereId, ')
          ..write('brut: $brut, ')
          ..write('matiereDisponible: $matiereDisponible, ')
          ..write('priorite: $priorite, ')
          ..write('modeControle: $modeControle, ')
          ..write('tempsNonSaisi: $tempsNonSaisi, ')
          ..write('quantiteFaite: $quantiteFaite, ')
          ..write('quantiteAcceptee: $quantiteAcceptee, ')
          ..write('quantiteLivree: $quantiteLivree, ')
          ..write('prixFinal: $prixFinal, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numero,
    commandeId,
    ligne,
    articleClientId,
    designation,
    reference,
    quantite,
    etapeActuelle,
    planId,
    photoFichier,
    matiereId,
    brut,
    matiereDisponible,
    priorite,
    modeControle,
    tempsNonSaisi,
    quantiteFaite,
    quantiteAcceptee,
    quantiteLivree,
    prixFinal,
    statut,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Piece &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.numero == this.numero &&
          other.commandeId == this.commandeId &&
          other.ligne == this.ligne &&
          other.articleClientId == this.articleClientId &&
          other.designation == this.designation &&
          other.reference == this.reference &&
          other.quantite == this.quantite &&
          other.etapeActuelle == this.etapeActuelle &&
          other.planId == this.planId &&
          other.photoFichier == this.photoFichier &&
          other.matiereId == this.matiereId &&
          other.brut == this.brut &&
          other.matiereDisponible == this.matiereDisponible &&
          other.priorite == this.priorite &&
          other.modeControle == this.modeControle &&
          other.tempsNonSaisi == this.tempsNonSaisi &&
          other.quantiteFaite == this.quantiteFaite &&
          other.quantiteAcceptee == this.quantiteAcceptee &&
          other.quantiteLivree == this.quantiteLivree &&
          other.prixFinal == this.prixFinal &&
          other.statut == this.statut);
}

class PiecesCompanion extends UpdateCompanion<Piece> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String?> numero;
  final Value<String> commandeId;
  final Value<int> ligne;
  final Value<String?> articleClientId;
  final Value<String> designation;
  final Value<String?> reference;
  final Value<int> quantite;
  final Value<String> etapeActuelle;
  final Value<String?> planId;
  final Value<String?> photoFichier;
  final Value<String?> matiereId;
  final Value<String?> brut;
  final Value<bool> matiereDisponible;
  final Value<String> priorite;
  final Value<String> modeControle;
  final Value<bool> tempsNonSaisi;
  final Value<int> quantiteFaite;
  final Value<int> quantiteAcceptee;
  final Value<int> quantiteLivree;
  final Value<double?> prixFinal;
  final Value<String> statut;
  final Value<int> rowid;
  const PiecesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.numero = const Value.absent(),
    this.commandeId = const Value.absent(),
    this.ligne = const Value.absent(),
    this.articleClientId = const Value.absent(),
    this.designation = const Value.absent(),
    this.reference = const Value.absent(),
    this.quantite = const Value.absent(),
    this.etapeActuelle = const Value.absent(),
    this.planId = const Value.absent(),
    this.photoFichier = const Value.absent(),
    this.matiereId = const Value.absent(),
    this.brut = const Value.absent(),
    this.matiereDisponible = const Value.absent(),
    this.priorite = const Value.absent(),
    this.modeControle = const Value.absent(),
    this.tempsNonSaisi = const Value.absent(),
    this.quantiteFaite = const Value.absent(),
    this.quantiteAcceptee = const Value.absent(),
    this.quantiteLivree = const Value.absent(),
    this.prixFinal = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PiecesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.numero = const Value.absent(),
    required String commandeId,
    required int ligne,
    this.articleClientId = const Value.absent(),
    required String designation,
    this.reference = const Value.absent(),
    required int quantite,
    this.etapeActuelle = const Value.absent(),
    this.planId = const Value.absent(),
    this.photoFichier = const Value.absent(),
    this.matiereId = const Value.absent(),
    this.brut = const Value.absent(),
    this.matiereDisponible = const Value.absent(),
    this.priorite = const Value.absent(),
    this.modeControle = const Value.absent(),
    this.tempsNonSaisi = const Value.absent(),
    this.quantiteFaite = const Value.absent(),
    this.quantiteAcceptee = const Value.absent(),
    this.quantiteLivree = const Value.absent(),
    this.prixFinal = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : commandeId = Value(commandeId),
       ligne = Value(ligne),
       designation = Value(designation),
       quantite = Value(quantite);
  static Insertable<Piece> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? numero,
    Expression<String>? commandeId,
    Expression<int>? ligne,
    Expression<String>? articleClientId,
    Expression<String>? designation,
    Expression<String>? reference,
    Expression<int>? quantite,
    Expression<String>? etapeActuelle,
    Expression<String>? planId,
    Expression<String>? photoFichier,
    Expression<String>? matiereId,
    Expression<String>? brut,
    Expression<bool>? matiereDisponible,
    Expression<String>? priorite,
    Expression<String>? modeControle,
    Expression<bool>? tempsNonSaisi,
    Expression<int>? quantiteFaite,
    Expression<int>? quantiteAcceptee,
    Expression<int>? quantiteLivree,
    Expression<double>? prixFinal,
    Expression<String>? statut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (numero != null) 'numero': numero,
      if (commandeId != null) 'commande_id': commandeId,
      if (ligne != null) 'ligne': ligne,
      if (articleClientId != null) 'article_client_id': articleClientId,
      if (designation != null) 'designation': designation,
      if (reference != null) 'reference': reference,
      if (quantite != null) 'quantite': quantite,
      if (etapeActuelle != null) 'etape_actuelle': etapeActuelle,
      if (planId != null) 'plan_id': planId,
      if (photoFichier != null) 'photo_fichier': photoFichier,
      if (matiereId != null) 'matiere_id': matiereId,
      if (brut != null) 'brut': brut,
      if (matiereDisponible != null) 'matiere_disponible': matiereDisponible,
      if (priorite != null) 'priorite': priorite,
      if (modeControle != null) 'mode_controle': modeControle,
      if (tempsNonSaisi != null) 'temps_non_saisi': tempsNonSaisi,
      if (quantiteFaite != null) 'quantite_faite': quantiteFaite,
      if (quantiteAcceptee != null) 'quantite_acceptee': quantiteAcceptee,
      if (quantiteLivree != null) 'quantite_livree': quantiteLivree,
      if (prixFinal != null) 'prix_final': prixFinal,
      if (statut != null) 'statut': statut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PiecesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String?>? numero,
    Value<String>? commandeId,
    Value<int>? ligne,
    Value<String?>? articleClientId,
    Value<String>? designation,
    Value<String?>? reference,
    Value<int>? quantite,
    Value<String>? etapeActuelle,
    Value<String?>? planId,
    Value<String?>? photoFichier,
    Value<String?>? matiereId,
    Value<String?>? brut,
    Value<bool>? matiereDisponible,
    Value<String>? priorite,
    Value<String>? modeControle,
    Value<bool>? tempsNonSaisi,
    Value<int>? quantiteFaite,
    Value<int>? quantiteAcceptee,
    Value<int>? quantiteLivree,
    Value<double?>? prixFinal,
    Value<String>? statut,
    Value<int>? rowid,
  }) {
    return PiecesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      numero: numero ?? this.numero,
      commandeId: commandeId ?? this.commandeId,
      ligne: ligne ?? this.ligne,
      articleClientId: articleClientId ?? this.articleClientId,
      designation: designation ?? this.designation,
      reference: reference ?? this.reference,
      quantite: quantite ?? this.quantite,
      etapeActuelle: etapeActuelle ?? this.etapeActuelle,
      planId: planId ?? this.planId,
      photoFichier: photoFichier ?? this.photoFichier,
      matiereId: matiereId ?? this.matiereId,
      brut: brut ?? this.brut,
      matiereDisponible: matiereDisponible ?? this.matiereDisponible,
      priorite: priorite ?? this.priorite,
      modeControle: modeControle ?? this.modeControle,
      tempsNonSaisi: tempsNonSaisi ?? this.tempsNonSaisi,
      quantiteFaite: quantiteFaite ?? this.quantiteFaite,
      quantiteAcceptee: quantiteAcceptee ?? this.quantiteAcceptee,
      quantiteLivree: quantiteLivree ?? this.quantiteLivree,
      prixFinal: prixFinal ?? this.prixFinal,
      statut: statut ?? this.statut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (commandeId.present) {
      map['commande_id'] = Variable<String>(commandeId.value);
    }
    if (ligne.present) {
      map['ligne'] = Variable<int>(ligne.value);
    }
    if (articleClientId.present) {
      map['article_client_id'] = Variable<String>(articleClientId.value);
    }
    if (designation.present) {
      map['designation'] = Variable<String>(designation.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (etapeActuelle.present) {
      map['etape_actuelle'] = Variable<String>(etapeActuelle.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (photoFichier.present) {
      map['photo_fichier'] = Variable<String>(photoFichier.value);
    }
    if (matiereId.present) {
      map['matiere_id'] = Variable<String>(matiereId.value);
    }
    if (brut.present) {
      map['brut'] = Variable<String>(brut.value);
    }
    if (matiereDisponible.present) {
      map['matiere_disponible'] = Variable<bool>(matiereDisponible.value);
    }
    if (priorite.present) {
      map['priorite'] = Variable<String>(priorite.value);
    }
    if (modeControle.present) {
      map['mode_controle'] = Variable<String>(modeControle.value);
    }
    if (tempsNonSaisi.present) {
      map['temps_non_saisi'] = Variable<bool>(tempsNonSaisi.value);
    }
    if (quantiteFaite.present) {
      map['quantite_faite'] = Variable<int>(quantiteFaite.value);
    }
    if (quantiteAcceptee.present) {
      map['quantite_acceptee'] = Variable<int>(quantiteAcceptee.value);
    }
    if (quantiteLivree.present) {
      map['quantite_livree'] = Variable<int>(quantiteLivree.value);
    }
    if (prixFinal.present) {
      map['prix_final'] = Variable<double>(prixFinal.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PiecesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numero: $numero, ')
          ..write('commandeId: $commandeId, ')
          ..write('ligne: $ligne, ')
          ..write('articleClientId: $articleClientId, ')
          ..write('designation: $designation, ')
          ..write('reference: $reference, ')
          ..write('quantite: $quantite, ')
          ..write('etapeActuelle: $etapeActuelle, ')
          ..write('planId: $planId, ')
          ..write('photoFichier: $photoFichier, ')
          ..write('matiereId: $matiereId, ')
          ..write('brut: $brut, ')
          ..write('matiereDisponible: $matiereDisponible, ')
          ..write('priorite: $priorite, ')
          ..write('modeControle: $modeControle, ')
          ..write('tempsNonSaisi: $tempsNonSaisi, ')
          ..write('quantiteFaite: $quantiteFaite, ')
          ..write('quantiteAcceptee: $quantiteAcceptee, ')
          ..write('quantiteLivree: $quantiteLivree, ')
          ..write('prixFinal: $prixFinal, ')
          ..write('statut: $statut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LotsTable extends Lots with TableInfo<$LotsTable, Lot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etapeMeta = const VerificationMeta('etape');
  @override
  late final GeneratedColumn<String> etape = GeneratedColumn<String>(
    'etape',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationActuelleIdMeta =
      const VerificationMeta('operationActuelleId');
  @override
  late final GeneratedColumn<String> operationActuelleId =
      GeneratedColumn<String>(
        'operation_actuelle_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    quantite,
    etape,
    operationActuelleId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lot';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('etape')) {
      context.handle(
        _etapeMeta,
        etape.isAcceptableOrUnknown(data['etape']!, _etapeMeta),
      );
    } else if (isInserting) {
      context.missing(_etapeMeta);
    }
    if (data.containsKey('operation_actuelle_id')) {
      context.handle(
        _operationActuelleIdMeta,
        operationActuelleId.isAcceptableOrUnknown(
          data['operation_actuelle_id']!,
          _operationActuelleIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      etape: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etape'],
      )!,
      operationActuelleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_actuelle_id'],
      ),
    );
  }

  @override
  $LotsTable createAlias(String alias) {
    return $LotsTable(attachedDatabase, alias);
  }
}

class Lot extends DataClass implements Insertable<Lot> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String pieceId;
  final int quantite;
  final String etape;
  final String? operationActuelleId;
  const Lot({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.pieceId,
    required this.quantite,
    required this.etape,
    this.operationActuelleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['piece_id'] = Variable<String>(pieceId);
    map['quantite'] = Variable<int>(quantite);
    map['etape'] = Variable<String>(etape);
    if (!nullToAbsent || operationActuelleId != null) {
      map['operation_actuelle_id'] = Variable<String>(operationActuelleId);
    }
    return map;
  }

  LotsCompanion toCompanion(bool nullToAbsent) {
    return LotsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: Value(pieceId),
      quantite: Value(quantite),
      etape: Value(etape),
      operationActuelleId: operationActuelleId == null && nullToAbsent
          ? const Value.absent()
          : Value(operationActuelleId),
    );
  }

  factory Lot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lot(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      etape: serializer.fromJson<String>(json['etape']),
      operationActuelleId: serializer.fromJson<String?>(
        json['operationActuelleId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String>(pieceId),
      'quantite': serializer.toJson<int>(quantite),
      'etape': serializer.toJson<String>(etape),
      'operationActuelleId': serializer.toJson<String?>(operationActuelleId),
    };
  }

  Lot copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? pieceId,
    int? quantite,
    String? etape,
    Value<String?> operationActuelleId = const Value.absent(),
  }) => Lot(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId ?? this.pieceId,
    quantite: quantite ?? this.quantite,
    etape: etape ?? this.etape,
    operationActuelleId: operationActuelleId.present
        ? operationActuelleId.value
        : this.operationActuelleId,
  );
  Lot copyWithCompanion(LotsCompanion data) {
    return Lot(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      etape: data.etape.present ? data.etape.value : this.etape,
      operationActuelleId: data.operationActuelleId.present
          ? data.operationActuelleId.value
          : this.operationActuelleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lot(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('quantite: $quantite, ')
          ..write('etape: $etape, ')
          ..write('operationActuelleId: $operationActuelleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    quantite,
    etape,
    operationActuelleId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lot &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.quantite == this.quantite &&
          other.etape == this.etape &&
          other.operationActuelleId == this.operationActuelleId);
}

class LotsCompanion extends UpdateCompanion<Lot> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> pieceId;
  final Value<int> quantite;
  final Value<String> etape;
  final Value<String?> operationActuelleId;
  final Value<int> rowid;
  const LotsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.etape = const Value.absent(),
    this.operationActuelleId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LotsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String pieceId,
    required int quantite,
    required String etape,
    this.operationActuelleId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : pieceId = Value(pieceId),
       quantite = Value(quantite),
       etape = Value(etape);
  static Insertable<Lot> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<int>? quantite,
    Expression<String>? etape,
    Expression<String>? operationActuelleId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (quantite != null) 'quantite': quantite,
      if (etape != null) 'etape': etape,
      if (operationActuelleId != null)
        'operation_actuelle_id': operationActuelleId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LotsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? pieceId,
    Value<int>? quantite,
    Value<String>? etape,
    Value<String?>? operationActuelleId,
    Value<int>? rowid,
  }) {
    return LotsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      quantite: quantite ?? this.quantite,
      etape: etape ?? this.etape,
      operationActuelleId: operationActuelleId ?? this.operationActuelleId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (etape.present) {
      map['etape'] = Variable<String>(etape.value);
    }
    if (operationActuelleId.present) {
      map['operation_actuelle_id'] = Variable<String>(
        operationActuelleId.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('quantite: $quantite, ')
          ..write('etape: $etape, ')
          ..write('operationActuelleId: $operationActuelleId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OperationsTable extends Operations
    with TableInfo<$OperationsTable, Operation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _ordreMeta = const VerificationMeta('ordre');
  @override
  late final GeneratedColumn<int> ordre = GeneratedColumn<int>(
    'ordre',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMachineMeta = const VerificationMeta(
    'typeMachine',
  );
  @override
  late final GeneratedColumn<String> typeMachine = GeneratedColumn<String>(
    'type_machine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesEstimeesMeta = const VerificationMeta(
    'minutesEstimees',
  );
  @override
  late final GeneratedColumn<double> minutesEstimees = GeneratedColumn<double>(
    'minutes_estimees',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('a_faire'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    ordre,
    description,
    typeMachine,
    minutesEstimees,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operation';
  @override
  VerificationContext validateIntegrity(
    Insertable<Operation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('ordre')) {
      context.handle(
        _ordreMeta,
        ordre.isAcceptableOrUnknown(data['ordre']!, _ordreMeta),
      );
    } else if (isInserting) {
      context.missing(_ordreMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('type_machine')) {
      context.handle(
        _typeMachineMeta,
        typeMachine.isAcceptableOrUnknown(
          data['type_machine']!,
          _typeMachineMeta,
        ),
      );
    }
    if (data.containsKey('minutes_estimees')) {
      context.handle(
        _minutesEstimeesMeta,
        minutesEstimees.isAcceptableOrUnknown(
          data['minutes_estimees']!,
          _minutesEstimeesMeta,
        ),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Operation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Operation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      ordre: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordre'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      typeMachine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_machine'],
      ),
      minutesEstimees: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}minutes_estimees'],
      ),
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $OperationsTable createAlias(String alias) {
    return $OperationsTable(attachedDatabase, alias);
  }
}

class Operation extends DataClass implements Insertable<Operation> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String pieceId;
  final int ordre;
  final String description;

  /// Type de machine requis (même vocabulaire que `machine.type`).
  final String? typeMachine;

  /// Temps ESTIMÉ par pièce pour cette opération, en minutes (v5, optionnel) :
  /// sert à « estimé vs réel » et à la performance du TRS.
  final double? minutesEstimees;

  /// `a_faire`, `en_cours`, `terminee`.
  final String statut;
  const Operation({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.pieceId,
    required this.ordre,
    required this.description,
    this.typeMachine,
    this.minutesEstimees,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['piece_id'] = Variable<String>(pieceId);
    map['ordre'] = Variable<int>(ordre);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || typeMachine != null) {
      map['type_machine'] = Variable<String>(typeMachine);
    }
    if (!nullToAbsent || minutesEstimees != null) {
      map['minutes_estimees'] = Variable<double>(minutesEstimees);
    }
    map['statut'] = Variable<String>(statut);
    return map;
  }

  OperationsCompanion toCompanion(bool nullToAbsent) {
    return OperationsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: Value(pieceId),
      ordre: Value(ordre),
      description: Value(description),
      typeMachine: typeMachine == null && nullToAbsent
          ? const Value.absent()
          : Value(typeMachine),
      minutesEstimees: minutesEstimees == null && nullToAbsent
          ? const Value.absent()
          : Value(minutesEstimees),
      statut: Value(statut),
    );
  }

  factory Operation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Operation(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      ordre: serializer.fromJson<int>(json['ordre']),
      description: serializer.fromJson<String>(json['description']),
      typeMachine: serializer.fromJson<String?>(json['typeMachine']),
      minutesEstimees: serializer.fromJson<double?>(json['minutesEstimees']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String>(pieceId),
      'ordre': serializer.toJson<int>(ordre),
      'description': serializer.toJson<String>(description),
      'typeMachine': serializer.toJson<String?>(typeMachine),
      'minutesEstimees': serializer.toJson<double?>(minutesEstimees),
      'statut': serializer.toJson<String>(statut),
    };
  }

  Operation copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? pieceId,
    int? ordre,
    String? description,
    Value<String?> typeMachine = const Value.absent(),
    Value<double?> minutesEstimees = const Value.absent(),
    String? statut,
  }) => Operation(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId ?? this.pieceId,
    ordre: ordre ?? this.ordre,
    description: description ?? this.description,
    typeMachine: typeMachine.present ? typeMachine.value : this.typeMachine,
    minutesEstimees: minutesEstimees.present
        ? minutesEstimees.value
        : this.minutesEstimees,
    statut: statut ?? this.statut,
  );
  Operation copyWithCompanion(OperationsCompanion data) {
    return Operation(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      ordre: data.ordre.present ? data.ordre.value : this.ordre,
      description: data.description.present
          ? data.description.value
          : this.description,
      typeMachine: data.typeMachine.present
          ? data.typeMachine.value
          : this.typeMachine,
      minutesEstimees: data.minutesEstimees.present
          ? data.minutesEstimees.value
          : this.minutesEstimees,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Operation(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('ordre: $ordre, ')
          ..write('description: $description, ')
          ..write('typeMachine: $typeMachine, ')
          ..write('minutesEstimees: $minutesEstimees, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    ordre,
    description,
    typeMachine,
    minutesEstimees,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Operation &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.ordre == this.ordre &&
          other.description == this.description &&
          other.typeMachine == this.typeMachine &&
          other.minutesEstimees == this.minutesEstimees &&
          other.statut == this.statut);
}

class OperationsCompanion extends UpdateCompanion<Operation> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> pieceId;
  final Value<int> ordre;
  final Value<String> description;
  final Value<String?> typeMachine;
  final Value<double?> minutesEstimees;
  final Value<String> statut;
  final Value<int> rowid;
  const OperationsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.ordre = const Value.absent(),
    this.description = const Value.absent(),
    this.typeMachine = const Value.absent(),
    this.minutesEstimees = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OperationsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String pieceId,
    required int ordre,
    required String description,
    this.typeMachine = const Value.absent(),
    this.minutesEstimees = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : pieceId = Value(pieceId),
       ordre = Value(ordre),
       description = Value(description);
  static Insertable<Operation> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<int>? ordre,
    Expression<String>? description,
    Expression<String>? typeMachine,
    Expression<double>? minutesEstimees,
    Expression<String>? statut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (ordre != null) 'ordre': ordre,
      if (description != null) 'description': description,
      if (typeMachine != null) 'type_machine': typeMachine,
      if (minutesEstimees != null) 'minutes_estimees': minutesEstimees,
      if (statut != null) 'statut': statut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OperationsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? pieceId,
    Value<int>? ordre,
    Value<String>? description,
    Value<String?>? typeMachine,
    Value<double?>? minutesEstimees,
    Value<String>? statut,
    Value<int>? rowid,
  }) {
    return OperationsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      ordre: ordre ?? this.ordre,
      description: description ?? this.description,
      typeMachine: typeMachine ?? this.typeMachine,
      minutesEstimees: minutesEstimees ?? this.minutesEstimees,
      statut: statut ?? this.statut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (ordre.present) {
      map['ordre'] = Variable<int>(ordre.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (typeMachine.present) {
      map['type_machine'] = Variable<String>(typeMachine.value);
    }
    if (minutesEstimees.present) {
      map['minutes_estimees'] = Variable<double>(minutesEstimees.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('ordre: $ordre, ')
          ..write('description: $description, ')
          ..write('typeMachine: $typeMachine, ')
          ..write('minutesEstimees: $minutesEstimees, ')
          ..write('statut: $statut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AffectationsTable extends Affectations
    with TableInfo<$AffectationsTable, Affectation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AffectationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES operation (id)',
    ),
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lot (id)',
    ),
  );
  static const VerificationMeta _machineIdMeta = const VerificationMeta(
    'machineId',
  );
  @override
  late final GeneratedColumn<String> machineId = GeneratedColumn<String>(
    'machine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES machine (id)',
    ),
  );
  static const VerificationMeta _ouvrierIdMeta = const VerificationMeta(
    'ouvrierId',
  );
  @override
  late final GeneratedColumn<String> ouvrierId = GeneratedColumn<String>(
    'ouvrier_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangFileMeta = const VerificationMeta(
    'rangFile',
  );
  @override
  late final GeneratedColumn<int> rangFile = GeneratedColumn<int>(
    'rang_file',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en_file'),
  );
  static const VerificationMeta _retoucheMeta = const VerificationMeta(
    'retouche',
  );
  @override
  late final GeneratedColumn<bool> retouche = GeneratedColumn<bool>(
    'retouche',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("retouche" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    operationId,
    lotId,
    machineId,
    ouvrierId,
    quantite,
    rangFile,
    statut,
    retouche,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'affectation';
  @override
  VerificationContext validateIntegrity(
    Insertable<Affectation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    if (data.containsKey('machine_id')) {
      context.handle(
        _machineIdMeta,
        machineId.isAcceptableOrUnknown(data['machine_id']!, _machineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_machineIdMeta);
    }
    if (data.containsKey('ouvrier_id')) {
      context.handle(
        _ouvrierIdMeta,
        ouvrierId.isAcceptableOrUnknown(data['ouvrier_id']!, _ouvrierIdMeta),
      );
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('rang_file')) {
      context.handle(
        _rangFileMeta,
        rangFile.isAcceptableOrUnknown(data['rang_file']!, _rangFileMeta),
      );
    } else if (isInserting) {
      context.missing(_rangFileMeta);
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    if (data.containsKey('retouche')) {
      context.handle(
        _retoucheMeta,
        retouche.isAcceptableOrUnknown(data['retouche']!, _retoucheMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Affectation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Affectation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      ),
      machineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}machine_id'],
      )!,
      ouvrierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ouvrier_id'],
      ),
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      rangFile: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rang_file'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
      retouche: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}retouche'],
      )!,
    );
  }

  @override
  $AffectationsTable createAlias(String alias) {
    return $AffectationsTable(attachedDatabase, alias);
  }
}

class Affectation extends DataClass implements Insertable<Affectation> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String operationId;
  final String? lotId;
  final String machineId;
  final String? ouvrierId;
  final int quantite;

  /// Position dans la file de la machine (1 = en tête).
  final int rangFile;

  /// `en_file`, `en_cours`, `terminee`, `retiree`, `transferee`.
  final String statut;

  /// Affectation de retouche après rejet (temps compté séparément).
  final bool retouche;
  const Affectation({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.operationId,
    this.lotId,
    required this.machineId,
    this.ouvrierId,
    required this.quantite,
    required this.rangFile,
    required this.statut,
    required this.retouche,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['operation_id'] = Variable<String>(operationId);
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<String>(lotId);
    }
    map['machine_id'] = Variable<String>(machineId);
    if (!nullToAbsent || ouvrierId != null) {
      map['ouvrier_id'] = Variable<String>(ouvrierId);
    }
    map['quantite'] = Variable<int>(quantite);
    map['rang_file'] = Variable<int>(rangFile);
    map['statut'] = Variable<String>(statut);
    map['retouche'] = Variable<bool>(retouche);
    return map;
  }

  AffectationsCompanion toCompanion(bool nullToAbsent) {
    return AffectationsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      operationId: Value(operationId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
      machineId: Value(machineId),
      ouvrierId: ouvrierId == null && nullToAbsent
          ? const Value.absent()
          : Value(ouvrierId),
      quantite: Value(quantite),
      rangFile: Value(rangFile),
      statut: Value(statut),
      retouche: Value(retouche),
    );
  }

  factory Affectation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Affectation(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      operationId: serializer.fromJson<String>(json['operationId']),
      lotId: serializer.fromJson<String?>(json['lotId']),
      machineId: serializer.fromJson<String>(json['machineId']),
      ouvrierId: serializer.fromJson<String?>(json['ouvrierId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      rangFile: serializer.fromJson<int>(json['rangFile']),
      statut: serializer.fromJson<String>(json['statut']),
      retouche: serializer.fromJson<bool>(json['retouche']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'operationId': serializer.toJson<String>(operationId),
      'lotId': serializer.toJson<String?>(lotId),
      'machineId': serializer.toJson<String>(machineId),
      'ouvrierId': serializer.toJson<String?>(ouvrierId),
      'quantite': serializer.toJson<int>(quantite),
      'rangFile': serializer.toJson<int>(rangFile),
      'statut': serializer.toJson<String>(statut),
      'retouche': serializer.toJson<bool>(retouche),
    };
  }

  Affectation copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? operationId,
    Value<String?> lotId = const Value.absent(),
    String? machineId,
    Value<String?> ouvrierId = const Value.absent(),
    int? quantite,
    int? rangFile,
    String? statut,
    bool? retouche,
  }) => Affectation(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    operationId: operationId ?? this.operationId,
    lotId: lotId.present ? lotId.value : this.lotId,
    machineId: machineId ?? this.machineId,
    ouvrierId: ouvrierId.present ? ouvrierId.value : this.ouvrierId,
    quantite: quantite ?? this.quantite,
    rangFile: rangFile ?? this.rangFile,
    statut: statut ?? this.statut,
    retouche: retouche ?? this.retouche,
  );
  Affectation copyWithCompanion(AffectationsCompanion data) {
    return Affectation(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      machineId: data.machineId.present ? data.machineId.value : this.machineId,
      ouvrierId: data.ouvrierId.present ? data.ouvrierId.value : this.ouvrierId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      rangFile: data.rangFile.present ? data.rangFile.value : this.rangFile,
      statut: data.statut.present ? data.statut.value : this.statut,
      retouche: data.retouche.present ? data.retouche.value : this.retouche,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Affectation(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('operationId: $operationId, ')
          ..write('lotId: $lotId, ')
          ..write('machineId: $machineId, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('quantite: $quantite, ')
          ..write('rangFile: $rangFile, ')
          ..write('statut: $statut, ')
          ..write('retouche: $retouche')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    operationId,
    lotId,
    machineId,
    ouvrierId,
    quantite,
    rangFile,
    statut,
    retouche,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Affectation &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.operationId == this.operationId &&
          other.lotId == this.lotId &&
          other.machineId == this.machineId &&
          other.ouvrierId == this.ouvrierId &&
          other.quantite == this.quantite &&
          other.rangFile == this.rangFile &&
          other.statut == this.statut &&
          other.retouche == this.retouche);
}

class AffectationsCompanion extends UpdateCompanion<Affectation> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> operationId;
  final Value<String?> lotId;
  final Value<String> machineId;
  final Value<String?> ouvrierId;
  final Value<int> quantite;
  final Value<int> rangFile;
  final Value<String> statut;
  final Value<bool> retouche;
  final Value<int> rowid;
  const AffectationsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.operationId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.machineId = const Value.absent(),
    this.ouvrierId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.rangFile = const Value.absent(),
    this.statut = const Value.absent(),
    this.retouche = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AffectationsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String operationId,
    this.lotId = const Value.absent(),
    required String machineId,
    this.ouvrierId = const Value.absent(),
    required int quantite,
    required int rangFile,
    this.statut = const Value.absent(),
    this.retouche = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       machineId = Value(machineId),
       quantite = Value(quantite),
       rangFile = Value(rangFile);
  static Insertable<Affectation> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? operationId,
    Expression<String>? lotId,
    Expression<String>? machineId,
    Expression<String>? ouvrierId,
    Expression<int>? quantite,
    Expression<int>? rangFile,
    Expression<String>? statut,
    Expression<bool>? retouche,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (operationId != null) 'operation_id': operationId,
      if (lotId != null) 'lot_id': lotId,
      if (machineId != null) 'machine_id': machineId,
      if (ouvrierId != null) 'ouvrier_id': ouvrierId,
      if (quantite != null) 'quantite': quantite,
      if (rangFile != null) 'rang_file': rangFile,
      if (statut != null) 'statut': statut,
      if (retouche != null) 'retouche': retouche,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AffectationsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? operationId,
    Value<String?>? lotId,
    Value<String>? machineId,
    Value<String?>? ouvrierId,
    Value<int>? quantite,
    Value<int>? rangFile,
    Value<String>? statut,
    Value<bool>? retouche,
    Value<int>? rowid,
  }) {
    return AffectationsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      operationId: operationId ?? this.operationId,
      lotId: lotId ?? this.lotId,
      machineId: machineId ?? this.machineId,
      ouvrierId: ouvrierId ?? this.ouvrierId,
      quantite: quantite ?? this.quantite,
      rangFile: rangFile ?? this.rangFile,
      statut: statut ?? this.statut,
      retouche: retouche ?? this.retouche,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (machineId.present) {
      map['machine_id'] = Variable<String>(machineId.value);
    }
    if (ouvrierId.present) {
      map['ouvrier_id'] = Variable<String>(ouvrierId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (rangFile.present) {
      map['rang_file'] = Variable<int>(rangFile.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (retouche.present) {
      map['retouche'] = Variable<bool>(retouche.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AffectationsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('operationId: $operationId, ')
          ..write('lotId: $lotId, ')
          ..write('machineId: $machineId, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('quantite: $quantite, ')
          ..write('rangFile: $rangFile, ')
          ..write('statut: $statut, ')
          ..write('retouche: $retouche, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PointagesTable extends Pointages
    with TableInfo<$PointagesTable, Pointage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PointagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _affectationIdMeta = const VerificationMeta(
    'affectationId',
  );
  @override
  late final GeneratedColumn<String> affectationId = GeneratedColumn<String>(
    'affectation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES affectation (id)',
    ),
  );
  static const VerificationMeta _ouvrierIdMeta = const VerificationMeta(
    'ouvrierId',
  );
  @override
  late final GeneratedColumn<String> ouvrierId = GeneratedColumn<String>(
    'ouvrier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motifPauseIdMeta = const VerificationMeta(
    'motifPauseId',
  );
  @override
  late final GeneratedColumn<String> motifPauseId = GeneratedColumn<String>(
    'motif_pause_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES motif (id)',
    ),
  );
  static const VerificationMeta _horodatageMeta = const VerificationMeta(
    'horodatage',
  );
  @override
  late final GeneratedColumn<DateTime> horodatage = GeneratedColumn<DateTime>(
    'horodatage',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantiteFaiteMeta = const VerificationMeta(
    'quantiteFaite',
  );
  @override
  late final GeneratedColumn<int> quantiteFaite = GeneratedColumn<int>(
    'quantite_faite',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  static const VerificationMeta _corrigeLigneIdMeta = const VerificationMeta(
    'corrigeLigneId',
  );
  @override
  late final GeneratedColumn<String> corrigeLigneId = GeneratedColumn<String>(
    'corrige_ligne_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corrigeParIdMeta = const VerificationMeta(
    'corrigeParId',
  );
  @override
  late final GeneratedColumn<String> corrigeParId = GeneratedColumn<String>(
    'corrige_par_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('application'),
  );
  static const VerificationMeta _saisiParIdMeta = const VerificationMeta(
    'saisiParId',
  );
  @override
  late final GeneratedColumn<String> saisiParId = GeneratedColumn<String>(
    'saisi_par_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _aVerifierMeta = const VerificationMeta(
    'aVerifier',
  );
  @override
  late final GeneratedColumn<bool> aVerifier = GeneratedColumn<bool>(
    'a_verifier',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("a_verifier" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    affectationId,
    ouvrierId,
    type,
    motifPauseId,
    horodatage,
    quantiteFaite,
    note,
    corrigeLigneId,
    corrigeParId,
    source,
    saisiParId,
    aVerifier,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pointage';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pointage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('affectation_id')) {
      context.handle(
        _affectationIdMeta,
        affectationId.isAcceptableOrUnknown(
          data['affectation_id']!,
          _affectationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_affectationIdMeta);
    }
    if (data.containsKey('ouvrier_id')) {
      context.handle(
        _ouvrierIdMeta,
        ouvrierId.isAcceptableOrUnknown(data['ouvrier_id']!, _ouvrierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ouvrierIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('motif_pause_id')) {
      context.handle(
        _motifPauseIdMeta,
        motifPauseId.isAcceptableOrUnknown(
          data['motif_pause_id']!,
          _motifPauseIdMeta,
        ),
      );
    }
    if (data.containsKey('horodatage')) {
      context.handle(
        _horodatageMeta,
        horodatage.isAcceptableOrUnknown(data['horodatage']!, _horodatageMeta),
      );
    } else if (isInserting) {
      context.missing(_horodatageMeta);
    }
    if (data.containsKey('quantite_faite')) {
      context.handle(
        _quantiteFaiteMeta,
        quantiteFaite.isAcceptableOrUnknown(
          data['quantite_faite']!,
          _quantiteFaiteMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('corrige_ligne_id')) {
      context.handle(
        _corrigeLigneIdMeta,
        corrigeLigneId.isAcceptableOrUnknown(
          data['corrige_ligne_id']!,
          _corrigeLigneIdMeta,
        ),
      );
    }
    if (data.containsKey('corrige_par_id')) {
      context.handle(
        _corrigeParIdMeta,
        corrigeParId.isAcceptableOrUnknown(
          data['corrige_par_id']!,
          _corrigeParIdMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('saisi_par_id')) {
      context.handle(
        _saisiParIdMeta,
        saisiParId.isAcceptableOrUnknown(
          data['saisi_par_id']!,
          _saisiParIdMeta,
        ),
      );
    }
    if (data.containsKey('a_verifier')) {
      context.handle(
        _aVerifierMeta,
        aVerifier.isAcceptableOrUnknown(data['a_verifier']!, _aVerifierMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pointage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pointage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      affectationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}affectation_id'],
      )!,
      ouvrierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ouvrier_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      motifPauseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif_pause_id'],
      ),
      horodatage: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}horodatage'],
      )!,
      quantiteFaite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_faite'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      corrigeLigneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrige_ligne_id'],
      ),
      corrigeParId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrige_par_id'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      saisiParId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saisi_par_id'],
      ),
      aVerifier: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}a_verifier'],
      )!,
    );
  }

  @override
  $PointagesTable createAlias(String alias) {
    return $PointagesTable(attachedDatabase, alias);
  }
}

class Pointage extends DataClass implements Insertable<Pointage> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String affectationId;
  final String ouvrierId;

  /// `debut`, `pause`, `reprise`, `fin`.
  final String type;
  final String? motifPauseId;

  /// Horodatage à la seconde, pris sur l'appareil (comparé à l'heure du Serveur à la synchro).
  final DateTime horodatage;
  final int? quantiteFaite;
  final String? note;

  /// Ligne corrigée par cette ligne (correction depuis le PC, reste visible).
  final String? corrigeLigneId;
  final String? corrigeParId;

  /// `application`, `fiche_suiveuse`, `pc`.
  final String source;
  final String? saisiParId;

  /// Hors des horaires de travail : « à vérifier ».
  final bool aVerifier;
  const Pointage({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.affectationId,
    required this.ouvrierId,
    required this.type,
    this.motifPauseId,
    required this.horodatage,
    this.quantiteFaite,
    this.note,
    this.corrigeLigneId,
    this.corrigeParId,
    required this.source,
    this.saisiParId,
    required this.aVerifier,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['affectation_id'] = Variable<String>(affectationId);
    map['ouvrier_id'] = Variable<String>(ouvrierId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || motifPauseId != null) {
      map['motif_pause_id'] = Variable<String>(motifPauseId);
    }
    map['horodatage'] = Variable<DateTime>(horodatage);
    if (!nullToAbsent || quantiteFaite != null) {
      map['quantite_faite'] = Variable<int>(quantiteFaite);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || corrigeLigneId != null) {
      map['corrige_ligne_id'] = Variable<String>(corrigeLigneId);
    }
    if (!nullToAbsent || corrigeParId != null) {
      map['corrige_par_id'] = Variable<String>(corrigeParId);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || saisiParId != null) {
      map['saisi_par_id'] = Variable<String>(saisiParId);
    }
    map['a_verifier'] = Variable<bool>(aVerifier);
    return map;
  }

  PointagesCompanion toCompanion(bool nullToAbsent) {
    return PointagesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      affectationId: Value(affectationId),
      ouvrierId: Value(ouvrierId),
      type: Value(type),
      motifPauseId: motifPauseId == null && nullToAbsent
          ? const Value.absent()
          : Value(motifPauseId),
      horodatage: Value(horodatage),
      quantiteFaite: quantiteFaite == null && nullToAbsent
          ? const Value.absent()
          : Value(quantiteFaite),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      corrigeLigneId: corrigeLigneId == null && nullToAbsent
          ? const Value.absent()
          : Value(corrigeLigneId),
      corrigeParId: corrigeParId == null && nullToAbsent
          ? const Value.absent()
          : Value(corrigeParId),
      source: Value(source),
      saisiParId: saisiParId == null && nullToAbsent
          ? const Value.absent()
          : Value(saisiParId),
      aVerifier: Value(aVerifier),
    );
  }

  factory Pointage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pointage(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      affectationId: serializer.fromJson<String>(json['affectationId']),
      ouvrierId: serializer.fromJson<String>(json['ouvrierId']),
      type: serializer.fromJson<String>(json['type']),
      motifPauseId: serializer.fromJson<String?>(json['motifPauseId']),
      horodatage: serializer.fromJson<DateTime>(json['horodatage']),
      quantiteFaite: serializer.fromJson<int?>(json['quantiteFaite']),
      note: serializer.fromJson<String?>(json['note']),
      corrigeLigneId: serializer.fromJson<String?>(json['corrigeLigneId']),
      corrigeParId: serializer.fromJson<String?>(json['corrigeParId']),
      source: serializer.fromJson<String>(json['source']),
      saisiParId: serializer.fromJson<String?>(json['saisiParId']),
      aVerifier: serializer.fromJson<bool>(json['aVerifier']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'affectationId': serializer.toJson<String>(affectationId),
      'ouvrierId': serializer.toJson<String>(ouvrierId),
      'type': serializer.toJson<String>(type),
      'motifPauseId': serializer.toJson<String?>(motifPauseId),
      'horodatage': serializer.toJson<DateTime>(horodatage),
      'quantiteFaite': serializer.toJson<int?>(quantiteFaite),
      'note': serializer.toJson<String?>(note),
      'corrigeLigneId': serializer.toJson<String?>(corrigeLigneId),
      'corrigeParId': serializer.toJson<String?>(corrigeParId),
      'source': serializer.toJson<String>(source),
      'saisiParId': serializer.toJson<String?>(saisiParId),
      'aVerifier': serializer.toJson<bool>(aVerifier),
    };
  }

  Pointage copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? affectationId,
    String? ouvrierId,
    String? type,
    Value<String?> motifPauseId = const Value.absent(),
    DateTime? horodatage,
    Value<int?> quantiteFaite = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> corrigeLigneId = const Value.absent(),
    Value<String?> corrigeParId = const Value.absent(),
    String? source,
    Value<String?> saisiParId = const Value.absent(),
    bool? aVerifier,
  }) => Pointage(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    affectationId: affectationId ?? this.affectationId,
    ouvrierId: ouvrierId ?? this.ouvrierId,
    type: type ?? this.type,
    motifPauseId: motifPauseId.present ? motifPauseId.value : this.motifPauseId,
    horodatage: horodatage ?? this.horodatage,
    quantiteFaite: quantiteFaite.present
        ? quantiteFaite.value
        : this.quantiteFaite,
    note: note.present ? note.value : this.note,
    corrigeLigneId: corrigeLigneId.present
        ? corrigeLigneId.value
        : this.corrigeLigneId,
    corrigeParId: corrigeParId.present ? corrigeParId.value : this.corrigeParId,
    source: source ?? this.source,
    saisiParId: saisiParId.present ? saisiParId.value : this.saisiParId,
    aVerifier: aVerifier ?? this.aVerifier,
  );
  Pointage copyWithCompanion(PointagesCompanion data) {
    return Pointage(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      affectationId: data.affectationId.present
          ? data.affectationId.value
          : this.affectationId,
      ouvrierId: data.ouvrierId.present ? data.ouvrierId.value : this.ouvrierId,
      type: data.type.present ? data.type.value : this.type,
      motifPauseId: data.motifPauseId.present
          ? data.motifPauseId.value
          : this.motifPauseId,
      horodatage: data.horodatage.present
          ? data.horodatage.value
          : this.horodatage,
      quantiteFaite: data.quantiteFaite.present
          ? data.quantiteFaite.value
          : this.quantiteFaite,
      note: data.note.present ? data.note.value : this.note,
      corrigeLigneId: data.corrigeLigneId.present
          ? data.corrigeLigneId.value
          : this.corrigeLigneId,
      corrigeParId: data.corrigeParId.present
          ? data.corrigeParId.value
          : this.corrigeParId,
      source: data.source.present ? data.source.value : this.source,
      saisiParId: data.saisiParId.present
          ? data.saisiParId.value
          : this.saisiParId,
      aVerifier: data.aVerifier.present ? data.aVerifier.value : this.aVerifier,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pointage(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('affectationId: $affectationId, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('type: $type, ')
          ..write('motifPauseId: $motifPauseId, ')
          ..write('horodatage: $horodatage, ')
          ..write('quantiteFaite: $quantiteFaite, ')
          ..write('note: $note, ')
          ..write('corrigeLigneId: $corrigeLigneId, ')
          ..write('corrigeParId: $corrigeParId, ')
          ..write('source: $source, ')
          ..write('saisiParId: $saisiParId, ')
          ..write('aVerifier: $aVerifier')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    affectationId,
    ouvrierId,
    type,
    motifPauseId,
    horodatage,
    quantiteFaite,
    note,
    corrigeLigneId,
    corrigeParId,
    source,
    saisiParId,
    aVerifier,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pointage &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.affectationId == this.affectationId &&
          other.ouvrierId == this.ouvrierId &&
          other.type == this.type &&
          other.motifPauseId == this.motifPauseId &&
          other.horodatage == this.horodatage &&
          other.quantiteFaite == this.quantiteFaite &&
          other.note == this.note &&
          other.corrigeLigneId == this.corrigeLigneId &&
          other.corrigeParId == this.corrigeParId &&
          other.source == this.source &&
          other.saisiParId == this.saisiParId &&
          other.aVerifier == this.aVerifier);
}

class PointagesCompanion extends UpdateCompanion<Pointage> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> affectationId;
  final Value<String> ouvrierId;
  final Value<String> type;
  final Value<String?> motifPauseId;
  final Value<DateTime> horodatage;
  final Value<int?> quantiteFaite;
  final Value<String?> note;
  final Value<String?> corrigeLigneId;
  final Value<String?> corrigeParId;
  final Value<String> source;
  final Value<String?> saisiParId;
  final Value<bool> aVerifier;
  final Value<int> rowid;
  const PointagesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.affectationId = const Value.absent(),
    this.ouvrierId = const Value.absent(),
    this.type = const Value.absent(),
    this.motifPauseId = const Value.absent(),
    this.horodatage = const Value.absent(),
    this.quantiteFaite = const Value.absent(),
    this.note = const Value.absent(),
    this.corrigeLigneId = const Value.absent(),
    this.corrigeParId = const Value.absent(),
    this.source = const Value.absent(),
    this.saisiParId = const Value.absent(),
    this.aVerifier = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PointagesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String affectationId,
    required String ouvrierId,
    required String type,
    this.motifPauseId = const Value.absent(),
    required DateTime horodatage,
    this.quantiteFaite = const Value.absent(),
    this.note = const Value.absent(),
    this.corrigeLigneId = const Value.absent(),
    this.corrigeParId = const Value.absent(),
    this.source = const Value.absent(),
    this.saisiParId = const Value.absent(),
    this.aVerifier = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : affectationId = Value(affectationId),
       ouvrierId = Value(ouvrierId),
       type = Value(type),
       horodatage = Value(horodatage);
  static Insertable<Pointage> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? affectationId,
    Expression<String>? ouvrierId,
    Expression<String>? type,
    Expression<String>? motifPauseId,
    Expression<DateTime>? horodatage,
    Expression<int>? quantiteFaite,
    Expression<String>? note,
    Expression<String>? corrigeLigneId,
    Expression<String>? corrigeParId,
    Expression<String>? source,
    Expression<String>? saisiParId,
    Expression<bool>? aVerifier,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (affectationId != null) 'affectation_id': affectationId,
      if (ouvrierId != null) 'ouvrier_id': ouvrierId,
      if (type != null) 'type': type,
      if (motifPauseId != null) 'motif_pause_id': motifPauseId,
      if (horodatage != null) 'horodatage': horodatage,
      if (quantiteFaite != null) 'quantite_faite': quantiteFaite,
      if (note != null) 'note': note,
      if (corrigeLigneId != null) 'corrige_ligne_id': corrigeLigneId,
      if (corrigeParId != null) 'corrige_par_id': corrigeParId,
      if (source != null) 'source': source,
      if (saisiParId != null) 'saisi_par_id': saisiParId,
      if (aVerifier != null) 'a_verifier': aVerifier,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PointagesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? affectationId,
    Value<String>? ouvrierId,
    Value<String>? type,
    Value<String?>? motifPauseId,
    Value<DateTime>? horodatage,
    Value<int?>? quantiteFaite,
    Value<String?>? note,
    Value<String?>? corrigeLigneId,
    Value<String?>? corrigeParId,
    Value<String>? source,
    Value<String?>? saisiParId,
    Value<bool>? aVerifier,
    Value<int>? rowid,
  }) {
    return PointagesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      affectationId: affectationId ?? this.affectationId,
      ouvrierId: ouvrierId ?? this.ouvrierId,
      type: type ?? this.type,
      motifPauseId: motifPauseId ?? this.motifPauseId,
      horodatage: horodatage ?? this.horodatage,
      quantiteFaite: quantiteFaite ?? this.quantiteFaite,
      note: note ?? this.note,
      corrigeLigneId: corrigeLigneId ?? this.corrigeLigneId,
      corrigeParId: corrigeParId ?? this.corrigeParId,
      source: source ?? this.source,
      saisiParId: saisiParId ?? this.saisiParId,
      aVerifier: aVerifier ?? this.aVerifier,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (affectationId.present) {
      map['affectation_id'] = Variable<String>(affectationId.value);
    }
    if (ouvrierId.present) {
      map['ouvrier_id'] = Variable<String>(ouvrierId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (motifPauseId.present) {
      map['motif_pause_id'] = Variable<String>(motifPauseId.value);
    }
    if (horodatage.present) {
      map['horodatage'] = Variable<DateTime>(horodatage.value);
    }
    if (quantiteFaite.present) {
      map['quantite_faite'] = Variable<int>(quantiteFaite.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (corrigeLigneId.present) {
      map['corrige_ligne_id'] = Variable<String>(corrigeLigneId.value);
    }
    if (corrigeParId.present) {
      map['corrige_par_id'] = Variable<String>(corrigeParId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (saisiParId.present) {
      map['saisi_par_id'] = Variable<String>(saisiParId.value);
    }
    if (aVerifier.present) {
      map['a_verifier'] = Variable<bool>(aVerifier.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PointagesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('affectationId: $affectationId, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('type: $type, ')
          ..write('motifPauseId: $motifPauseId, ')
          ..write('horodatage: $horodatage, ')
          ..write('quantiteFaite: $quantiteFaite, ')
          ..write('note: $note, ')
          ..write('corrigeLigneId: $corrigeLigneId, ')
          ..write('corrigeParId: $corrigeParId, ')
          ..write('source: $source, ')
          ..write('saisiParId: $saisiParId, ')
          ..write('aVerifier: $aVerifier, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ControlesTable extends Controles
    with TableInfo<$ControlesTable, Controle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ControlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lot (id)',
    ),
  );
  static const VerificationMeta _controleurIdMeta = const VerificationMeta(
    'controleurId',
  );
  @override
  late final GeneratedColumn<String> controleurId = GeneratedColumn<String>(
    'controleur_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _resultatMeta = const VerificationMeta(
    'resultat',
  );
  @override
  late final GeneratedColumn<String> resultat = GeneratedColumn<String>(
    'resultat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motifIdMeta = const VerificationMeta(
    'motifId',
  );
  @override
  late final GeneratedColumn<String> motifId = GeneratedColumn<String>(
    'motif_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES motif (id)',
    ),
  );
  static const VerificationMeta _motifTexteMeta = const VerificationMeta(
    'motifTexte',
  );
  @override
  late final GeneratedColumn<String> motifTexte = GeneratedColumn<String>(
    'motif_texte',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantiteControleeMeta = const VerificationMeta(
    'quantiteControlee',
  );
  @override
  late final GeneratedColumn<int> quantiteControlee = GeneratedColumn<int>(
    'quantite_controlee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantiteRejeteeMeta = const VerificationMeta(
    'quantiteRejetee',
  );
  @override
  late final GeneratedColumn<int> quantiteRejetee = GeneratedColumn<int>(
    'quantite_rejetee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoDefautMeta = const VerificationMeta(
    'photoDefaut',
  );
  @override
  late final GeneratedColumn<String> photoDefaut = GeneratedColumn<String>(
    'photo_defaut',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    lotId,
    controleurId,
    resultat,
    motifId,
    motifTexte,
    quantiteControlee,
    quantiteRejetee,
    mode,
    photoDefaut,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'controle';
  @override
  VerificationContext validateIntegrity(
    Insertable<Controle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    if (data.containsKey('controleur_id')) {
      context.handle(
        _controleurIdMeta,
        controleurId.isAcceptableOrUnknown(
          data['controleur_id']!,
          _controleurIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_controleurIdMeta);
    }
    if (data.containsKey('resultat')) {
      context.handle(
        _resultatMeta,
        resultat.isAcceptableOrUnknown(data['resultat']!, _resultatMeta),
      );
    } else if (isInserting) {
      context.missing(_resultatMeta);
    }
    if (data.containsKey('motif_id')) {
      context.handle(
        _motifIdMeta,
        motifId.isAcceptableOrUnknown(data['motif_id']!, _motifIdMeta),
      );
    }
    if (data.containsKey('motif_texte')) {
      context.handle(
        _motifTexteMeta,
        motifTexte.isAcceptableOrUnknown(data['motif_texte']!, _motifTexteMeta),
      );
    }
    if (data.containsKey('quantite_controlee')) {
      context.handle(
        _quantiteControleeMeta,
        quantiteControlee.isAcceptableOrUnknown(
          data['quantite_controlee']!,
          _quantiteControleeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantiteControleeMeta);
    }
    if (data.containsKey('quantite_rejetee')) {
      context.handle(
        _quantiteRejeteeMeta,
        quantiteRejetee.isAcceptableOrUnknown(
          data['quantite_rejetee']!,
          _quantiteRejeteeMeta,
        ),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('photo_defaut')) {
      context.handle(
        _photoDefautMeta,
        photoDefaut.isAcceptableOrUnknown(
          data['photo_defaut']!,
          _photoDefautMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Controle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Controle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      ),
      controleurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}controleur_id'],
      )!,
      resultat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resultat'],
      )!,
      motifId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif_id'],
      ),
      motifTexte: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif_texte'],
      ),
      quantiteControlee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_controlee'],
      )!,
      quantiteRejetee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_rejetee'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      photoDefaut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_defaut'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $ControlesTable createAlias(String alias) {
    return $ControlesTable(attachedDatabase, alias);
  }
}

class Controle extends DataClass implements Insertable<Controle> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String pieceId;
  final String? lotId;
  final String controleurId;

  /// `conforme`, `non_conforme`, `rebut`.
  final String resultat;

  /// Motif obligatoire pour un rejet (liste + texte libre).
  final String? motifId;
  final String? motifTexte;
  final int quantiteControlee;
  final int quantiteRejetee;

  /// `100` ou `echantillon`.
  final String mode;
  final String? photoDefaut;
  final DateTime date;
  const Controle({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.pieceId,
    this.lotId,
    required this.controleurId,
    required this.resultat,
    this.motifId,
    this.motifTexte,
    required this.quantiteControlee,
    required this.quantiteRejetee,
    required this.mode,
    this.photoDefaut,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['piece_id'] = Variable<String>(pieceId);
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<String>(lotId);
    }
    map['controleur_id'] = Variable<String>(controleurId);
    map['resultat'] = Variable<String>(resultat);
    if (!nullToAbsent || motifId != null) {
      map['motif_id'] = Variable<String>(motifId);
    }
    if (!nullToAbsent || motifTexte != null) {
      map['motif_texte'] = Variable<String>(motifTexte);
    }
    map['quantite_controlee'] = Variable<int>(quantiteControlee);
    map['quantite_rejetee'] = Variable<int>(quantiteRejetee);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || photoDefaut != null) {
      map['photo_defaut'] = Variable<String>(photoDefaut);
    }
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  ControlesCompanion toCompanion(bool nullToAbsent) {
    return ControlesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: Value(pieceId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
      controleurId: Value(controleurId),
      resultat: Value(resultat),
      motifId: motifId == null && nullToAbsent
          ? const Value.absent()
          : Value(motifId),
      motifTexte: motifTexte == null && nullToAbsent
          ? const Value.absent()
          : Value(motifTexte),
      quantiteControlee: Value(quantiteControlee),
      quantiteRejetee: Value(quantiteRejetee),
      mode: Value(mode),
      photoDefaut: photoDefaut == null && nullToAbsent
          ? const Value.absent()
          : Value(photoDefaut),
      date: Value(date),
    );
  }

  factory Controle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Controle(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      lotId: serializer.fromJson<String?>(json['lotId']),
      controleurId: serializer.fromJson<String>(json['controleurId']),
      resultat: serializer.fromJson<String>(json['resultat']),
      motifId: serializer.fromJson<String?>(json['motifId']),
      motifTexte: serializer.fromJson<String?>(json['motifTexte']),
      quantiteControlee: serializer.fromJson<int>(json['quantiteControlee']),
      quantiteRejetee: serializer.fromJson<int>(json['quantiteRejetee']),
      mode: serializer.fromJson<String>(json['mode']),
      photoDefaut: serializer.fromJson<String?>(json['photoDefaut']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String>(pieceId),
      'lotId': serializer.toJson<String?>(lotId),
      'controleurId': serializer.toJson<String>(controleurId),
      'resultat': serializer.toJson<String>(resultat),
      'motifId': serializer.toJson<String?>(motifId),
      'motifTexte': serializer.toJson<String?>(motifTexte),
      'quantiteControlee': serializer.toJson<int>(quantiteControlee),
      'quantiteRejetee': serializer.toJson<int>(quantiteRejetee),
      'mode': serializer.toJson<String>(mode),
      'photoDefaut': serializer.toJson<String?>(photoDefaut),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Controle copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? pieceId,
    Value<String?> lotId = const Value.absent(),
    String? controleurId,
    String? resultat,
    Value<String?> motifId = const Value.absent(),
    Value<String?> motifTexte = const Value.absent(),
    int? quantiteControlee,
    int? quantiteRejetee,
    String? mode,
    Value<String?> photoDefaut = const Value.absent(),
    DateTime? date,
  }) => Controle(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId ?? this.pieceId,
    lotId: lotId.present ? lotId.value : this.lotId,
    controleurId: controleurId ?? this.controleurId,
    resultat: resultat ?? this.resultat,
    motifId: motifId.present ? motifId.value : this.motifId,
    motifTexte: motifTexte.present ? motifTexte.value : this.motifTexte,
    quantiteControlee: quantiteControlee ?? this.quantiteControlee,
    quantiteRejetee: quantiteRejetee ?? this.quantiteRejetee,
    mode: mode ?? this.mode,
    photoDefaut: photoDefaut.present ? photoDefaut.value : this.photoDefaut,
    date: date ?? this.date,
  );
  Controle copyWithCompanion(ControlesCompanion data) {
    return Controle(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      controleurId: data.controleurId.present
          ? data.controleurId.value
          : this.controleurId,
      resultat: data.resultat.present ? data.resultat.value : this.resultat,
      motifId: data.motifId.present ? data.motifId.value : this.motifId,
      motifTexte: data.motifTexte.present
          ? data.motifTexte.value
          : this.motifTexte,
      quantiteControlee: data.quantiteControlee.present
          ? data.quantiteControlee.value
          : this.quantiteControlee,
      quantiteRejetee: data.quantiteRejetee.present
          ? data.quantiteRejetee.value
          : this.quantiteRejetee,
      mode: data.mode.present ? data.mode.value : this.mode,
      photoDefaut: data.photoDefaut.present
          ? data.photoDefaut.value
          : this.photoDefaut,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Controle(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('lotId: $lotId, ')
          ..write('controleurId: $controleurId, ')
          ..write('resultat: $resultat, ')
          ..write('motifId: $motifId, ')
          ..write('motifTexte: $motifTexte, ')
          ..write('quantiteControlee: $quantiteControlee, ')
          ..write('quantiteRejetee: $quantiteRejetee, ')
          ..write('mode: $mode, ')
          ..write('photoDefaut: $photoDefaut, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    lotId,
    controleurId,
    resultat,
    motifId,
    motifTexte,
    quantiteControlee,
    quantiteRejetee,
    mode,
    photoDefaut,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Controle &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.lotId == this.lotId &&
          other.controleurId == this.controleurId &&
          other.resultat == this.resultat &&
          other.motifId == this.motifId &&
          other.motifTexte == this.motifTexte &&
          other.quantiteControlee == this.quantiteControlee &&
          other.quantiteRejetee == this.quantiteRejetee &&
          other.mode == this.mode &&
          other.photoDefaut == this.photoDefaut &&
          other.date == this.date);
}

class ControlesCompanion extends UpdateCompanion<Controle> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> pieceId;
  final Value<String?> lotId;
  final Value<String> controleurId;
  final Value<String> resultat;
  final Value<String?> motifId;
  final Value<String?> motifTexte;
  final Value<int> quantiteControlee;
  final Value<int> quantiteRejetee;
  final Value<String> mode;
  final Value<String?> photoDefaut;
  final Value<DateTime> date;
  final Value<int> rowid;
  const ControlesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.controleurId = const Value.absent(),
    this.resultat = const Value.absent(),
    this.motifId = const Value.absent(),
    this.motifTexte = const Value.absent(),
    this.quantiteControlee = const Value.absent(),
    this.quantiteRejetee = const Value.absent(),
    this.mode = const Value.absent(),
    this.photoDefaut = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ControlesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String pieceId,
    this.lotId = const Value.absent(),
    required String controleurId,
    required String resultat,
    this.motifId = const Value.absent(),
    this.motifTexte = const Value.absent(),
    required int quantiteControlee,
    this.quantiteRejetee = const Value.absent(),
    required String mode,
    this.photoDefaut = const Value.absent(),
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : pieceId = Value(pieceId),
       controleurId = Value(controleurId),
       resultat = Value(resultat),
       quantiteControlee = Value(quantiteControlee),
       mode = Value(mode),
       date = Value(date);
  static Insertable<Controle> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<String>? lotId,
    Expression<String>? controleurId,
    Expression<String>? resultat,
    Expression<String>? motifId,
    Expression<String>? motifTexte,
    Expression<int>? quantiteControlee,
    Expression<int>? quantiteRejetee,
    Expression<String>? mode,
    Expression<String>? photoDefaut,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (lotId != null) 'lot_id': lotId,
      if (controleurId != null) 'controleur_id': controleurId,
      if (resultat != null) 'resultat': resultat,
      if (motifId != null) 'motif_id': motifId,
      if (motifTexte != null) 'motif_texte': motifTexte,
      if (quantiteControlee != null) 'quantite_controlee': quantiteControlee,
      if (quantiteRejetee != null) 'quantite_rejetee': quantiteRejetee,
      if (mode != null) 'mode': mode,
      if (photoDefaut != null) 'photo_defaut': photoDefaut,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ControlesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? pieceId,
    Value<String?>? lotId,
    Value<String>? controleurId,
    Value<String>? resultat,
    Value<String?>? motifId,
    Value<String?>? motifTexte,
    Value<int>? quantiteControlee,
    Value<int>? quantiteRejetee,
    Value<String>? mode,
    Value<String?>? photoDefaut,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return ControlesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      lotId: lotId ?? this.lotId,
      controleurId: controleurId ?? this.controleurId,
      resultat: resultat ?? this.resultat,
      motifId: motifId ?? this.motifId,
      motifTexte: motifTexte ?? this.motifTexte,
      quantiteControlee: quantiteControlee ?? this.quantiteControlee,
      quantiteRejetee: quantiteRejetee ?? this.quantiteRejetee,
      mode: mode ?? this.mode,
      photoDefaut: photoDefaut ?? this.photoDefaut,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (controleurId.present) {
      map['controleur_id'] = Variable<String>(controleurId.value);
    }
    if (resultat.present) {
      map['resultat'] = Variable<String>(resultat.value);
    }
    if (motifId.present) {
      map['motif_id'] = Variable<String>(motifId.value);
    }
    if (motifTexte.present) {
      map['motif_texte'] = Variable<String>(motifTexte.value);
    }
    if (quantiteControlee.present) {
      map['quantite_controlee'] = Variable<int>(quantiteControlee.value);
    }
    if (quantiteRejetee.present) {
      map['quantite_rejetee'] = Variable<int>(quantiteRejetee.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (photoDefaut.present) {
      map['photo_defaut'] = Variable<String>(photoDefaut.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ControlesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('lotId: $lotId, ')
          ..write('controleurId: $controleurId, ')
          ..write('resultat: $resultat, ')
          ..write('motifId: $motifId, ')
          ..write('motifTexte: $motifTexte, ')
          ..write('quantiteControlee: $quantiteControlee, ')
          ..write('quantiteRejetee: $quantiteRejetee, ')
          ..write('mode: $mode, ')
          ..write('photoDefaut: $photoDefaut, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MesuresTable extends Mesures with TableInfo<$MesuresTable, Mesure> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MesuresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _controleIdMeta = const VerificationMeta(
    'controleId',
  );
  @override
  late final GeneratedColumn<String> controleId = GeneratedColumn<String>(
    'controle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES controle (id)',
    ),
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coteNominaleMmMeta = const VerificationMeta(
    'coteNominaleMm',
  );
  @override
  late final GeneratedColumn<double> coteNominaleMm = GeneratedColumn<double>(
    'cote_nominale_mm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toleranceMinMmMeta = const VerificationMeta(
    'toleranceMinMm',
  );
  @override
  late final GeneratedColumn<double> toleranceMinMm = GeneratedColumn<double>(
    'tolerance_min_mm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toleranceMaxMmMeta = const VerificationMeta(
    'toleranceMaxMm',
  );
  @override
  late final GeneratedColumn<double> toleranceMaxMm = GeneratedColumn<double>(
    'tolerance_max_mm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valeurMesureeMmMeta = const VerificationMeta(
    'valeurMesureeMm',
  );
  @override
  late final GeneratedColumn<double> valeurMesureeMm = GeneratedColumn<double>(
    'valeur_mesuree_mm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    controleId,
    libelle,
    coteNominaleMm,
    toleranceMinMm,
    toleranceMaxMm,
    valeurMesureeMm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mesure';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mesure> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('controle_id')) {
      context.handle(
        _controleIdMeta,
        controleId.isAcceptableOrUnknown(data['controle_id']!, _controleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_controleIdMeta);
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    }
    if (data.containsKey('cote_nominale_mm')) {
      context.handle(
        _coteNominaleMmMeta,
        coteNominaleMm.isAcceptableOrUnknown(
          data['cote_nominale_mm']!,
          _coteNominaleMmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_coteNominaleMmMeta);
    }
    if (data.containsKey('tolerance_min_mm')) {
      context.handle(
        _toleranceMinMmMeta,
        toleranceMinMm.isAcceptableOrUnknown(
          data['tolerance_min_mm']!,
          _toleranceMinMmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toleranceMinMmMeta);
    }
    if (data.containsKey('tolerance_max_mm')) {
      context.handle(
        _toleranceMaxMmMeta,
        toleranceMaxMm.isAcceptableOrUnknown(
          data['tolerance_max_mm']!,
          _toleranceMaxMmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toleranceMaxMmMeta);
    }
    if (data.containsKey('valeur_mesuree_mm')) {
      context.handle(
        _valeurMesureeMmMeta,
        valeurMesureeMm.isAcceptableOrUnknown(
          data['valeur_mesuree_mm']!,
          _valeurMesureeMmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_valeurMesureeMmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mesure map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mesure(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      controleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}controle_id'],
      )!,
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      ),
      coteNominaleMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cote_nominale_mm'],
      )!,
      toleranceMinMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tolerance_min_mm'],
      )!,
      toleranceMaxMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tolerance_max_mm'],
      )!,
      valeurMesureeMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valeur_mesuree_mm'],
      )!,
    );
  }

  @override
  $MesuresTable createAlias(String alias) {
    return $MesuresTable(attachedDatabase, alias);
  }
}

class Mesure extends DataClass implements Insertable<Mesure> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String controleId;
  final String? libelle;
  final double coteNominaleMm;
  final double toleranceMinMm;
  final double toleranceMaxMm;
  final double valeurMesureeMm;
  const Mesure({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.controleId,
    this.libelle,
    required this.coteNominaleMm,
    required this.toleranceMinMm,
    required this.toleranceMaxMm,
    required this.valeurMesureeMm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['controle_id'] = Variable<String>(controleId);
    if (!nullToAbsent || libelle != null) {
      map['libelle'] = Variable<String>(libelle);
    }
    map['cote_nominale_mm'] = Variable<double>(coteNominaleMm);
    map['tolerance_min_mm'] = Variable<double>(toleranceMinMm);
    map['tolerance_max_mm'] = Variable<double>(toleranceMaxMm);
    map['valeur_mesuree_mm'] = Variable<double>(valeurMesureeMm);
    return map;
  }

  MesuresCompanion toCompanion(bool nullToAbsent) {
    return MesuresCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      controleId: Value(controleId),
      libelle: libelle == null && nullToAbsent
          ? const Value.absent()
          : Value(libelle),
      coteNominaleMm: Value(coteNominaleMm),
      toleranceMinMm: Value(toleranceMinMm),
      toleranceMaxMm: Value(toleranceMaxMm),
      valeurMesureeMm: Value(valeurMesureeMm),
    );
  }

  factory Mesure.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mesure(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      controleId: serializer.fromJson<String>(json['controleId']),
      libelle: serializer.fromJson<String?>(json['libelle']),
      coteNominaleMm: serializer.fromJson<double>(json['coteNominaleMm']),
      toleranceMinMm: serializer.fromJson<double>(json['toleranceMinMm']),
      toleranceMaxMm: serializer.fromJson<double>(json['toleranceMaxMm']),
      valeurMesureeMm: serializer.fromJson<double>(json['valeurMesureeMm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'controleId': serializer.toJson<String>(controleId),
      'libelle': serializer.toJson<String?>(libelle),
      'coteNominaleMm': serializer.toJson<double>(coteNominaleMm),
      'toleranceMinMm': serializer.toJson<double>(toleranceMinMm),
      'toleranceMaxMm': serializer.toJson<double>(toleranceMaxMm),
      'valeurMesureeMm': serializer.toJson<double>(valeurMesureeMm),
    };
  }

  Mesure copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? controleId,
    Value<String?> libelle = const Value.absent(),
    double? coteNominaleMm,
    double? toleranceMinMm,
    double? toleranceMaxMm,
    double? valeurMesureeMm,
  }) => Mesure(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    controleId: controleId ?? this.controleId,
    libelle: libelle.present ? libelle.value : this.libelle,
    coteNominaleMm: coteNominaleMm ?? this.coteNominaleMm,
    toleranceMinMm: toleranceMinMm ?? this.toleranceMinMm,
    toleranceMaxMm: toleranceMaxMm ?? this.toleranceMaxMm,
    valeurMesureeMm: valeurMesureeMm ?? this.valeurMesureeMm,
  );
  Mesure copyWithCompanion(MesuresCompanion data) {
    return Mesure(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      controleId: data.controleId.present
          ? data.controleId.value
          : this.controleId,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      coteNominaleMm: data.coteNominaleMm.present
          ? data.coteNominaleMm.value
          : this.coteNominaleMm,
      toleranceMinMm: data.toleranceMinMm.present
          ? data.toleranceMinMm.value
          : this.toleranceMinMm,
      toleranceMaxMm: data.toleranceMaxMm.present
          ? data.toleranceMaxMm.value
          : this.toleranceMaxMm,
      valeurMesureeMm: data.valeurMesureeMm.present
          ? data.valeurMesureeMm.value
          : this.valeurMesureeMm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mesure(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('controleId: $controleId, ')
          ..write('libelle: $libelle, ')
          ..write('coteNominaleMm: $coteNominaleMm, ')
          ..write('toleranceMinMm: $toleranceMinMm, ')
          ..write('toleranceMaxMm: $toleranceMaxMm, ')
          ..write('valeurMesureeMm: $valeurMesureeMm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    controleId,
    libelle,
    coteNominaleMm,
    toleranceMinMm,
    toleranceMaxMm,
    valeurMesureeMm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mesure &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.controleId == this.controleId &&
          other.libelle == this.libelle &&
          other.coteNominaleMm == this.coteNominaleMm &&
          other.toleranceMinMm == this.toleranceMinMm &&
          other.toleranceMaxMm == this.toleranceMaxMm &&
          other.valeurMesureeMm == this.valeurMesureeMm);
}

class MesuresCompanion extends UpdateCompanion<Mesure> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> controleId;
  final Value<String?> libelle;
  final Value<double> coteNominaleMm;
  final Value<double> toleranceMinMm;
  final Value<double> toleranceMaxMm;
  final Value<double> valeurMesureeMm;
  final Value<int> rowid;
  const MesuresCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.controleId = const Value.absent(),
    this.libelle = const Value.absent(),
    this.coteNominaleMm = const Value.absent(),
    this.toleranceMinMm = const Value.absent(),
    this.toleranceMaxMm = const Value.absent(),
    this.valeurMesureeMm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MesuresCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String controleId,
    this.libelle = const Value.absent(),
    required double coteNominaleMm,
    required double toleranceMinMm,
    required double toleranceMaxMm,
    required double valeurMesureeMm,
    this.rowid = const Value.absent(),
  }) : controleId = Value(controleId),
       coteNominaleMm = Value(coteNominaleMm),
       toleranceMinMm = Value(toleranceMinMm),
       toleranceMaxMm = Value(toleranceMaxMm),
       valeurMesureeMm = Value(valeurMesureeMm);
  static Insertable<Mesure> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? controleId,
    Expression<String>? libelle,
    Expression<double>? coteNominaleMm,
    Expression<double>? toleranceMinMm,
    Expression<double>? toleranceMaxMm,
    Expression<double>? valeurMesureeMm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (controleId != null) 'controle_id': controleId,
      if (libelle != null) 'libelle': libelle,
      if (coteNominaleMm != null) 'cote_nominale_mm': coteNominaleMm,
      if (toleranceMinMm != null) 'tolerance_min_mm': toleranceMinMm,
      if (toleranceMaxMm != null) 'tolerance_max_mm': toleranceMaxMm,
      if (valeurMesureeMm != null) 'valeur_mesuree_mm': valeurMesureeMm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MesuresCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? controleId,
    Value<String?>? libelle,
    Value<double>? coteNominaleMm,
    Value<double>? toleranceMinMm,
    Value<double>? toleranceMaxMm,
    Value<double>? valeurMesureeMm,
    Value<int>? rowid,
  }) {
    return MesuresCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      controleId: controleId ?? this.controleId,
      libelle: libelle ?? this.libelle,
      coteNominaleMm: coteNominaleMm ?? this.coteNominaleMm,
      toleranceMinMm: toleranceMinMm ?? this.toleranceMinMm,
      toleranceMaxMm: toleranceMaxMm ?? this.toleranceMaxMm,
      valeurMesureeMm: valeurMesureeMm ?? this.valeurMesureeMm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (controleId.present) {
      map['controle_id'] = Variable<String>(controleId.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (coteNominaleMm.present) {
      map['cote_nominale_mm'] = Variable<double>(coteNominaleMm.value);
    }
    if (toleranceMinMm.present) {
      map['tolerance_min_mm'] = Variable<double>(toleranceMinMm.value);
    }
    if (toleranceMaxMm.present) {
      map['tolerance_max_mm'] = Variable<double>(toleranceMaxMm.value);
    }
    if (valeurMesureeMm.present) {
      map['valeur_mesuree_mm'] = Variable<double>(valeurMesureeMm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MesuresCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('controleId: $controleId, ')
          ..write('libelle: $libelle, ')
          ..write('coteNominaleMm: $coteNominaleMm, ')
          ..write('toleranceMinMm: $toleranceMinMm, ')
          ..write('toleranceMaxMm: $toleranceMaxMm, ')
          ..write('valeurMesureeMm: $valeurMesureeMm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchatsTable extends Achats with TableInfo<$AchatsTable, Achat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _matiereIdMeta = const VerificationMeta(
    'matiereId',
  );
  @override
  late final GeneratedColumn<String> matiereId = GeneratedColumn<String>(
    'matiere_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matiere (id)',
    ),
  );
  static const VerificationMeta _fournisseurMeta = const VerificationMeta(
    'fournisseur',
  );
  @override
  late final GeneratedColumn<String> fournisseur = GeneratedColumn<String>(
    'fournisseur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<double> quantite = GeneratedColumn<double>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uniteMeta = const VerificationMeta('unite');
  @override
  late final GeneratedColumn<String> unite = GeneratedColumn<String>(
    'unite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _prixMeta = const VerificationMeta('prix');
  @override
  late final GeneratedColumn<double> prix = GeneratedColumn<double>(
    'prix',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateReceptionMeta = const VerificationMeta(
    'dateReception',
  );
  @override
  late final GeneratedColumn<DateTime> dateReception =
      GeneratedColumn<DateTime>(
        'date_reception',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('valide'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    matiereId,
    fournisseur,
    quantite,
    unite,
    prix,
    dateReception,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achat';
  @override
  VerificationContext validateIntegrity(
    Insertable<Achat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    }
    if (data.containsKey('matiere_id')) {
      context.handle(
        _matiereIdMeta,
        matiereId.isAcceptableOrUnknown(data['matiere_id']!, _matiereIdMeta),
      );
    }
    if (data.containsKey('fournisseur')) {
      context.handle(
        _fournisseurMeta,
        fournisseur.isAcceptableOrUnknown(
          data['fournisseur']!,
          _fournisseurMeta,
        ),
      );
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('unite')) {
      context.handle(
        _uniteMeta,
        unite.isAcceptableOrUnknown(data['unite']!, _uniteMeta),
      );
    }
    if (data.containsKey('prix')) {
      context.handle(
        _prixMeta,
        prix.isAcceptableOrUnknown(data['prix']!, _prixMeta),
      );
    }
    if (data.containsKey('date_reception')) {
      context.handle(
        _dateReceptionMeta,
        dateReception.isAcceptableOrUnknown(
          data['date_reception']!,
          _dateReceptionMeta,
        ),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Achat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      ),
      matiereId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matiere_id'],
      ),
      fournisseur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fournisseur'],
      ),
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantite'],
      )!,
      unite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unite'],
      )!,
      prix: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix'],
      ),
      dateReception: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_reception'],
      ),
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $AchatsTable createAlias(String alias) {
    return $AchatsTable(attachedDatabase, alias);
  }
}

class Achat extends DataClass implements Insertable<Achat> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String? pieceId;
  final String? matiereId;
  final String? fournisseur;

  /// Quantité réellement achetée (obligatoire pour confirmer), dans `unite`.
  final double quantite;
  final String unite;

  /// Prix total en DA.
  final double? prix;
  final DateTime? dateReception;

  /// `valide` ou `annule` (Retour arrière : jamais effacé).
  final String statut;
  const Achat({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    this.pieceId,
    this.matiereId,
    this.fournisseur,
    required this.quantite,
    required this.unite,
    this.prix,
    this.dateReception,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    if (!nullToAbsent || pieceId != null) {
      map['piece_id'] = Variable<String>(pieceId);
    }
    if (!nullToAbsent || matiereId != null) {
      map['matiere_id'] = Variable<String>(matiereId);
    }
    if (!nullToAbsent || fournisseur != null) {
      map['fournisseur'] = Variable<String>(fournisseur);
    }
    map['quantite'] = Variable<double>(quantite);
    map['unite'] = Variable<String>(unite);
    if (!nullToAbsent || prix != null) {
      map['prix'] = Variable<double>(prix);
    }
    if (!nullToAbsent || dateReception != null) {
      map['date_reception'] = Variable<DateTime>(dateReception);
    }
    map['statut'] = Variable<String>(statut);
    return map;
  }

  AchatsCompanion toCompanion(bool nullToAbsent) {
    return AchatsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: pieceId == null && nullToAbsent
          ? const Value.absent()
          : Value(pieceId),
      matiereId: matiereId == null && nullToAbsent
          ? const Value.absent()
          : Value(matiereId),
      fournisseur: fournisseur == null && nullToAbsent
          ? const Value.absent()
          : Value(fournisseur),
      quantite: Value(quantite),
      unite: Value(unite),
      prix: prix == null && nullToAbsent ? const Value.absent() : Value(prix),
      dateReception: dateReception == null && nullToAbsent
          ? const Value.absent()
          : Value(dateReception),
      statut: Value(statut),
    );
  }

  factory Achat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Achat(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String?>(json['pieceId']),
      matiereId: serializer.fromJson<String?>(json['matiereId']),
      fournisseur: serializer.fromJson<String?>(json['fournisseur']),
      quantite: serializer.fromJson<double>(json['quantite']),
      unite: serializer.fromJson<String>(json['unite']),
      prix: serializer.fromJson<double?>(json['prix']),
      dateReception: serializer.fromJson<DateTime?>(json['dateReception']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String?>(pieceId),
      'matiereId': serializer.toJson<String?>(matiereId),
      'fournisseur': serializer.toJson<String?>(fournisseur),
      'quantite': serializer.toJson<double>(quantite),
      'unite': serializer.toJson<String>(unite),
      'prix': serializer.toJson<double?>(prix),
      'dateReception': serializer.toJson<DateTime?>(dateReception),
      'statut': serializer.toJson<String>(statut),
    };
  }

  Achat copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    Value<String?> pieceId = const Value.absent(),
    Value<String?> matiereId = const Value.absent(),
    Value<String?> fournisseur = const Value.absent(),
    double? quantite,
    String? unite,
    Value<double?> prix = const Value.absent(),
    Value<DateTime?> dateReception = const Value.absent(),
    String? statut,
  }) => Achat(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId.present ? pieceId.value : this.pieceId,
    matiereId: matiereId.present ? matiereId.value : this.matiereId,
    fournisseur: fournisseur.present ? fournisseur.value : this.fournisseur,
    quantite: quantite ?? this.quantite,
    unite: unite ?? this.unite,
    prix: prix.present ? prix.value : this.prix,
    dateReception: dateReception.present
        ? dateReception.value
        : this.dateReception,
    statut: statut ?? this.statut,
  );
  Achat copyWithCompanion(AchatsCompanion data) {
    return Achat(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      matiereId: data.matiereId.present ? data.matiereId.value : this.matiereId,
      fournisseur: data.fournisseur.present
          ? data.fournisseur.value
          : this.fournisseur,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      unite: data.unite.present ? data.unite.value : this.unite,
      prix: data.prix.present ? data.prix.value : this.prix,
      dateReception: data.dateReception.present
          ? data.dateReception.value
          : this.dateReception,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Achat(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('matiereId: $matiereId, ')
          ..write('fournisseur: $fournisseur, ')
          ..write('quantite: $quantite, ')
          ..write('unite: $unite, ')
          ..write('prix: $prix, ')
          ..write('dateReception: $dateReception, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    matiereId,
    fournisseur,
    quantite,
    unite,
    prix,
    dateReception,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Achat &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.matiereId == this.matiereId &&
          other.fournisseur == this.fournisseur &&
          other.quantite == this.quantite &&
          other.unite == this.unite &&
          other.prix == this.prix &&
          other.dateReception == this.dateReception &&
          other.statut == this.statut);
}

class AchatsCompanion extends UpdateCompanion<Achat> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String?> pieceId;
  final Value<String?> matiereId;
  final Value<String?> fournisseur;
  final Value<double> quantite;
  final Value<String> unite;
  final Value<double?> prix;
  final Value<DateTime?> dateReception;
  final Value<String> statut;
  final Value<int> rowid;
  const AchatsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.matiereId = const Value.absent(),
    this.fournisseur = const Value.absent(),
    this.quantite = const Value.absent(),
    this.unite = const Value.absent(),
    this.prix = const Value.absent(),
    this.dateReception = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchatsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.matiereId = const Value.absent(),
    this.fournisseur = const Value.absent(),
    required double quantite,
    this.unite = const Value.absent(),
    this.prix = const Value.absent(),
    this.dateReception = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : quantite = Value(quantite);
  static Insertable<Achat> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<String>? matiereId,
    Expression<String>? fournisseur,
    Expression<double>? quantite,
    Expression<String>? unite,
    Expression<double>? prix,
    Expression<DateTime>? dateReception,
    Expression<String>? statut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (matiereId != null) 'matiere_id': matiereId,
      if (fournisseur != null) 'fournisseur': fournisseur,
      if (quantite != null) 'quantite': quantite,
      if (unite != null) 'unite': unite,
      if (prix != null) 'prix': prix,
      if (dateReception != null) 'date_reception': dateReception,
      if (statut != null) 'statut': statut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchatsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String?>? pieceId,
    Value<String?>? matiereId,
    Value<String?>? fournisseur,
    Value<double>? quantite,
    Value<String>? unite,
    Value<double?>? prix,
    Value<DateTime?>? dateReception,
    Value<String>? statut,
    Value<int>? rowid,
  }) {
    return AchatsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      matiereId: matiereId ?? this.matiereId,
      fournisseur: fournisseur ?? this.fournisseur,
      quantite: quantite ?? this.quantite,
      unite: unite ?? this.unite,
      prix: prix ?? this.prix,
      dateReception: dateReception ?? this.dateReception,
      statut: statut ?? this.statut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (matiereId.present) {
      map['matiere_id'] = Variable<String>(matiereId.value);
    }
    if (fournisseur.present) {
      map['fournisseur'] = Variable<String>(fournisseur.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<double>(quantite.value);
    }
    if (unite.present) {
      map['unite'] = Variable<String>(unite.value);
    }
    if (prix.present) {
      map['prix'] = Variable<double>(prix.value);
    }
    if (dateReception.present) {
      map['date_reception'] = Variable<DateTime>(dateReception.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchatsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('matiereId: $matiereId, ')
          ..write('fournisseur: $fournisseur, ')
          ..write('quantite: $quantite, ')
          ..write('unite: $unite, ')
          ..write('prix: $prix, ')
          ..write('dateReception: $dateReception, ')
          ..write('statut: $statut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SousTraitancesTable extends SousTraitances
    with TableInfo<$SousTraitancesTable, SousTraitance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SousTraitancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _fournisseurMeta = const VerificationMeta(
    'fournisseur',
  );
  @override
  late final GeneratedColumn<String> fournisseur = GeneratedColumn<String>(
    'fournisseur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _objetMeta = const VerificationMeta('objet');
  @override
  late final GeneratedColumn<String> objet = GeneratedColumn<String>(
    'objet',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateSortieMeta = const VerificationMeta(
    'dateSortie',
  );
  @override
  late final GeneratedColumn<DateTime> dateSortie = GeneratedColumn<DateTime>(
    'date_sortie',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _retourPrevuMeta = const VerificationMeta(
    'retourPrevu',
  );
  @override
  late final GeneratedColumn<DateTime> retourPrevu = GeneratedColumn<DateTime>(
    'retour_prevu',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateRetourMeta = const VerificationMeta(
    'dateRetour',
  );
  @override
  late final GeneratedColumn<DateTime> dateRetour = GeneratedColumn<DateTime>(
    'date_retour',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coutMeta = const VerificationMeta('cout');
  @override
  late final GeneratedColumn<double> cout = GeneratedColumn<double>(
    'cout',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    fournisseur,
    objet,
    dateSortie,
    retourPrevu,
    dateRetour,
    cout,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sous_traitance';
  @override
  VerificationContext validateIntegrity(
    Insertable<SousTraitance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('fournisseur')) {
      context.handle(
        _fournisseurMeta,
        fournisseur.isAcceptableOrUnknown(
          data['fournisseur']!,
          _fournisseurMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fournisseurMeta);
    }
    if (data.containsKey('objet')) {
      context.handle(
        _objetMeta,
        objet.isAcceptableOrUnknown(data['objet']!, _objetMeta),
      );
    }
    if (data.containsKey('date_sortie')) {
      context.handle(
        _dateSortieMeta,
        dateSortie.isAcceptableOrUnknown(data['date_sortie']!, _dateSortieMeta),
      );
    } else if (isInserting) {
      context.missing(_dateSortieMeta);
    }
    if (data.containsKey('retour_prevu')) {
      context.handle(
        _retourPrevuMeta,
        retourPrevu.isAcceptableOrUnknown(
          data['retour_prevu']!,
          _retourPrevuMeta,
        ),
      );
    }
    if (data.containsKey('date_retour')) {
      context.handle(
        _dateRetourMeta,
        dateRetour.isAcceptableOrUnknown(data['date_retour']!, _dateRetourMeta),
      );
    }
    if (data.containsKey('cout')) {
      context.handle(
        _coutMeta,
        cout.isAcceptableOrUnknown(data['cout']!, _coutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SousTraitance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SousTraitance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      fournisseur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fournisseur'],
      )!,
      objet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}objet'],
      ),
      dateSortie: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_sortie'],
      )!,
      retourPrevu: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}retour_prevu'],
      ),
      dateRetour: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_retour'],
      ),
      cout: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cout'],
      ),
    );
  }

  @override
  $SousTraitancesTable createAlias(String alias) {
    return $SousTraitancesTable(attachedDatabase, alias);
  }
}

class SousTraitance extends DataClass implements Insertable<SousTraitance> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String pieceId;
  final String fournisseur;
  final String? objet;
  final DateTime dateSortie;
  final DateTime? retourPrevu;
  final DateTime? dateRetour;

  /// Coût en DA (entre dans les frais externes).
  final double? cout;
  const SousTraitance({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.pieceId,
    required this.fournisseur,
    this.objet,
    required this.dateSortie,
    this.retourPrevu,
    this.dateRetour,
    this.cout,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['piece_id'] = Variable<String>(pieceId);
    map['fournisseur'] = Variable<String>(fournisseur);
    if (!nullToAbsent || objet != null) {
      map['objet'] = Variable<String>(objet);
    }
    map['date_sortie'] = Variable<DateTime>(dateSortie);
    if (!nullToAbsent || retourPrevu != null) {
      map['retour_prevu'] = Variable<DateTime>(retourPrevu);
    }
    if (!nullToAbsent || dateRetour != null) {
      map['date_retour'] = Variable<DateTime>(dateRetour);
    }
    if (!nullToAbsent || cout != null) {
      map['cout'] = Variable<double>(cout);
    }
    return map;
  }

  SousTraitancesCompanion toCompanion(bool nullToAbsent) {
    return SousTraitancesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: Value(pieceId),
      fournisseur: Value(fournisseur),
      objet: objet == null && nullToAbsent
          ? const Value.absent()
          : Value(objet),
      dateSortie: Value(dateSortie),
      retourPrevu: retourPrevu == null && nullToAbsent
          ? const Value.absent()
          : Value(retourPrevu),
      dateRetour: dateRetour == null && nullToAbsent
          ? const Value.absent()
          : Value(dateRetour),
      cout: cout == null && nullToAbsent ? const Value.absent() : Value(cout),
    );
  }

  factory SousTraitance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SousTraitance(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      fournisseur: serializer.fromJson<String>(json['fournisseur']),
      objet: serializer.fromJson<String?>(json['objet']),
      dateSortie: serializer.fromJson<DateTime>(json['dateSortie']),
      retourPrevu: serializer.fromJson<DateTime?>(json['retourPrevu']),
      dateRetour: serializer.fromJson<DateTime?>(json['dateRetour']),
      cout: serializer.fromJson<double?>(json['cout']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String>(pieceId),
      'fournisseur': serializer.toJson<String>(fournisseur),
      'objet': serializer.toJson<String?>(objet),
      'dateSortie': serializer.toJson<DateTime>(dateSortie),
      'retourPrevu': serializer.toJson<DateTime?>(retourPrevu),
      'dateRetour': serializer.toJson<DateTime?>(dateRetour),
      'cout': serializer.toJson<double?>(cout),
    };
  }

  SousTraitance copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? pieceId,
    String? fournisseur,
    Value<String?> objet = const Value.absent(),
    DateTime? dateSortie,
    Value<DateTime?> retourPrevu = const Value.absent(),
    Value<DateTime?> dateRetour = const Value.absent(),
    Value<double?> cout = const Value.absent(),
  }) => SousTraitance(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId ?? this.pieceId,
    fournisseur: fournisseur ?? this.fournisseur,
    objet: objet.present ? objet.value : this.objet,
    dateSortie: dateSortie ?? this.dateSortie,
    retourPrevu: retourPrevu.present ? retourPrevu.value : this.retourPrevu,
    dateRetour: dateRetour.present ? dateRetour.value : this.dateRetour,
    cout: cout.present ? cout.value : this.cout,
  );
  SousTraitance copyWithCompanion(SousTraitancesCompanion data) {
    return SousTraitance(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      fournisseur: data.fournisseur.present
          ? data.fournisseur.value
          : this.fournisseur,
      objet: data.objet.present ? data.objet.value : this.objet,
      dateSortie: data.dateSortie.present
          ? data.dateSortie.value
          : this.dateSortie,
      retourPrevu: data.retourPrevu.present
          ? data.retourPrevu.value
          : this.retourPrevu,
      dateRetour: data.dateRetour.present
          ? data.dateRetour.value
          : this.dateRetour,
      cout: data.cout.present ? data.cout.value : this.cout,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SousTraitance(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('fournisseur: $fournisseur, ')
          ..write('objet: $objet, ')
          ..write('dateSortie: $dateSortie, ')
          ..write('retourPrevu: $retourPrevu, ')
          ..write('dateRetour: $dateRetour, ')
          ..write('cout: $cout')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    fournisseur,
    objet,
    dateSortie,
    retourPrevu,
    dateRetour,
    cout,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SousTraitance &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.fournisseur == this.fournisseur &&
          other.objet == this.objet &&
          other.dateSortie == this.dateSortie &&
          other.retourPrevu == this.retourPrevu &&
          other.dateRetour == this.dateRetour &&
          other.cout == this.cout);
}

class SousTraitancesCompanion extends UpdateCompanion<SousTraitance> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> pieceId;
  final Value<String> fournisseur;
  final Value<String?> objet;
  final Value<DateTime> dateSortie;
  final Value<DateTime?> retourPrevu;
  final Value<DateTime?> dateRetour;
  final Value<double?> cout;
  final Value<int> rowid;
  const SousTraitancesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.fournisseur = const Value.absent(),
    this.objet = const Value.absent(),
    this.dateSortie = const Value.absent(),
    this.retourPrevu = const Value.absent(),
    this.dateRetour = const Value.absent(),
    this.cout = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SousTraitancesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String pieceId,
    required String fournisseur,
    this.objet = const Value.absent(),
    required DateTime dateSortie,
    this.retourPrevu = const Value.absent(),
    this.dateRetour = const Value.absent(),
    this.cout = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : pieceId = Value(pieceId),
       fournisseur = Value(fournisseur),
       dateSortie = Value(dateSortie);
  static Insertable<SousTraitance> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<String>? fournisseur,
    Expression<String>? objet,
    Expression<DateTime>? dateSortie,
    Expression<DateTime>? retourPrevu,
    Expression<DateTime>? dateRetour,
    Expression<double>? cout,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (fournisseur != null) 'fournisseur': fournisseur,
      if (objet != null) 'objet': objet,
      if (dateSortie != null) 'date_sortie': dateSortie,
      if (retourPrevu != null) 'retour_prevu': retourPrevu,
      if (dateRetour != null) 'date_retour': dateRetour,
      if (cout != null) 'cout': cout,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SousTraitancesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? pieceId,
    Value<String>? fournisseur,
    Value<String?>? objet,
    Value<DateTime>? dateSortie,
    Value<DateTime?>? retourPrevu,
    Value<DateTime?>? dateRetour,
    Value<double?>? cout,
    Value<int>? rowid,
  }) {
    return SousTraitancesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      fournisseur: fournisseur ?? this.fournisseur,
      objet: objet ?? this.objet,
      dateSortie: dateSortie ?? this.dateSortie,
      retourPrevu: retourPrevu ?? this.retourPrevu,
      dateRetour: dateRetour ?? this.dateRetour,
      cout: cout ?? this.cout,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (fournisseur.present) {
      map['fournisseur'] = Variable<String>(fournisseur.value);
    }
    if (objet.present) {
      map['objet'] = Variable<String>(objet.value);
    }
    if (dateSortie.present) {
      map['date_sortie'] = Variable<DateTime>(dateSortie.value);
    }
    if (retourPrevu.present) {
      map['retour_prevu'] = Variable<DateTime>(retourPrevu.value);
    }
    if (dateRetour.present) {
      map['date_retour'] = Variable<DateTime>(dateRetour.value);
    }
    if (cout.present) {
      map['cout'] = Variable<double>(cout.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SousTraitancesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('fournisseur: $fournisseur, ')
          ..write('objet: $objet, ')
          ..write('dateSortie: $dateSortie, ')
          ..write('retourPrevu: $retourPrevu, ')
          ..write('dateRetour: $dateRetour, ')
          ..write('cout: $cout, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FichesImprimeesTable extends FichesImprimees
    with TableInfo<$FichesImprimeesTable, FichesImprimee> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FichesImprimeesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _affectationIdMeta = const VerificationMeta(
    'affectationId',
  );
  @override
  late final GeneratedColumn<String> affectationId = GeneratedColumn<String>(
    'affectation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES affectation (id)',
    ),
  );
  static const VerificationMeta _ouvrierIdMeta = const VerificationMeta(
    'ouvrierId',
  );
  @override
  late final GeneratedColumn<String> ouvrierId = GeneratedColumn<String>(
    'ouvrier_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _dateImpressionMeta = const VerificationMeta(
    'dateImpression',
  );
  @override
  late final GeneratedColumn<DateTime> dateImpression =
      GeneratedColumn<DateTime>(
        'date_impression',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('A5'),
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en_attente'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    affectationId,
    ouvrierId,
    dateImpression,
    format,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fiche_imprimee';
  @override
  VerificationContext validateIntegrity(
    Insertable<FichesImprimee> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('affectation_id')) {
      context.handle(
        _affectationIdMeta,
        affectationId.isAcceptableOrUnknown(
          data['affectation_id']!,
          _affectationIdMeta,
        ),
      );
    }
    if (data.containsKey('ouvrier_id')) {
      context.handle(
        _ouvrierIdMeta,
        ouvrierId.isAcceptableOrUnknown(data['ouvrier_id']!, _ouvrierIdMeta),
      );
    }
    if (data.containsKey('date_impression')) {
      context.handle(
        _dateImpressionMeta,
        dateImpression.isAcceptableOrUnknown(
          data['date_impression']!,
          _dateImpressionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateImpressionMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FichesImprimee map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FichesImprimee(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      affectationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}affectation_id'],
      ),
      ouvrierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ouvrier_id'],
      ),
      dateImpression: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_impression'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $FichesImprimeesTable createAlias(String alias) {
    return $FichesImprimeesTable(attachedDatabase, alias);
  }
}

class FichesImprimee extends DataClass implements Insertable<FichesImprimee> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String pieceId;
  final String? affectationId;
  final String? ouvrierId;
  final DateTime dateImpression;

  /// `A5` ou `A4`.
  final String format;

  /// `en_attente`, `saisie`, `remplacee_par_telephone`, `ignoree`.
  final String statut;
  const FichesImprimee({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.pieceId,
    this.affectationId,
    this.ouvrierId,
    required this.dateImpression,
    required this.format,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['piece_id'] = Variable<String>(pieceId);
    if (!nullToAbsent || affectationId != null) {
      map['affectation_id'] = Variable<String>(affectationId);
    }
    if (!nullToAbsent || ouvrierId != null) {
      map['ouvrier_id'] = Variable<String>(ouvrierId);
    }
    map['date_impression'] = Variable<DateTime>(dateImpression);
    map['format'] = Variable<String>(format);
    map['statut'] = Variable<String>(statut);
    return map;
  }

  FichesImprimeesCompanion toCompanion(bool nullToAbsent) {
    return FichesImprimeesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: Value(pieceId),
      affectationId: affectationId == null && nullToAbsent
          ? const Value.absent()
          : Value(affectationId),
      ouvrierId: ouvrierId == null && nullToAbsent
          ? const Value.absent()
          : Value(ouvrierId),
      dateImpression: Value(dateImpression),
      format: Value(format),
      statut: Value(statut),
    );
  }

  factory FichesImprimee.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FichesImprimee(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      affectationId: serializer.fromJson<String?>(json['affectationId']),
      ouvrierId: serializer.fromJson<String?>(json['ouvrierId']),
      dateImpression: serializer.fromJson<DateTime>(json['dateImpression']),
      format: serializer.fromJson<String>(json['format']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String>(pieceId),
      'affectationId': serializer.toJson<String?>(affectationId),
      'ouvrierId': serializer.toJson<String?>(ouvrierId),
      'dateImpression': serializer.toJson<DateTime>(dateImpression),
      'format': serializer.toJson<String>(format),
      'statut': serializer.toJson<String>(statut),
    };
  }

  FichesImprimee copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? pieceId,
    Value<String?> affectationId = const Value.absent(),
    Value<String?> ouvrierId = const Value.absent(),
    DateTime? dateImpression,
    String? format,
    String? statut,
  }) => FichesImprimee(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId ?? this.pieceId,
    affectationId: affectationId.present
        ? affectationId.value
        : this.affectationId,
    ouvrierId: ouvrierId.present ? ouvrierId.value : this.ouvrierId,
    dateImpression: dateImpression ?? this.dateImpression,
    format: format ?? this.format,
    statut: statut ?? this.statut,
  );
  FichesImprimee copyWithCompanion(FichesImprimeesCompanion data) {
    return FichesImprimee(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      affectationId: data.affectationId.present
          ? data.affectationId.value
          : this.affectationId,
      ouvrierId: data.ouvrierId.present ? data.ouvrierId.value : this.ouvrierId,
      dateImpression: data.dateImpression.present
          ? data.dateImpression.value
          : this.dateImpression,
      format: data.format.present ? data.format.value : this.format,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FichesImprimee(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('affectationId: $affectationId, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('dateImpression: $dateImpression, ')
          ..write('format: $format, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    affectationId,
    ouvrierId,
    dateImpression,
    format,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FichesImprimee &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.affectationId == this.affectationId &&
          other.ouvrierId == this.ouvrierId &&
          other.dateImpression == this.dateImpression &&
          other.format == this.format &&
          other.statut == this.statut);
}

class FichesImprimeesCompanion extends UpdateCompanion<FichesImprimee> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> pieceId;
  final Value<String?> affectationId;
  final Value<String?> ouvrierId;
  final Value<DateTime> dateImpression;
  final Value<String> format;
  final Value<String> statut;
  final Value<int> rowid;
  const FichesImprimeesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.affectationId = const Value.absent(),
    this.ouvrierId = const Value.absent(),
    this.dateImpression = const Value.absent(),
    this.format = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FichesImprimeesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String pieceId,
    this.affectationId = const Value.absent(),
    this.ouvrierId = const Value.absent(),
    required DateTime dateImpression,
    this.format = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : pieceId = Value(pieceId),
       dateImpression = Value(dateImpression);
  static Insertable<FichesImprimee> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<String>? affectationId,
    Expression<String>? ouvrierId,
    Expression<DateTime>? dateImpression,
    Expression<String>? format,
    Expression<String>? statut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (affectationId != null) 'affectation_id': affectationId,
      if (ouvrierId != null) 'ouvrier_id': ouvrierId,
      if (dateImpression != null) 'date_impression': dateImpression,
      if (format != null) 'format': format,
      if (statut != null) 'statut': statut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FichesImprimeesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? pieceId,
    Value<String?>? affectationId,
    Value<String?>? ouvrierId,
    Value<DateTime>? dateImpression,
    Value<String>? format,
    Value<String>? statut,
    Value<int>? rowid,
  }) {
    return FichesImprimeesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      affectationId: affectationId ?? this.affectationId,
      ouvrierId: ouvrierId ?? this.ouvrierId,
      dateImpression: dateImpression ?? this.dateImpression,
      format: format ?? this.format,
      statut: statut ?? this.statut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (affectationId.present) {
      map['affectation_id'] = Variable<String>(affectationId.value);
    }
    if (ouvrierId.present) {
      map['ouvrier_id'] = Variable<String>(ouvrierId.value);
    }
    if (dateImpression.present) {
      map['date_impression'] = Variable<DateTime>(dateImpression.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FichesImprimeesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('affectationId: $affectationId, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('dateImpression: $dateImpression, ')
          ..write('format: $format, ')
          ..write('statut: $statut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommentairesTable extends Commentaires
    with TableInfo<$CommentairesTable, Commentaire> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentairesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _auteurIdMeta = const VerificationMeta(
    'auteurId',
  );
  @override
  late final GeneratedColumn<String> auteurId = GeneratedColumn<String>(
    'auteur_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _texteMeta = const VerificationMeta('texte');
  @override
  late final GeneratedColumn<String> texte = GeneratedColumn<String>(
    'texte',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    auteurId,
    texte,
    photo,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commentaire';
  @override
  VerificationContext validateIntegrity(
    Insertable<Commentaire> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('auteur_id')) {
      context.handle(
        _auteurIdMeta,
        auteurId.isAcceptableOrUnknown(data['auteur_id']!, _auteurIdMeta),
      );
    } else if (isInserting) {
      context.missing(_auteurIdMeta);
    }
    if (data.containsKey('texte')) {
      context.handle(
        _texteMeta,
        texte.isAcceptableOrUnknown(data['texte']!, _texteMeta),
      );
    } else if (isInserting) {
      context.missing(_texteMeta);
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Commentaire map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Commentaire(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      auteurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auteur_id'],
      )!,
      texte: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texte'],
      )!,
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $CommentairesTable createAlias(String alias) {
    return $CommentairesTable(attachedDatabase, alias);
  }
}

class Commentaire extends DataClass implements Insertable<Commentaire> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String pieceId;
  final String auteurId;
  final String texte;
  final String? photo;
  final DateTime date;
  const Commentaire({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.pieceId,
    required this.auteurId,
    required this.texte,
    this.photo,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['piece_id'] = Variable<String>(pieceId);
    map['auteur_id'] = Variable<String>(auteurId);
    map['texte'] = Variable<String>(texte);
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<String>(photo);
    }
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  CommentairesCompanion toCompanion(bool nullToAbsent) {
    return CommentairesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: Value(pieceId),
      auteurId: Value(auteurId),
      texte: Value(texte),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
      date: Value(date),
    );
  }

  factory Commentaire.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Commentaire(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      auteurId: serializer.fromJson<String>(json['auteurId']),
      texte: serializer.fromJson<String>(json['texte']),
      photo: serializer.fromJson<String?>(json['photo']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String>(pieceId),
      'auteurId': serializer.toJson<String>(auteurId),
      'texte': serializer.toJson<String>(texte),
      'photo': serializer.toJson<String?>(photo),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Commentaire copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? pieceId,
    String? auteurId,
    String? texte,
    Value<String?> photo = const Value.absent(),
    DateTime? date,
  }) => Commentaire(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId ?? this.pieceId,
    auteurId: auteurId ?? this.auteurId,
    texte: texte ?? this.texte,
    photo: photo.present ? photo.value : this.photo,
    date: date ?? this.date,
  );
  Commentaire copyWithCompanion(CommentairesCompanion data) {
    return Commentaire(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      auteurId: data.auteurId.present ? data.auteurId.value : this.auteurId,
      texte: data.texte.present ? data.texte.value : this.texte,
      photo: data.photo.present ? data.photo.value : this.photo,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Commentaire(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('auteurId: $auteurId, ')
          ..write('texte: $texte, ')
          ..write('photo: $photo, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    auteurId,
    texte,
    photo,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Commentaire &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.auteurId == this.auteurId &&
          other.texte == this.texte &&
          other.photo == this.photo &&
          other.date == this.date);
}

class CommentairesCompanion extends UpdateCompanion<Commentaire> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> pieceId;
  final Value<String> auteurId;
  final Value<String> texte;
  final Value<String?> photo;
  final Value<DateTime> date;
  final Value<int> rowid;
  const CommentairesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.auteurId = const Value.absent(),
    this.texte = const Value.absent(),
    this.photo = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentairesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String pieceId,
    required String auteurId,
    required String texte,
    this.photo = const Value.absent(),
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : pieceId = Value(pieceId),
       auteurId = Value(auteurId),
       texte = Value(texte),
       date = Value(date);
  static Insertable<Commentaire> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<String>? auteurId,
    Expression<String>? texte,
    Expression<String>? photo,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (auteurId != null) 'auteur_id': auteurId,
      if (texte != null) 'texte': texte,
      if (photo != null) 'photo': photo,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentairesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? pieceId,
    Value<String>? auteurId,
    Value<String>? texte,
    Value<String?>? photo,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return CommentairesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      auteurId: auteurId ?? this.auteurId,
      texte: texte ?? this.texte,
      photo: photo ?? this.photo,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (auteurId.present) {
      map['auteur_id'] = Variable<String>(auteurId.value);
    }
    if (texte.present) {
      map['texte'] = Variable<String>(texte.value);
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentairesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('auteurId: $auteurId, ')
          ..write('texte: $texte, ')
          ..write('photo: $photo, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresencesTable extends Presences
    with TableInfo<$PresencesTable, Presence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ouvrierIdMeta = const VerificationMeta(
    'ouvrierId',
  );
  @override
  late final GeneratedColumn<String> ouvrierId = GeneratedColumn<String>(
    'ouvrier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _debutMeta = const VerificationMeta('debut');
  @override
  late final GeneratedColumn<DateTime> debut = GeneratedColumn<DateTime>(
    'debut',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finMeta = const VerificationMeta('fin');
  @override
  late final GeneratedColumn<DateTime> fin = GeneratedColumn<DateTime>(
    'fin',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('application'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    ouvrierId,
    debut,
    fin,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presence';
  @override
  VerificationContext validateIntegrity(
    Insertable<Presence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('ouvrier_id')) {
      context.handle(
        _ouvrierIdMeta,
        ouvrierId.isAcceptableOrUnknown(data['ouvrier_id']!, _ouvrierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ouvrierIdMeta);
    }
    if (data.containsKey('debut')) {
      context.handle(
        _debutMeta,
        debut.isAcceptableOrUnknown(data['debut']!, _debutMeta),
      );
    } else if (isInserting) {
      context.missing(_debutMeta);
    }
    if (data.containsKey('fin')) {
      context.handle(
        _finMeta,
        fin.isAcceptableOrUnknown(data['fin']!, _finMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Presence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Presence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      ouvrierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ouvrier_id'],
      )!,
      debut: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}debut'],
      )!,
      fin: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fin'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $PresencesTable createAlias(String alias) {
    return $PresencesTable(attachedDatabase, alias);
  }
}

class Presence extends DataClass implements Insertable<Presence> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String ouvrierId;
  final DateTime debut;
  final DateTime? fin;

  /// `application` (téléphone) ou `pc` (saisie par le responsable).
  final String source;
  const Presence({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.ouvrierId,
    required this.debut,
    this.fin,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['ouvrier_id'] = Variable<String>(ouvrierId);
    map['debut'] = Variable<DateTime>(debut);
    if (!nullToAbsent || fin != null) {
      map['fin'] = Variable<DateTime>(fin);
    }
    map['source'] = Variable<String>(source);
    return map;
  }

  PresencesCompanion toCompanion(bool nullToAbsent) {
    return PresencesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      ouvrierId: Value(ouvrierId),
      debut: Value(debut),
      fin: fin == null && nullToAbsent ? const Value.absent() : Value(fin),
      source: Value(source),
    );
  }

  factory Presence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Presence(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      ouvrierId: serializer.fromJson<String>(json['ouvrierId']),
      debut: serializer.fromJson<DateTime>(json['debut']),
      fin: serializer.fromJson<DateTime?>(json['fin']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'ouvrierId': serializer.toJson<String>(ouvrierId),
      'debut': serializer.toJson<DateTime>(debut),
      'fin': serializer.toJson<DateTime?>(fin),
      'source': serializer.toJson<String>(source),
    };
  }

  Presence copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? ouvrierId,
    DateTime? debut,
    Value<DateTime?> fin = const Value.absent(),
    String? source,
  }) => Presence(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    ouvrierId: ouvrierId ?? this.ouvrierId,
    debut: debut ?? this.debut,
    fin: fin.present ? fin.value : this.fin,
    source: source ?? this.source,
  );
  Presence copyWithCompanion(PresencesCompanion data) {
    return Presence(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      ouvrierId: data.ouvrierId.present ? data.ouvrierId.value : this.ouvrierId,
      debut: data.debut.present ? data.debut.value : this.debut,
      fin: data.fin.present ? data.fin.value : this.fin,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Presence(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('debut: $debut, ')
          ..write('fin: $fin, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    ouvrierId,
    debut,
    fin,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Presence &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.ouvrierId == this.ouvrierId &&
          other.debut == this.debut &&
          other.fin == this.fin &&
          other.source == this.source);
}

class PresencesCompanion extends UpdateCompanion<Presence> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> ouvrierId;
  final Value<DateTime> debut;
  final Value<DateTime?> fin;
  final Value<String> source;
  final Value<int> rowid;
  const PresencesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.ouvrierId = const Value.absent(),
    this.debut = const Value.absent(),
    this.fin = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresencesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String ouvrierId,
    required DateTime debut,
    this.fin = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ouvrierId = Value(ouvrierId),
       debut = Value(debut);
  static Insertable<Presence> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? ouvrierId,
    Expression<DateTime>? debut,
    Expression<DateTime>? fin,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (ouvrierId != null) 'ouvrier_id': ouvrierId,
      if (debut != null) 'debut': debut,
      if (fin != null) 'fin': fin,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresencesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? ouvrierId,
    Value<DateTime>? debut,
    Value<DateTime?>? fin,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return PresencesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      ouvrierId: ouvrierId ?? this.ouvrierId,
      debut: debut ?? this.debut,
      fin: fin ?? this.fin,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (ouvrierId.present) {
      map['ouvrier_id'] = Variable<String>(ouvrierId.value);
    }
    if (debut.present) {
      map['debut'] = Variable<DateTime>(debut.value);
    }
    if (fin.present) {
      map['fin'] = Variable<DateTime>(fin.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresencesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('ouvrierId: $ouvrierId, ')
          ..write('debut: $debut, ')
          ..write('fin: $fin, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TarificationsTable extends Tarifications
    with TableInfo<$TarificationsTable, Tarification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TarificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _methodeIdMeta = const VerificationMeta(
    'methodeId',
  );
  @override
  late final GeneratedColumn<String> methodeId = GeneratedColumn<String>(
    'methode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES methode_tarification (id)',
    ),
  );
  static const VerificationMeta _methodeVersionMeta = const VerificationMeta(
    'methodeVersion',
  );
  @override
  late final GeneratedColumn<int> methodeVersion = GeneratedColumn<int>(
    'methode_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixProposeMeta = const VerificationMeta(
    'prixPropose',
  );
  @override
  late final GeneratedColumn<double> prixPropose = GeneratedColumn<double>(
    'prix_propose',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prixFinalMeta = const VerificationMeta(
    'prixFinal',
  );
  @override
  late final GeneratedColumn<double> prixFinal = GeneratedColumn<double>(
    'prix_final',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parIdMeta = const VerificationMeta('parId');
  @override
  late final GeneratedColumn<String> parId = GeneratedColumn<String>(
    'par_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateur (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    methodeId,
    methodeVersion,
    detail,
    prixPropose,
    prixFinal,
    parId,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tarification';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tarification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('methode_id')) {
      context.handle(
        _methodeIdMeta,
        methodeId.isAcceptableOrUnknown(data['methode_id']!, _methodeIdMeta),
      );
    }
    if (data.containsKey('methode_version')) {
      context.handle(
        _methodeVersionMeta,
        methodeVersion.isAcceptableOrUnknown(
          data['methode_version']!,
          _methodeVersionMeta,
        ),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('prix_propose')) {
      context.handle(
        _prixProposeMeta,
        prixPropose.isAcceptableOrUnknown(
          data['prix_propose']!,
          _prixProposeMeta,
        ),
      );
    }
    if (data.containsKey('prix_final')) {
      context.handle(
        _prixFinalMeta,
        prixFinal.isAcceptableOrUnknown(data['prix_final']!, _prixFinalMeta),
      );
    } else if (isInserting) {
      context.missing(_prixFinalMeta);
    }
    if (data.containsKey('par_id')) {
      context.handle(
        _parIdMeta,
        parId.isAcceptableOrUnknown(data['par_id']!, _parIdMeta),
      );
    } else if (isInserting) {
      context.missing(_parIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tarification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tarification(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      methodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}methode_id'],
      ),
      methodeVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}methode_version'],
      ),
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      prixPropose: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_propose'],
      ),
      prixFinal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_final'],
      )!,
      parId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}par_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $TarificationsTable createAlias(String alias) {
    return $TarificationsTable(attachedDatabase, alias);
  }
}

class Tarification extends DataClass implements Insertable<Tarification> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String pieceId;
  final String? methodeId;
  final int? methodeVersion;

  /// Détail du calcul (JSON : temps réel min, taux DA/h, coût matière DA, frais ext DA, marge %).
  final String detail;

  /// Proposition calculée (DA).
  final double? prixPropose;

  /// Prix décidé par une personne (DA).
  final double prixFinal;
  final String parId;
  final DateTime date;
  const Tarification({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.pieceId,
    this.methodeId,
    this.methodeVersion,
    required this.detail,
    this.prixPropose,
    required this.prixFinal,
    required this.parId,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['piece_id'] = Variable<String>(pieceId);
    if (!nullToAbsent || methodeId != null) {
      map['methode_id'] = Variable<String>(methodeId);
    }
    if (!nullToAbsent || methodeVersion != null) {
      map['methode_version'] = Variable<int>(methodeVersion);
    }
    map['detail'] = Variable<String>(detail);
    if (!nullToAbsent || prixPropose != null) {
      map['prix_propose'] = Variable<double>(prixPropose);
    }
    map['prix_final'] = Variable<double>(prixFinal);
    map['par_id'] = Variable<String>(parId);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  TarificationsCompanion toCompanion(bool nullToAbsent) {
    return TarificationsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: Value(pieceId),
      methodeId: methodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(methodeId),
      methodeVersion: methodeVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(methodeVersion),
      detail: Value(detail),
      prixPropose: prixPropose == null && nullToAbsent
          ? const Value.absent()
          : Value(prixPropose),
      prixFinal: Value(prixFinal),
      parId: Value(parId),
      date: Value(date),
    );
  }

  factory Tarification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tarification(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      methodeId: serializer.fromJson<String?>(json['methodeId']),
      methodeVersion: serializer.fromJson<int?>(json['methodeVersion']),
      detail: serializer.fromJson<String>(json['detail']),
      prixPropose: serializer.fromJson<double?>(json['prixPropose']),
      prixFinal: serializer.fromJson<double>(json['prixFinal']),
      parId: serializer.fromJson<String>(json['parId']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String>(pieceId),
      'methodeId': serializer.toJson<String?>(methodeId),
      'methodeVersion': serializer.toJson<int?>(methodeVersion),
      'detail': serializer.toJson<String>(detail),
      'prixPropose': serializer.toJson<double?>(prixPropose),
      'prixFinal': serializer.toJson<double>(prixFinal),
      'parId': serializer.toJson<String>(parId),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Tarification copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? pieceId,
    Value<String?> methodeId = const Value.absent(),
    Value<int?> methodeVersion = const Value.absent(),
    String? detail,
    Value<double?> prixPropose = const Value.absent(),
    double? prixFinal,
    String? parId,
    DateTime? date,
  }) => Tarification(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId ?? this.pieceId,
    methodeId: methodeId.present ? methodeId.value : this.methodeId,
    methodeVersion: methodeVersion.present
        ? methodeVersion.value
        : this.methodeVersion,
    detail: detail ?? this.detail,
    prixPropose: prixPropose.present ? prixPropose.value : this.prixPropose,
    prixFinal: prixFinal ?? this.prixFinal,
    parId: parId ?? this.parId,
    date: date ?? this.date,
  );
  Tarification copyWithCompanion(TarificationsCompanion data) {
    return Tarification(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      methodeId: data.methodeId.present ? data.methodeId.value : this.methodeId,
      methodeVersion: data.methodeVersion.present
          ? data.methodeVersion.value
          : this.methodeVersion,
      detail: data.detail.present ? data.detail.value : this.detail,
      prixPropose: data.prixPropose.present
          ? data.prixPropose.value
          : this.prixPropose,
      prixFinal: data.prixFinal.present ? data.prixFinal.value : this.prixFinal,
      parId: data.parId.present ? data.parId.value : this.parId,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tarification(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('methodeId: $methodeId, ')
          ..write('methodeVersion: $methodeVersion, ')
          ..write('detail: $detail, ')
          ..write('prixPropose: $prixPropose, ')
          ..write('prixFinal: $prixFinal, ')
          ..write('parId: $parId, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    methodeId,
    methodeVersion,
    detail,
    prixPropose,
    prixFinal,
    parId,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tarification &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.methodeId == this.methodeId &&
          other.methodeVersion == this.methodeVersion &&
          other.detail == this.detail &&
          other.prixPropose == this.prixPropose &&
          other.prixFinal == this.prixFinal &&
          other.parId == this.parId &&
          other.date == this.date);
}

class TarificationsCompanion extends UpdateCompanion<Tarification> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> pieceId;
  final Value<String?> methodeId;
  final Value<int?> methodeVersion;
  final Value<String> detail;
  final Value<double?> prixPropose;
  final Value<double> prixFinal;
  final Value<String> parId;
  final Value<DateTime> date;
  final Value<int> rowid;
  const TarificationsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.methodeId = const Value.absent(),
    this.methodeVersion = const Value.absent(),
    this.detail = const Value.absent(),
    this.prixPropose = const Value.absent(),
    this.prixFinal = const Value.absent(),
    this.parId = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TarificationsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String pieceId,
    this.methodeId = const Value.absent(),
    this.methodeVersion = const Value.absent(),
    required String detail,
    this.prixPropose = const Value.absent(),
    required double prixFinal,
    required String parId,
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : pieceId = Value(pieceId),
       detail = Value(detail),
       prixFinal = Value(prixFinal),
       parId = Value(parId),
       date = Value(date);
  static Insertable<Tarification> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<String>? methodeId,
    Expression<int>? methodeVersion,
    Expression<String>? detail,
    Expression<double>? prixPropose,
    Expression<double>? prixFinal,
    Expression<String>? parId,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (methodeId != null) 'methode_id': methodeId,
      if (methodeVersion != null) 'methode_version': methodeVersion,
      if (detail != null) 'detail': detail,
      if (prixPropose != null) 'prix_propose': prixPropose,
      if (prixFinal != null) 'prix_final': prixFinal,
      if (parId != null) 'par_id': parId,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TarificationsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? pieceId,
    Value<String?>? methodeId,
    Value<int?>? methodeVersion,
    Value<String>? detail,
    Value<double?>? prixPropose,
    Value<double>? prixFinal,
    Value<String>? parId,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return TarificationsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      methodeId: methodeId ?? this.methodeId,
      methodeVersion: methodeVersion ?? this.methodeVersion,
      detail: detail ?? this.detail,
      prixPropose: prixPropose ?? this.prixPropose,
      prixFinal: prixFinal ?? this.prixFinal,
      parId: parId ?? this.parId,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (methodeId.present) {
      map['methode_id'] = Variable<String>(methodeId.value);
    }
    if (methodeVersion.present) {
      map['methode_version'] = Variable<int>(methodeVersion.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (prixPropose.present) {
      map['prix_propose'] = Variable<double>(prixPropose.value);
    }
    if (prixFinal.present) {
      map['prix_final'] = Variable<double>(prixFinal.value);
    }
    if (parId.present) {
      map['par_id'] = Variable<String>(parId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TarificationsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('methodeId: $methodeId, ')
          ..write('methodeVersion: $methodeVersion, ')
          ..write('detail: $detail, ')
          ..write('prixPropose: $prixPropose, ')
          ..write('prixFinal: $prixFinal, ')
          ..write('parId: $parId, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LivraisonsTable extends Livraisons
    with TableInfo<$LivraisonsTable, Livraison> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LivraisonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _numeroBlMeta = const VerificationMeta(
    'numeroBl',
  );
  @override
  late final GeneratedColumn<String> numeroBl = GeneratedColumn<String>(
    'numero_bl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recuParMeta = const VerificationMeta(
    'recuPar',
  );
  @override
  late final GeneratedColumn<String> recuPar = GeneratedColumn<String>(
    'recu_par',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('valide'),
  );
  static const VerificationMeta _motifAnnulationMeta = const VerificationMeta(
    'motifAnnulation',
  );
  @override
  late final GeneratedColumn<String> motifAnnulation = GeneratedColumn<String>(
    'motif_annulation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numeroBl,
    clientId,
    date,
    recuPar,
    statut,
    motifAnnulation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'livraison';
  @override
  VerificationContext validateIntegrity(
    Insertable<Livraison> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('numero_bl')) {
      context.handle(
        _numeroBlMeta,
        numeroBl.isAcceptableOrUnknown(data['numero_bl']!, _numeroBlMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroBlMeta);
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('recu_par')) {
      context.handle(
        _recuParMeta,
        recuPar.isAcceptableOrUnknown(data['recu_par']!, _recuParMeta),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    if (data.containsKey('motif_annulation')) {
      context.handle(
        _motifAnnulationMeta,
        motifAnnulation.isAcceptableOrUnknown(
          data['motif_annulation']!,
          _motifAnnulationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Livraison map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Livraison(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      numeroBl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_bl'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      recuPar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recu_par'],
      ),
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
      motifAnnulation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif_annulation'],
      ),
    );
  }

  @override
  $LivraisonsTable createAlias(String alias) {
    return $LivraisonsTable(attachedDatabase, alias);
  }
}

class Livraison extends DataClass implements Insertable<Livraison> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;

  /// BL-2026-00045 (jamais provisoire : pas de BL imprimé hors ligne).
  final String numeroBl;
  final String clientId;
  final DateTime date;
  final String? recuPar;

  /// `valide` ou `annule` (un BL n'est jamais supprimé).
  final String statut;
  final String? motifAnnulation;
  const Livraison({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.numeroBl,
    required this.clientId,
    required this.date,
    this.recuPar,
    required this.statut,
    this.motifAnnulation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['numero_bl'] = Variable<String>(numeroBl);
    map['client_id'] = Variable<String>(clientId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || recuPar != null) {
      map['recu_par'] = Variable<String>(recuPar);
    }
    map['statut'] = Variable<String>(statut);
    if (!nullToAbsent || motifAnnulation != null) {
      map['motif_annulation'] = Variable<String>(motifAnnulation);
    }
    return map;
  }

  LivraisonsCompanion toCompanion(bool nullToAbsent) {
    return LivraisonsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      numeroBl: Value(numeroBl),
      clientId: Value(clientId),
      date: Value(date),
      recuPar: recuPar == null && nullToAbsent
          ? const Value.absent()
          : Value(recuPar),
      statut: Value(statut),
      motifAnnulation: motifAnnulation == null && nullToAbsent
          ? const Value.absent()
          : Value(motifAnnulation),
    );
  }

  factory Livraison.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Livraison(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      numeroBl: serializer.fromJson<String>(json['numeroBl']),
      clientId: serializer.fromJson<String>(json['clientId']),
      date: serializer.fromJson<DateTime>(json['date']),
      recuPar: serializer.fromJson<String?>(json['recuPar']),
      statut: serializer.fromJson<String>(json['statut']),
      motifAnnulation: serializer.fromJson<String?>(json['motifAnnulation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'numeroBl': serializer.toJson<String>(numeroBl),
      'clientId': serializer.toJson<String>(clientId),
      'date': serializer.toJson<DateTime>(date),
      'recuPar': serializer.toJson<String?>(recuPar),
      'statut': serializer.toJson<String>(statut),
      'motifAnnulation': serializer.toJson<String?>(motifAnnulation),
    };
  }

  Livraison copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? numeroBl,
    String? clientId,
    DateTime? date,
    Value<String?> recuPar = const Value.absent(),
    String? statut,
    Value<String?> motifAnnulation = const Value.absent(),
  }) => Livraison(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    numeroBl: numeroBl ?? this.numeroBl,
    clientId: clientId ?? this.clientId,
    date: date ?? this.date,
    recuPar: recuPar.present ? recuPar.value : this.recuPar,
    statut: statut ?? this.statut,
    motifAnnulation: motifAnnulation.present
        ? motifAnnulation.value
        : this.motifAnnulation,
  );
  Livraison copyWithCompanion(LivraisonsCompanion data) {
    return Livraison(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      numeroBl: data.numeroBl.present ? data.numeroBl.value : this.numeroBl,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      date: data.date.present ? data.date.value : this.date,
      recuPar: data.recuPar.present ? data.recuPar.value : this.recuPar,
      statut: data.statut.present ? data.statut.value : this.statut,
      motifAnnulation: data.motifAnnulation.present
          ? data.motifAnnulation.value
          : this.motifAnnulation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Livraison(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numeroBl: $numeroBl, ')
          ..write('clientId: $clientId, ')
          ..write('date: $date, ')
          ..write('recuPar: $recuPar, ')
          ..write('statut: $statut, ')
          ..write('motifAnnulation: $motifAnnulation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numeroBl,
    clientId,
    date,
    recuPar,
    statut,
    motifAnnulation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Livraison &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.numeroBl == this.numeroBl &&
          other.clientId == this.clientId &&
          other.date == this.date &&
          other.recuPar == this.recuPar &&
          other.statut == this.statut &&
          other.motifAnnulation == this.motifAnnulation);
}

class LivraisonsCompanion extends UpdateCompanion<Livraison> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> numeroBl;
  final Value<String> clientId;
  final Value<DateTime> date;
  final Value<String?> recuPar;
  final Value<String> statut;
  final Value<String?> motifAnnulation;
  final Value<int> rowid;
  const LivraisonsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.numeroBl = const Value.absent(),
    this.clientId = const Value.absent(),
    this.date = const Value.absent(),
    this.recuPar = const Value.absent(),
    this.statut = const Value.absent(),
    this.motifAnnulation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LivraisonsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String numeroBl,
    required String clientId,
    required DateTime date,
    this.recuPar = const Value.absent(),
    this.statut = const Value.absent(),
    this.motifAnnulation = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : numeroBl = Value(numeroBl),
       clientId = Value(clientId),
       date = Value(date);
  static Insertable<Livraison> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? numeroBl,
    Expression<String>? clientId,
    Expression<DateTime>? date,
    Expression<String>? recuPar,
    Expression<String>? statut,
    Expression<String>? motifAnnulation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (numeroBl != null) 'numero_bl': numeroBl,
      if (clientId != null) 'client_id': clientId,
      if (date != null) 'date': date,
      if (recuPar != null) 'recu_par': recuPar,
      if (statut != null) 'statut': statut,
      if (motifAnnulation != null) 'motif_annulation': motifAnnulation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LivraisonsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? numeroBl,
    Value<String>? clientId,
    Value<DateTime>? date,
    Value<String?>? recuPar,
    Value<String>? statut,
    Value<String?>? motifAnnulation,
    Value<int>? rowid,
  }) {
    return LivraisonsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      numeroBl: numeroBl ?? this.numeroBl,
      clientId: clientId ?? this.clientId,
      date: date ?? this.date,
      recuPar: recuPar ?? this.recuPar,
      statut: statut ?? this.statut,
      motifAnnulation: motifAnnulation ?? this.motifAnnulation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (numeroBl.present) {
      map['numero_bl'] = Variable<String>(numeroBl.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (recuPar.present) {
      map['recu_par'] = Variable<String>(recuPar.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (motifAnnulation.present) {
      map['motif_annulation'] = Variable<String>(motifAnnulation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LivraisonsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numeroBl: $numeroBl, ')
          ..write('clientId: $clientId, ')
          ..write('date: $date, ')
          ..write('recuPar: $recuPar, ')
          ..write('statut: $statut, ')
          ..write('motifAnnulation: $motifAnnulation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LivraisonLignesTable extends LivraisonLignes
    with TableInfo<$LivraisonLignesTable, LivraisonLigne> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LivraisonLignesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _livraisonIdMeta = const VerificationMeta(
    'livraisonId',
  );
  @override
  late final GeneratedColumn<String> livraisonId = GeneratedColumn<String>(
    'livraison_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES livraison (id)',
    ),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lot (id)',
    ),
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixUnitaireMeta = const VerificationMeta(
    'prixUnitaire',
  );
  @override
  late final GeneratedColumn<double> prixUnitaire = GeneratedColumn<double>(
    'prix_unitaire',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    livraisonId,
    pieceId,
    lotId,
    quantite,
    prixUnitaire,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'livraison_ligne';
  @override
  VerificationContext validateIntegrity(
    Insertable<LivraisonLigne> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('livraison_id')) {
      context.handle(
        _livraisonIdMeta,
        livraisonId.isAcceptableOrUnknown(
          data['livraison_id']!,
          _livraisonIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_livraisonIdMeta);
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
        _prixUnitaireMeta,
        prixUnitaire.isAcceptableOrUnknown(
          data['prix_unitaire']!,
          _prixUnitaireMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LivraisonLigne map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LivraisonLigne(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      livraisonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}livraison_id'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      ),
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      prixUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prix_unitaire'],
      ),
    );
  }

  @override
  $LivraisonLignesTable createAlias(String alias) {
    return $LivraisonLignesTable(attachedDatabase, alias);
  }
}

class LivraisonLigne extends DataClass implements Insertable<LivraisonLigne> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String livraisonId;
  final String pieceId;
  final String? lotId;
  final int quantite;

  /// Prix unitaire appliqué sur ce BL (DA), figé au moment de la livraison.
  final double? prixUnitaire;
  const LivraisonLigne({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.livraisonId,
    required this.pieceId,
    this.lotId,
    required this.quantite,
    this.prixUnitaire,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['livraison_id'] = Variable<String>(livraisonId);
    map['piece_id'] = Variable<String>(pieceId);
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<String>(lotId);
    }
    map['quantite'] = Variable<int>(quantite);
    if (!nullToAbsent || prixUnitaire != null) {
      map['prix_unitaire'] = Variable<double>(prixUnitaire);
    }
    return map;
  }

  LivraisonLignesCompanion toCompanion(bool nullToAbsent) {
    return LivraisonLignesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      livraisonId: Value(livraisonId),
      pieceId: Value(pieceId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
      quantite: Value(quantite),
      prixUnitaire: prixUnitaire == null && nullToAbsent
          ? const Value.absent()
          : Value(prixUnitaire),
    );
  }

  factory LivraisonLigne.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LivraisonLigne(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      livraisonId: serializer.fromJson<String>(json['livraisonId']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      lotId: serializer.fromJson<String?>(json['lotId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      prixUnitaire: serializer.fromJson<double?>(json['prixUnitaire']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'livraisonId': serializer.toJson<String>(livraisonId),
      'pieceId': serializer.toJson<String>(pieceId),
      'lotId': serializer.toJson<String?>(lotId),
      'quantite': serializer.toJson<int>(quantite),
      'prixUnitaire': serializer.toJson<double?>(prixUnitaire),
    };
  }

  LivraisonLigne copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? livraisonId,
    String? pieceId,
    Value<String?> lotId = const Value.absent(),
    int? quantite,
    Value<double?> prixUnitaire = const Value.absent(),
  }) => LivraisonLigne(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    livraisonId: livraisonId ?? this.livraisonId,
    pieceId: pieceId ?? this.pieceId,
    lotId: lotId.present ? lotId.value : this.lotId,
    quantite: quantite ?? this.quantite,
    prixUnitaire: prixUnitaire.present ? prixUnitaire.value : this.prixUnitaire,
  );
  LivraisonLigne copyWithCompanion(LivraisonLignesCompanion data) {
    return LivraisonLigne(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      livraisonId: data.livraisonId.present
          ? data.livraisonId.value
          : this.livraisonId,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LivraisonLigne(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('pieceId: $pieceId, ')
          ..write('lotId: $lotId, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    livraisonId,
    pieceId,
    lotId,
    quantite,
    prixUnitaire,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LivraisonLigne &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.livraisonId == this.livraisonId &&
          other.pieceId == this.pieceId &&
          other.lotId == this.lotId &&
          other.quantite == this.quantite &&
          other.prixUnitaire == this.prixUnitaire);
}

class LivraisonLignesCompanion extends UpdateCompanion<LivraisonLigne> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> livraisonId;
  final Value<String> pieceId;
  final Value<String?> lotId;
  final Value<int> quantite;
  final Value<double?> prixUnitaire;
  final Value<int> rowid;
  const LivraisonLignesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.livraisonId = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LivraisonLignesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String livraisonId,
    required String pieceId,
    this.lotId = const Value.absent(),
    required int quantite,
    this.prixUnitaire = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : livraisonId = Value(livraisonId),
       pieceId = Value(pieceId),
       quantite = Value(quantite);
  static Insertable<LivraisonLigne> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? livraisonId,
    Expression<String>? pieceId,
    Expression<String>? lotId,
    Expression<int>? quantite,
    Expression<double>? prixUnitaire,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (livraisonId != null) 'livraison_id': livraisonId,
      if (pieceId != null) 'piece_id': pieceId,
      if (lotId != null) 'lot_id': lotId,
      if (quantite != null) 'quantite': quantite,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LivraisonLignesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? livraisonId,
    Value<String>? pieceId,
    Value<String?>? lotId,
    Value<int>? quantite,
    Value<double?>? prixUnitaire,
    Value<int>? rowid,
  }) {
    return LivraisonLignesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      livraisonId: livraisonId ?? this.livraisonId,
      pieceId: pieceId ?? this.pieceId,
      lotId: lotId ?? this.lotId,
      quantite: quantite ?? this.quantite,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (livraisonId.present) {
      map['livraison_id'] = Variable<String>(livraisonId.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<double>(prixUnitaire.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LivraisonLignesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('pieceId: $pieceId, ')
          ..write('lotId: $lotId, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FacturesTable extends Factures with TableInfo<$FacturesTable, Facture> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FacturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client (id)',
    ),
  );
  static const VerificationMeta _livraisonIdMeta = const VerificationMeta(
    'livraisonId',
  );
  @override
  late final GeneratedColumn<String> livraisonId = GeneratedColumn<String>(
    'livraison_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES livraison (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montantHtMeta = const VerificationMeta(
    'montantHt',
  );
  @override
  late final GeneratedColumn<double> montantHt = GeneratedColumn<double>(
    'montant_ht',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tauxTvaPctMeta = const VerificationMeta(
    'tauxTvaPct',
  );
  @override
  late final GeneratedColumn<double> tauxTvaPct = GeneratedColumn<double>(
    'taux_tva_pct',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _montantTtcMeta = const VerificationMeta(
    'montantTtc',
  );
  @override
  late final GeneratedColumn<double> montantTtc = GeneratedColumn<double>(
    'montant_ttc',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('valide'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numero,
    clientId,
    livraisonId,
    date,
    montantHt,
    tauxTvaPct,
    montantTtc,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'facture';
  @override
  VerificationContext validateIntegrity(
    Insertable<Facture> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('livraison_id')) {
      context.handle(
        _livraisonIdMeta,
        livraisonId.isAcceptableOrUnknown(
          data['livraison_id']!,
          _livraisonIdMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('montant_ht')) {
      context.handle(
        _montantHtMeta,
        montantHt.isAcceptableOrUnknown(data['montant_ht']!, _montantHtMeta),
      );
    } else if (isInserting) {
      context.missing(_montantHtMeta);
    }
    if (data.containsKey('taux_tva_pct')) {
      context.handle(
        _tauxTvaPctMeta,
        tauxTvaPct.isAcceptableOrUnknown(
          data['taux_tva_pct']!,
          _tauxTvaPctMeta,
        ),
      );
    }
    if (data.containsKey('montant_ttc')) {
      context.handle(
        _montantTtcMeta,
        montantTtc.isAcceptableOrUnknown(data['montant_ttc']!, _montantTtcMeta),
      );
    } else if (isInserting) {
      context.missing(_montantTtcMeta);
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Facture map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Facture(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      livraisonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}livraison_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      montantHt: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}montant_ht'],
      )!,
      tauxTvaPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}taux_tva_pct'],
      ),
      montantTtc: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}montant_ttc'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $FacturesTable createAlias(String alias) {
    return $FacturesTable(attachedDatabase, alias);
  }
}

class Facture extends DataClass implements Insertable<Facture> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String numero;
  final String clientId;
  final String? livraisonId;
  final DateTime date;

  /// Montants en DA. La TVA est optionnelle (champs officiels non imposés).
  final double montantHt;
  final double? tauxTvaPct;
  final double montantTtc;
  final String statut;
  const Facture({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.numero,
    required this.clientId,
    this.livraisonId,
    required this.date,
    required this.montantHt,
    this.tauxTvaPct,
    required this.montantTtc,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['numero'] = Variable<String>(numero);
    map['client_id'] = Variable<String>(clientId);
    if (!nullToAbsent || livraisonId != null) {
      map['livraison_id'] = Variable<String>(livraisonId);
    }
    map['date'] = Variable<DateTime>(date);
    map['montant_ht'] = Variable<double>(montantHt);
    if (!nullToAbsent || tauxTvaPct != null) {
      map['taux_tva_pct'] = Variable<double>(tauxTvaPct);
    }
    map['montant_ttc'] = Variable<double>(montantTtc);
    map['statut'] = Variable<String>(statut);
    return map;
  }

  FacturesCompanion toCompanion(bool nullToAbsent) {
    return FacturesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      numero: Value(numero),
      clientId: Value(clientId),
      livraisonId: livraisonId == null && nullToAbsent
          ? const Value.absent()
          : Value(livraisonId),
      date: Value(date),
      montantHt: Value(montantHt),
      tauxTvaPct: tauxTvaPct == null && nullToAbsent
          ? const Value.absent()
          : Value(tauxTvaPct),
      montantTtc: Value(montantTtc),
      statut: Value(statut),
    );
  }

  factory Facture.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Facture(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      numero: serializer.fromJson<String>(json['numero']),
      clientId: serializer.fromJson<String>(json['clientId']),
      livraisonId: serializer.fromJson<String?>(json['livraisonId']),
      date: serializer.fromJson<DateTime>(json['date']),
      montantHt: serializer.fromJson<double>(json['montantHt']),
      tauxTvaPct: serializer.fromJson<double?>(json['tauxTvaPct']),
      montantTtc: serializer.fromJson<double>(json['montantTtc']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'numero': serializer.toJson<String>(numero),
      'clientId': serializer.toJson<String>(clientId),
      'livraisonId': serializer.toJson<String?>(livraisonId),
      'date': serializer.toJson<DateTime>(date),
      'montantHt': serializer.toJson<double>(montantHt),
      'tauxTvaPct': serializer.toJson<double?>(tauxTvaPct),
      'montantTtc': serializer.toJson<double>(montantTtc),
      'statut': serializer.toJson<String>(statut),
    };
  }

  Facture copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? numero,
    String? clientId,
    Value<String?> livraisonId = const Value.absent(),
    DateTime? date,
    double? montantHt,
    Value<double?> tauxTvaPct = const Value.absent(),
    double? montantTtc,
    String? statut,
  }) => Facture(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    numero: numero ?? this.numero,
    clientId: clientId ?? this.clientId,
    livraisonId: livraisonId.present ? livraisonId.value : this.livraisonId,
    date: date ?? this.date,
    montantHt: montantHt ?? this.montantHt,
    tauxTvaPct: tauxTvaPct.present ? tauxTvaPct.value : this.tauxTvaPct,
    montantTtc: montantTtc ?? this.montantTtc,
    statut: statut ?? this.statut,
  );
  Facture copyWithCompanion(FacturesCompanion data) {
    return Facture(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      numero: data.numero.present ? data.numero.value : this.numero,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      livraisonId: data.livraisonId.present
          ? data.livraisonId.value
          : this.livraisonId,
      date: data.date.present ? data.date.value : this.date,
      montantHt: data.montantHt.present ? data.montantHt.value : this.montantHt,
      tauxTvaPct: data.tauxTvaPct.present
          ? data.tauxTvaPct.value
          : this.tauxTvaPct,
      montantTtc: data.montantTtc.present
          ? data.montantTtc.value
          : this.montantTtc,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Facture(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numero: $numero, ')
          ..write('clientId: $clientId, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('date: $date, ')
          ..write('montantHt: $montantHt, ')
          ..write('tauxTvaPct: $tauxTvaPct, ')
          ..write('montantTtc: $montantTtc, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    numero,
    clientId,
    livraisonId,
    date,
    montantHt,
    tauxTvaPct,
    montantTtc,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Facture &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.numero == this.numero &&
          other.clientId == this.clientId &&
          other.livraisonId == this.livraisonId &&
          other.date == this.date &&
          other.montantHt == this.montantHt &&
          other.tauxTvaPct == this.tauxTvaPct &&
          other.montantTtc == this.montantTtc &&
          other.statut == this.statut);
}

class FacturesCompanion extends UpdateCompanion<Facture> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> numero;
  final Value<String> clientId;
  final Value<String?> livraisonId;
  final Value<DateTime> date;
  final Value<double> montantHt;
  final Value<double?> tauxTvaPct;
  final Value<double> montantTtc;
  final Value<String> statut;
  final Value<int> rowid;
  const FacturesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.numero = const Value.absent(),
    this.clientId = const Value.absent(),
    this.livraisonId = const Value.absent(),
    this.date = const Value.absent(),
    this.montantHt = const Value.absent(),
    this.tauxTvaPct = const Value.absent(),
    this.montantTtc = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FacturesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String numero,
    required String clientId,
    this.livraisonId = const Value.absent(),
    required DateTime date,
    required double montantHt,
    this.tauxTvaPct = const Value.absent(),
    required double montantTtc,
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : numero = Value(numero),
       clientId = Value(clientId),
       date = Value(date),
       montantHt = Value(montantHt),
       montantTtc = Value(montantTtc);
  static Insertable<Facture> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? numero,
    Expression<String>? clientId,
    Expression<String>? livraisonId,
    Expression<DateTime>? date,
    Expression<double>? montantHt,
    Expression<double>? tauxTvaPct,
    Expression<double>? montantTtc,
    Expression<String>? statut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (numero != null) 'numero': numero,
      if (clientId != null) 'client_id': clientId,
      if (livraisonId != null) 'livraison_id': livraisonId,
      if (date != null) 'date': date,
      if (montantHt != null) 'montant_ht': montantHt,
      if (tauxTvaPct != null) 'taux_tva_pct': tauxTvaPct,
      if (montantTtc != null) 'montant_ttc': montantTtc,
      if (statut != null) 'statut': statut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FacturesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? numero,
    Value<String>? clientId,
    Value<String?>? livraisonId,
    Value<DateTime>? date,
    Value<double>? montantHt,
    Value<double?>? tauxTvaPct,
    Value<double>? montantTtc,
    Value<String>? statut,
    Value<int>? rowid,
  }) {
    return FacturesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      numero: numero ?? this.numero,
      clientId: clientId ?? this.clientId,
      livraisonId: livraisonId ?? this.livraisonId,
      date: date ?? this.date,
      montantHt: montantHt ?? this.montantHt,
      tauxTvaPct: tauxTvaPct ?? this.tauxTvaPct,
      montantTtc: montantTtc ?? this.montantTtc,
      statut: statut ?? this.statut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (livraisonId.present) {
      map['livraison_id'] = Variable<String>(livraisonId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (montantHt.present) {
      map['montant_ht'] = Variable<double>(montantHt.value);
    }
    if (tauxTvaPct.present) {
      map['taux_tva_pct'] = Variable<double>(tauxTvaPct.value);
    }
    if (montantTtc.present) {
      map['montant_ttc'] = Variable<double>(montantTtc.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FacturesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('numero: $numero, ')
          ..write('clientId: $clientId, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('date: $date, ')
          ..write('montantHt: $montantHt, ')
          ..write('tauxTvaPct: $tauxTvaPct, ')
          ..write('montantTtc: $montantTtc, ')
          ..write('statut: $statut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaiementsTable extends Paiements
    with TableInfo<$PaiementsTable, Paiement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaiementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client (id)',
    ),
  );
  static const VerificationMeta _livraisonIdMeta = const VerificationMeta(
    'livraisonId',
  );
  @override
  late final GeneratedColumn<String> livraisonId = GeneratedColumn<String>(
    'livraison_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES livraison (id)',
    ),
  );
  static const VerificationMeta _factureIdMeta = const VerificationMeta(
    'factureId',
  );
  @override
  late final GeneratedColumn<String> factureId = GeneratedColumn<String>(
    'facture_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES facture (id)',
    ),
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<double> montant = GeneratedColumn<double>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('valide'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    clientId,
    livraisonId,
    factureId,
    montant,
    date,
    mode,
    note,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paiement';
  @override
  VerificationContext validateIntegrity(
    Insertable<Paiement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('livraison_id')) {
      context.handle(
        _livraisonIdMeta,
        livraisonId.isAcceptableOrUnknown(
          data['livraison_id']!,
          _livraisonIdMeta,
        ),
      );
    }
    if (data.containsKey('facture_id')) {
      context.handle(
        _factureIdMeta,
        factureId.isAcceptableOrUnknown(data['facture_id']!, _factureIdMeta),
      );
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Paiement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Paiement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      livraisonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}livraison_id'],
      ),
      factureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}facture_id'],
      ),
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}montant'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $PaiementsTable createAlias(String alias) {
    return $PaiementsTable(attachedDatabase, alias);
  }
}

class Paiement extends DataClass implements Insertable<Paiement> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String clientId;
  final String? livraisonId;
  final String? factureId;

  /// Montant en DA.
  final double montant;
  final DateTime date;

  /// `especes`, `cheque`, `virement` (liste extensible).
  final String mode;
  final String? note;
  final String statut;
  const Paiement({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.clientId,
    this.livraisonId,
    this.factureId,
    required this.montant,
    required this.date,
    required this.mode,
    this.note,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['client_id'] = Variable<String>(clientId);
    if (!nullToAbsent || livraisonId != null) {
      map['livraison_id'] = Variable<String>(livraisonId);
    }
    if (!nullToAbsent || factureId != null) {
      map['facture_id'] = Variable<String>(factureId);
    }
    map['montant'] = Variable<double>(montant);
    map['date'] = Variable<DateTime>(date);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['statut'] = Variable<String>(statut);
    return map;
  }

  PaiementsCompanion toCompanion(bool nullToAbsent) {
    return PaiementsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      clientId: Value(clientId),
      livraisonId: livraisonId == null && nullToAbsent
          ? const Value.absent()
          : Value(livraisonId),
      factureId: factureId == null && nullToAbsent
          ? const Value.absent()
          : Value(factureId),
      montant: Value(montant),
      date: Value(date),
      mode: Value(mode),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      statut: Value(statut),
    );
  }

  factory Paiement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Paiement(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      clientId: serializer.fromJson<String>(json['clientId']),
      livraisonId: serializer.fromJson<String?>(json['livraisonId']),
      factureId: serializer.fromJson<String?>(json['factureId']),
      montant: serializer.fromJson<double>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
      mode: serializer.fromJson<String>(json['mode']),
      note: serializer.fromJson<String?>(json['note']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'clientId': serializer.toJson<String>(clientId),
      'livraisonId': serializer.toJson<String?>(livraisonId),
      'factureId': serializer.toJson<String?>(factureId),
      'montant': serializer.toJson<double>(montant),
      'date': serializer.toJson<DateTime>(date),
      'mode': serializer.toJson<String>(mode),
      'note': serializer.toJson<String?>(note),
      'statut': serializer.toJson<String>(statut),
    };
  }

  Paiement copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? clientId,
    Value<String?> livraisonId = const Value.absent(),
    Value<String?> factureId = const Value.absent(),
    double? montant,
    DateTime? date,
    String? mode,
    Value<String?> note = const Value.absent(),
    String? statut,
  }) => Paiement(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    clientId: clientId ?? this.clientId,
    livraisonId: livraisonId.present ? livraisonId.value : this.livraisonId,
    factureId: factureId.present ? factureId.value : this.factureId,
    montant: montant ?? this.montant,
    date: date ?? this.date,
    mode: mode ?? this.mode,
    note: note.present ? note.value : this.note,
    statut: statut ?? this.statut,
  );
  Paiement copyWithCompanion(PaiementsCompanion data) {
    return Paiement(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      livraisonId: data.livraisonId.present
          ? data.livraisonId.value
          : this.livraisonId,
      factureId: data.factureId.present ? data.factureId.value : this.factureId,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
      mode: data.mode.present ? data.mode.value : this.mode,
      note: data.note.present ? data.note.value : this.note,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Paiement(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('clientId: $clientId, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('factureId: $factureId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('mode: $mode, ')
          ..write('note: $note, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    clientId,
    livraisonId,
    factureId,
    montant,
    date,
    mode,
    note,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Paiement &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.clientId == this.clientId &&
          other.livraisonId == this.livraisonId &&
          other.factureId == this.factureId &&
          other.montant == this.montant &&
          other.date == this.date &&
          other.mode == this.mode &&
          other.note == this.note &&
          other.statut == this.statut);
}

class PaiementsCompanion extends UpdateCompanion<Paiement> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> clientId;
  final Value<String?> livraisonId;
  final Value<String?> factureId;
  final Value<double> montant;
  final Value<DateTime> date;
  final Value<String> mode;
  final Value<String?> note;
  final Value<String> statut;
  final Value<int> rowid;
  const PaiementsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.clientId = const Value.absent(),
    this.livraisonId = const Value.absent(),
    this.factureId = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.mode = const Value.absent(),
    this.note = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaiementsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String clientId,
    this.livraisonId = const Value.absent(),
    this.factureId = const Value.absent(),
    required double montant,
    required DateTime date,
    required String mode,
    this.note = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       montant = Value(montant),
       date = Value(date),
       mode = Value(mode);
  static Insertable<Paiement> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? clientId,
    Expression<String>? livraisonId,
    Expression<String>? factureId,
    Expression<double>? montant,
    Expression<DateTime>? date,
    Expression<String>? mode,
    Expression<String>? note,
    Expression<String>? statut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (clientId != null) 'client_id': clientId,
      if (livraisonId != null) 'livraison_id': livraisonId,
      if (factureId != null) 'facture_id': factureId,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
      if (mode != null) 'mode': mode,
      if (note != null) 'note': note,
      if (statut != null) 'statut': statut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaiementsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? clientId,
    Value<String?>? livraisonId,
    Value<String?>? factureId,
    Value<double>? montant,
    Value<DateTime>? date,
    Value<String>? mode,
    Value<String?>? note,
    Value<String>? statut,
    Value<int>? rowid,
  }) {
    return PaiementsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      clientId: clientId ?? this.clientId,
      livraisonId: livraisonId ?? this.livraisonId,
      factureId: factureId ?? this.factureId,
      montant: montant ?? this.montant,
      date: date ?? this.date,
      mode: mode ?? this.mode,
      note: note ?? this.note,
      statut: statut ?? this.statut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (livraisonId.present) {
      map['livraison_id'] = Variable<String>(livraisonId.value);
    }
    if (factureId.present) {
      map['facture_id'] = Variable<String>(factureId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<double>(montant.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaiementsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('clientId: $clientId, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('factureId: $factureId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('mode: $mode, ')
          ..write('note: $note, ')
          ..write('statut: $statut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RetoursClientTable extends RetoursClient
    with TableInfo<$RetoursClientTable, RetoursClientData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RetoursClientTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _livraisonIdMeta = const VerificationMeta(
    'livraisonId',
  );
  @override
  late final GeneratedColumn<String> livraisonId = GeneratedColumn<String>(
    'livraison_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES livraison (id)',
    ),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piece (id)',
    ),
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motifMeta = const VerificationMeta('motif');
  @override
  late final GeneratedColumn<String> motif = GeneratedColumn<String>(
    'motif',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decisionMeta = const VerificationMeta(
    'decision',
  );
  @override
  late final GeneratedColumn<String> decision = GeneratedColumn<String>(
    'decision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    livraisonId,
    pieceId,
    quantite,
    motif,
    decision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'retour_client';
  @override
  VerificationContext validateIntegrity(
    Insertable<RetoursClientData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('livraison_id')) {
      context.handle(
        _livraisonIdMeta,
        livraisonId.isAcceptableOrUnknown(
          data['livraison_id']!,
          _livraisonIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_livraisonIdMeta);
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pieceIdMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('motif')) {
      context.handle(
        _motifMeta,
        motif.isAcceptableOrUnknown(data['motif']!, _motifMeta),
      );
    } else if (isInserting) {
      context.missing(_motifMeta);
    }
    if (data.containsKey('decision')) {
      context.handle(
        _decisionMeta,
        decision.isAcceptableOrUnknown(data['decision']!, _decisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RetoursClientData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RetoursClientData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      livraisonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}livraison_id'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      motif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif'],
      )!,
      decision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision'],
      ),
    );
  }

  @override
  $RetoursClientTable createAlias(String alias) {
    return $RetoursClientTable(attachedDatabase, alias);
  }
}

class RetoursClientData extends DataClass
    implements Insertable<RetoursClientData> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String livraisonId;
  final String pieceId;
  final int quantite;
  final String motif;

  /// `retouche`, `refabrication`, `avoir`.
  final String? decision;
  const RetoursClientData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    required this.livraisonId,
    required this.pieceId,
    required this.quantite,
    required this.motif,
    this.decision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    map['livraison_id'] = Variable<String>(livraisonId);
    map['piece_id'] = Variable<String>(pieceId);
    map['quantite'] = Variable<int>(quantite);
    map['motif'] = Variable<String>(motif);
    if (!nullToAbsent || decision != null) {
      map['decision'] = Variable<String>(decision);
    }
    return map;
  }

  RetoursClientCompanion toCompanion(bool nullToAbsent) {
    return RetoursClientCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      livraisonId: Value(livraisonId),
      pieceId: Value(pieceId),
      quantite: Value(quantite),
      motif: Value(motif),
      decision: decision == null && nullToAbsent
          ? const Value.absent()
          : Value(decision),
    );
  }

  factory RetoursClientData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RetoursClientData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      livraisonId: serializer.fromJson<String>(json['livraisonId']),
      pieceId: serializer.fromJson<String>(json['pieceId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      motif: serializer.fromJson<String>(json['motif']),
      decision: serializer.fromJson<String?>(json['decision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'livraisonId': serializer.toJson<String>(livraisonId),
      'pieceId': serializer.toJson<String>(pieceId),
      'quantite': serializer.toJson<int>(quantite),
      'motif': serializer.toJson<String>(motif),
      'decision': serializer.toJson<String?>(decision),
    };
  }

  RetoursClientData copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    String? livraisonId,
    String? pieceId,
    int? quantite,
    String? motif,
    Value<String?> decision = const Value.absent(),
  }) => RetoursClientData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    livraisonId: livraisonId ?? this.livraisonId,
    pieceId: pieceId ?? this.pieceId,
    quantite: quantite ?? this.quantite,
    motif: motif ?? this.motif,
    decision: decision.present ? decision.value : this.decision,
  );
  RetoursClientData copyWithCompanion(RetoursClientCompanion data) {
    return RetoursClientData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      livraisonId: data.livraisonId.present
          ? data.livraisonId.value
          : this.livraisonId,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      motif: data.motif.present ? data.motif.value : this.motif,
      decision: data.decision.present ? data.decision.value : this.decision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RetoursClientData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('pieceId: $pieceId, ')
          ..write('quantite: $quantite, ')
          ..write('motif: $motif, ')
          ..write('decision: $decision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    livraisonId,
    pieceId,
    quantite,
    motif,
    decision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RetoursClientData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.livraisonId == this.livraisonId &&
          other.pieceId == this.pieceId &&
          other.quantite == this.quantite &&
          other.motif == this.motif &&
          other.decision == this.decision);
}

class RetoursClientCompanion extends UpdateCompanion<RetoursClientData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String> livraisonId;
  final Value<String> pieceId;
  final Value<int> quantite;
  final Value<String> motif;
  final Value<String?> decision;
  final Value<int> rowid;
  const RetoursClientCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.livraisonId = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.motif = const Value.absent(),
    this.decision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RetoursClientCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    required String livraisonId,
    required String pieceId,
    required int quantite,
    required String motif,
    this.decision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : livraisonId = Value(livraisonId),
       pieceId = Value(pieceId),
       quantite = Value(quantite),
       motif = Value(motif);
  static Insertable<RetoursClientData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? livraisonId,
    Expression<String>? pieceId,
    Expression<int>? quantite,
    Expression<String>? motif,
    Expression<String>? decision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (livraisonId != null) 'livraison_id': livraisonId,
      if (pieceId != null) 'piece_id': pieceId,
      if (quantite != null) 'quantite': quantite,
      if (motif != null) 'motif': motif,
      if (decision != null) 'decision': decision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RetoursClientCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String>? livraisonId,
    Value<String>? pieceId,
    Value<int>? quantite,
    Value<String>? motif,
    Value<String?>? decision,
    Value<int>? rowid,
  }) {
    return RetoursClientCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      livraisonId: livraisonId ?? this.livraisonId,
      pieceId: pieceId ?? this.pieceId,
      quantite: quantite ?? this.quantite,
      motif: motif ?? this.motif,
      decision: decision ?? this.decision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (livraisonId.present) {
      map['livraison_id'] = Variable<String>(livraisonId.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (motif.present) {
      map['motif'] = Variable<String>(motif.value);
    }
    if (decision.present) {
      map['decision'] = Variable<String>(decision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RetoursClientCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('livraisonId: $livraisonId, ')
          ..write('pieceId: $pieceId, ')
          ..write('quantite: $quantite, ')
          ..write('motif: $motif, ')
          ..write('decision: $decision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoriquesTable extends Historiques
    with TableInfo<$HistoriquesTable, Historique> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoriquesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: () => DateTime.now().toUtc(),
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
    clientDefault: () => DateTime.now().toUtc(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appareilOrigineMeta = const VerificationMeta(
    'appareilOrigine',
  );
  @override
  late final GeneratedColumn<String> appareilOrigine = GeneratedColumn<String>(
    'appareil_origine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supprimeMeta = const VerificationMeta(
    'supprime',
  );
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
    'supprime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supprime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entiteMeta = const VerificationMeta('entite');
  @override
  late final GeneratedColumn<String> entite = GeneratedColumn<String>(
    'entite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entiteIdMeta = const VerificationMeta(
    'entiteId',
  );
  @override
  late final GeneratedColumn<String> entiteId = GeneratedColumn<String>(
    'entite_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appareilIdMeta = const VerificationMeta(
    'appareilId',
  );
  @override
  late final GeneratedColumn<String> appareilId = GeneratedColumn<String>(
    'appareil_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etapeAvantMeta = const VerificationMeta(
    'etapeAvant',
  );
  @override
  late final GeneratedColumn<String> etapeAvant = GeneratedColumn<String>(
    'etape_avant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _etapeApresMeta = const VerificationMeta(
    'etapeApres',
  );
  @override
  late final GeneratedColumn<String> etapeApres = GeneratedColumn<String>(
    'etape_apres',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motifMeta = const VerificationMeta('motif');
  @override
  late final GeneratedColumn<String> motif = GeneratedColumn<String>(
    'motif',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _horodatageMeta = const VerificationMeta(
    'horodatage',
  );
  @override
  late final GeneratedColumn<DateTime> horodatage = GeneratedColumn<DateTime>(
    'horodatage',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    entite,
    entiteId,
    utilisateurId,
    appareilId,
    action,
    type,
    etapeAvant,
    etapeApres,
    motif,
    details,
    horodatage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historique';
  @override
  VerificationContext validateIntegrity(
    Insertable<Historique> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('appareil_origine')) {
      context.handle(
        _appareilOrigineMeta,
        appareilOrigine.isAcceptableOrUnknown(
          data['appareil_origine']!,
          _appareilOrigineMeta,
        ),
      );
    }
    if (data.containsKey('supprime')) {
      context.handle(
        _supprimeMeta,
        supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta),
      );
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    }
    if (data.containsKey('entite')) {
      context.handle(
        _entiteMeta,
        entite.isAcceptableOrUnknown(data['entite']!, _entiteMeta),
      );
    } else if (isInserting) {
      context.missing(_entiteMeta);
    }
    if (data.containsKey('entite_id')) {
      context.handle(
        _entiteIdMeta,
        entiteId.isAcceptableOrUnknown(data['entite_id']!, _entiteIdMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    }
    if (data.containsKey('appareil_id')) {
      context.handle(
        _appareilIdMeta,
        appareilId.isAcceptableOrUnknown(data['appareil_id']!, _appareilIdMeta),
      );
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('etape_avant')) {
      context.handle(
        _etapeAvantMeta,
        etapeAvant.isAcceptableOrUnknown(data['etape_avant']!, _etapeAvantMeta),
      );
    }
    if (data.containsKey('etape_apres')) {
      context.handle(
        _etapeApresMeta,
        etapeApres.isAcceptableOrUnknown(data['etape_apres']!, _etapeApresMeta),
      );
    }
    if (data.containsKey('motif')) {
      context.handle(
        _motifMeta,
        motif.isAcceptableOrUnknown(data['motif']!, _motifMeta),
      );
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('horodatage')) {
      context.handle(
        _horodatageMeta,
        horodatage.isAcceptableOrUnknown(data['horodatage']!, _horodatageMeta),
      );
    } else if (isInserting) {
      context.missing(_horodatageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Historique map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Historique(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      appareilOrigine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_origine'],
      ),
      supprime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supprime'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      ),
      entite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entite'],
      )!,
      entiteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entite_id'],
      ),
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      ),
      appareilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appareil_id'],
      ),
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      etapeAvant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etape_avant'],
      ),
      etapeApres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etape_apres'],
      ),
      motif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif'],
      ),
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
      horodatage: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}horodatage'],
      )!,
    );
  }

  @override
  $HistoriquesTable createAlias(String alias) {
    return $HistoriquesTable(attachedDatabase, alias);
  }
}

class Historique extends DataClass implements Insertable<Historique> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int rev;
  final String? appareilOrigine;
  final bool supprime;
  final String? pieceId;

  /// Table concernée (`piece`, `utilisateur`, `role`, …) et id de la ligne.
  final String entite;
  final String? entiteId;
  final String? utilisateurId;
  final String? appareilId;

  /// Action (code stable, traduit à l'affichage) : `creation`, `modification`, `archivage`…
  final String action;

  /// `avance`, `retour`, `correction`, `creation`, `modification`, `systeme`.
  final String type;
  final String? etapeAvant;
  final String? etapeApres;
  final String? motif;

  /// Détails libres (JSON).
  final String? details;
  final DateTime horodatage;
  const Historique({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.rev,
    this.appareilOrigine,
    required this.supprime,
    this.pieceId,
    required this.entite,
    this.entiteId,
    this.utilisateurId,
    this.appareilId,
    required this.action,
    required this.type,
    this.etapeAvant,
    this.etapeApres,
    this.motif,
    this.details,
    required this.horodatage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || appareilOrigine != null) {
      map['appareil_origine'] = Variable<String>(appareilOrigine);
    }
    map['supprime'] = Variable<bool>(supprime);
    if (!nullToAbsent || pieceId != null) {
      map['piece_id'] = Variable<String>(pieceId);
    }
    map['entite'] = Variable<String>(entite);
    if (!nullToAbsent || entiteId != null) {
      map['entite_id'] = Variable<String>(entiteId);
    }
    if (!nullToAbsent || utilisateurId != null) {
      map['utilisateur_id'] = Variable<String>(utilisateurId);
    }
    if (!nullToAbsent || appareilId != null) {
      map['appareil_id'] = Variable<String>(appareilId);
    }
    map['action'] = Variable<String>(action);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || etapeAvant != null) {
      map['etape_avant'] = Variable<String>(etapeAvant);
    }
    if (!nullToAbsent || etapeApres != null) {
      map['etape_apres'] = Variable<String>(etapeApres);
    }
    if (!nullToAbsent || motif != null) {
      map['motif'] = Variable<String>(motif);
    }
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    map['horodatage'] = Variable<DateTime>(horodatage);
    return map;
  }

  HistoriquesCompanion toCompanion(bool nullToAbsent) {
    return HistoriquesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      rev: Value(rev),
      appareilOrigine: appareilOrigine == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilOrigine),
      supprime: Value(supprime),
      pieceId: pieceId == null && nullToAbsent
          ? const Value.absent()
          : Value(pieceId),
      entite: Value(entite),
      entiteId: entiteId == null && nullToAbsent
          ? const Value.absent()
          : Value(entiteId),
      utilisateurId: utilisateurId == null && nullToAbsent
          ? const Value.absent()
          : Value(utilisateurId),
      appareilId: appareilId == null && nullToAbsent
          ? const Value.absent()
          : Value(appareilId),
      action: Value(action),
      type: Value(type),
      etapeAvant: etapeAvant == null && nullToAbsent
          ? const Value.absent()
          : Value(etapeAvant),
      etapeApres: etapeApres == null && nullToAbsent
          ? const Value.absent()
          : Value(etapeApres),
      motif: motif == null && nullToAbsent
          ? const Value.absent()
          : Value(motif),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
      horodatage: Value(horodatage),
    );
  }

  factory Historique.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Historique(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      appareilOrigine: serializer.fromJson<String?>(json['appareilOrigine']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      pieceId: serializer.fromJson<String?>(json['pieceId']),
      entite: serializer.fromJson<String>(json['entite']),
      entiteId: serializer.fromJson<String?>(json['entiteId']),
      utilisateurId: serializer.fromJson<String?>(json['utilisateurId']),
      appareilId: serializer.fromJson<String?>(json['appareilId']),
      action: serializer.fromJson<String>(json['action']),
      type: serializer.fromJson<String>(json['type']),
      etapeAvant: serializer.fromJson<String?>(json['etapeAvant']),
      etapeApres: serializer.fromJson<String?>(json['etapeApres']),
      motif: serializer.fromJson<String?>(json['motif']),
      details: serializer.fromJson<String?>(json['details']),
      horodatage: serializer.fromJson<DateTime>(json['horodatage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rev': serializer.toJson<int>(rev),
      'appareilOrigine': serializer.toJson<String?>(appareilOrigine),
      'supprime': serializer.toJson<bool>(supprime),
      'pieceId': serializer.toJson<String?>(pieceId),
      'entite': serializer.toJson<String>(entite),
      'entiteId': serializer.toJson<String?>(entiteId),
      'utilisateurId': serializer.toJson<String?>(utilisateurId),
      'appareilId': serializer.toJson<String?>(appareilId),
      'action': serializer.toJson<String>(action),
      'type': serializer.toJson<String>(type),
      'etapeAvant': serializer.toJson<String?>(etapeAvant),
      'etapeApres': serializer.toJson<String?>(etapeApres),
      'motif': serializer.toJson<String?>(motif),
      'details': serializer.toJson<String?>(details),
      'horodatage': serializer.toJson<DateTime>(horodatage),
    };
  }

  Historique copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? rev,
    Value<String?> appareilOrigine = const Value.absent(),
    bool? supprime,
    Value<String?> pieceId = const Value.absent(),
    String? entite,
    Value<String?> entiteId = const Value.absent(),
    Value<String?> utilisateurId = const Value.absent(),
    Value<String?> appareilId = const Value.absent(),
    String? action,
    String? type,
    Value<String?> etapeAvant = const Value.absent(),
    Value<String?> etapeApres = const Value.absent(),
    Value<String?> motif = const Value.absent(),
    Value<String?> details = const Value.absent(),
    DateTime? horodatage,
  }) => Historique(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    rev: rev ?? this.rev,
    appareilOrigine: appareilOrigine.present
        ? appareilOrigine.value
        : this.appareilOrigine,
    supprime: supprime ?? this.supprime,
    pieceId: pieceId.present ? pieceId.value : this.pieceId,
    entite: entite ?? this.entite,
    entiteId: entiteId.present ? entiteId.value : this.entiteId,
    utilisateurId: utilisateurId.present
        ? utilisateurId.value
        : this.utilisateurId,
    appareilId: appareilId.present ? appareilId.value : this.appareilId,
    action: action ?? this.action,
    type: type ?? this.type,
    etapeAvant: etapeAvant.present ? etapeAvant.value : this.etapeAvant,
    etapeApres: etapeApres.present ? etapeApres.value : this.etapeApres,
    motif: motif.present ? motif.value : this.motif,
    details: details.present ? details.value : this.details,
    horodatage: horodatage ?? this.horodatage,
  );
  Historique copyWithCompanion(HistoriquesCompanion data) {
    return Historique(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      appareilOrigine: data.appareilOrigine.present
          ? data.appareilOrigine.value
          : this.appareilOrigine,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      entite: data.entite.present ? data.entite.value : this.entite,
      entiteId: data.entiteId.present ? data.entiteId.value : this.entiteId,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      appareilId: data.appareilId.present
          ? data.appareilId.value
          : this.appareilId,
      action: data.action.present ? data.action.value : this.action,
      type: data.type.present ? data.type.value : this.type,
      etapeAvant: data.etapeAvant.present
          ? data.etapeAvant.value
          : this.etapeAvant,
      etapeApres: data.etapeApres.present
          ? data.etapeApres.value
          : this.etapeApres,
      motif: data.motif.present ? data.motif.value : this.motif,
      details: data.details.present ? data.details.value : this.details,
      horodatage: data.horodatage.present
          ? data.horodatage.value
          : this.horodatage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Historique(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('entite: $entite, ')
          ..write('entiteId: $entiteId, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('appareilId: $appareilId, ')
          ..write('action: $action, ')
          ..write('type: $type, ')
          ..write('etapeAvant: $etapeAvant, ')
          ..write('etapeApres: $etapeApres, ')
          ..write('motif: $motif, ')
          ..write('details: $details, ')
          ..write('horodatage: $horodatage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    rev,
    appareilOrigine,
    supprime,
    pieceId,
    entite,
    entiteId,
    utilisateurId,
    appareilId,
    action,
    type,
    etapeAvant,
    etapeApres,
    motif,
    details,
    horodatage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Historique &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.rev == this.rev &&
          other.appareilOrigine == this.appareilOrigine &&
          other.supprime == this.supprime &&
          other.pieceId == this.pieceId &&
          other.entite == this.entite &&
          other.entiteId == this.entiteId &&
          other.utilisateurId == this.utilisateurId &&
          other.appareilId == this.appareilId &&
          other.action == this.action &&
          other.type == this.type &&
          other.etapeAvant == this.etapeAvant &&
          other.etapeApres == this.etapeApres &&
          other.motif == this.motif &&
          other.details == this.details &&
          other.horodatage == this.horodatage);
}

class HistoriquesCompanion extends UpdateCompanion<Historique> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rev;
  final Value<String?> appareilOrigine;
  final Value<bool> supprime;
  final Value<String?> pieceId;
  final Value<String> entite;
  final Value<String?> entiteId;
  final Value<String?> utilisateurId;
  final Value<String?> appareilId;
  final Value<String> action;
  final Value<String> type;
  final Value<String?> etapeAvant;
  final Value<String?> etapeApres;
  final Value<String?> motif;
  final Value<String?> details;
  final Value<DateTime> horodatage;
  final Value<int> rowid;
  const HistoriquesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.entite = const Value.absent(),
    this.entiteId = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.appareilId = const Value.absent(),
    this.action = const Value.absent(),
    this.type = const Value.absent(),
    this.etapeAvant = const Value.absent(),
    this.etapeApres = const Value.absent(),
    this.motif = const Value.absent(),
    this.details = const Value.absent(),
    this.horodatage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoriquesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.appareilOrigine = const Value.absent(),
    this.supprime = const Value.absent(),
    this.pieceId = const Value.absent(),
    required String entite,
    this.entiteId = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.appareilId = const Value.absent(),
    required String action,
    required String type,
    this.etapeAvant = const Value.absent(),
    this.etapeApres = const Value.absent(),
    this.motif = const Value.absent(),
    this.details = const Value.absent(),
    required DateTime horodatage,
    this.rowid = const Value.absent(),
  }) : entite = Value(entite),
       action = Value(action),
       type = Value(type),
       horodatage = Value(horodatage);
  static Insertable<Historique> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rev,
    Expression<String>? appareilOrigine,
    Expression<bool>? supprime,
    Expression<String>? pieceId,
    Expression<String>? entite,
    Expression<String>? entiteId,
    Expression<String>? utilisateurId,
    Expression<String>? appareilId,
    Expression<String>? action,
    Expression<String>? type,
    Expression<String>? etapeAvant,
    Expression<String>? etapeApres,
    Expression<String>? motif,
    Expression<String>? details,
    Expression<DateTime>? horodatage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rev != null) 'rev': rev,
      if (appareilOrigine != null) 'appareil_origine': appareilOrigine,
      if (supprime != null) 'supprime': supprime,
      if (pieceId != null) 'piece_id': pieceId,
      if (entite != null) 'entite': entite,
      if (entiteId != null) 'entite_id': entiteId,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (appareilId != null) 'appareil_id': appareilId,
      if (action != null) 'action': action,
      if (type != null) 'type': type,
      if (etapeAvant != null) 'etape_avant': etapeAvant,
      if (etapeApres != null) 'etape_apres': etapeApres,
      if (motif != null) 'motif': motif,
      if (details != null) 'details': details,
      if (horodatage != null) 'horodatage': horodatage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoriquesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rev,
    Value<String?>? appareilOrigine,
    Value<bool>? supprime,
    Value<String?>? pieceId,
    Value<String>? entite,
    Value<String?>? entiteId,
    Value<String?>? utilisateurId,
    Value<String?>? appareilId,
    Value<String>? action,
    Value<String>? type,
    Value<String?>? etapeAvant,
    Value<String?>? etapeApres,
    Value<String?>? motif,
    Value<String?>? details,
    Value<DateTime>? horodatage,
    Value<int>? rowid,
  }) {
    return HistoriquesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rev: rev ?? this.rev,
      appareilOrigine: appareilOrigine ?? this.appareilOrigine,
      supprime: supprime ?? this.supprime,
      pieceId: pieceId ?? this.pieceId,
      entite: entite ?? this.entite,
      entiteId: entiteId ?? this.entiteId,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      appareilId: appareilId ?? this.appareilId,
      action: action ?? this.action,
      type: type ?? this.type,
      etapeAvant: etapeAvant ?? this.etapeAvant,
      etapeApres: etapeApres ?? this.etapeApres,
      motif: motif ?? this.motif,
      details: details ?? this.details,
      horodatage: horodatage ?? this.horodatage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (appareilOrigine.present) {
      map['appareil_origine'] = Variable<String>(appareilOrigine.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (entite.present) {
      map['entite'] = Variable<String>(entite.value);
    }
    if (entiteId.present) {
      map['entite_id'] = Variable<String>(entiteId.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (appareilId.present) {
      map['appareil_id'] = Variable<String>(appareilId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (etapeAvant.present) {
      map['etape_avant'] = Variable<String>(etapeAvant.value);
    }
    if (etapeApres.present) {
      map['etape_apres'] = Variable<String>(etapeApres.value);
    }
    if (motif.present) {
      map['motif'] = Variable<String>(motif.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (horodatage.present) {
      map['horodatage'] = Variable<DateTime>(horodatage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoriquesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rev: $rev, ')
          ..write('appareilOrigine: $appareilOrigine, ')
          ..write('supprime: $supprime, ')
          ..write('pieceId: $pieceId, ')
          ..write('entite: $entite, ')
          ..write('entiteId: $entiteId, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('appareilId: $appareilId, ')
          ..write('action: $action, ')
          ..write('type: $type, ')
          ..write('etapeAvant: $etapeAvant, ')
          ..write('etapeApres: $etapeApres, ')
          ..write('motif: $motif, ')
          ..write('details: $details, ')
          ..write('horodatage: $horodatage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncFileAttenteTable extends SyncFileAttente
    with TableInfo<$SyncFileAttenteTable, SyncFileAttenteData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncFileAttenteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomTableMeta = const VerificationMeta(
    'nomTable',
  );
  @override
  late final GeneratedColumn<String> nomTable = GeneratedColumn<String>(
    'nom_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ligneIdMeta = const VerificationMeta(
    'ligneId',
  );
  @override
  late final GeneratedColumn<String> ligneId = GeneratedColumn<String>(
    'ligne_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _donneesMeta = const VerificationMeta(
    'donnees',
  );
  @override
  late final GeneratedColumn<String> donnees = GeneratedColumn<String>(
    'donnees',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creeLeMeta = const VerificationMeta('creeLe');
  @override
  late final GeneratedColumn<DateTime> creeLe = GeneratedColumn<DateTime>(
    'cree_le',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tentativesMeta = const VerificationMeta(
    'tentatives',
  );
  @override
  late final GeneratedColumn<int> tentatives = GeneratedColumn<int>(
    'tentatives',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    nomTable,
    ligneId,
    donnees,
    creeLe,
    tentatives,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_file_attente';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncFileAttenteData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('nom_table')) {
      context.handle(
        _nomTableMeta,
        nomTable.isAcceptableOrUnknown(data['nom_table']!, _nomTableMeta),
      );
    } else if (isInserting) {
      context.missing(_nomTableMeta);
    }
    if (data.containsKey('ligne_id')) {
      context.handle(
        _ligneIdMeta,
        ligneId.isAcceptableOrUnknown(data['ligne_id']!, _ligneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ligneIdMeta);
    }
    if (data.containsKey('donnees')) {
      context.handle(
        _donneesMeta,
        donnees.isAcceptableOrUnknown(data['donnees']!, _donneesMeta),
      );
    } else if (isInserting) {
      context.missing(_donneesMeta);
    }
    if (data.containsKey('cree_le')) {
      context.handle(
        _creeLeMeta,
        creeLe.isAcceptableOrUnknown(data['cree_le']!, _creeLeMeta),
      );
    } else if (isInserting) {
      context.missing(_creeLeMeta);
    }
    if (data.containsKey('tentatives')) {
      context.handle(
        _tentativesMeta,
        tentatives.isAcceptableOrUnknown(data['tentatives']!, _tentativesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  SyncFileAttenteData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncFileAttenteData(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      nomTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_table'],
      )!,
      ligneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ligne_id'],
      )!,
      donnees: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}donnees'],
      )!,
      creeLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cree_le'],
      )!,
      tentatives: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tentatives'],
      )!,
    );
  }

  @override
  $SyncFileAttenteTable createAlias(String alias) {
    return $SyncFileAttenteTable(attachedDatabase, alias);
  }
}

class SyncFileAttenteData extends DataClass
    implements Insertable<SyncFileAttenteData> {
  final int seq;
  final String nomTable;
  final String ligneId;
  final String donnees;
  final DateTime creeLe;
  final int tentatives;
  const SyncFileAttenteData({
    required this.seq,
    required this.nomTable,
    required this.ligneId,
    required this.donnees,
    required this.creeLe,
    required this.tentatives,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['nom_table'] = Variable<String>(nomTable);
    map['ligne_id'] = Variable<String>(ligneId);
    map['donnees'] = Variable<String>(donnees);
    map['cree_le'] = Variable<DateTime>(creeLe);
    map['tentatives'] = Variable<int>(tentatives);
    return map;
  }

  SyncFileAttenteCompanion toCompanion(bool nullToAbsent) {
    return SyncFileAttenteCompanion(
      seq: Value(seq),
      nomTable: Value(nomTable),
      ligneId: Value(ligneId),
      donnees: Value(donnees),
      creeLe: Value(creeLe),
      tentatives: Value(tentatives),
    );
  }

  factory SyncFileAttenteData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncFileAttenteData(
      seq: serializer.fromJson<int>(json['seq']),
      nomTable: serializer.fromJson<String>(json['nomTable']),
      ligneId: serializer.fromJson<String>(json['ligneId']),
      donnees: serializer.fromJson<String>(json['donnees']),
      creeLe: serializer.fromJson<DateTime>(json['creeLe']),
      tentatives: serializer.fromJson<int>(json['tentatives']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'nomTable': serializer.toJson<String>(nomTable),
      'ligneId': serializer.toJson<String>(ligneId),
      'donnees': serializer.toJson<String>(donnees),
      'creeLe': serializer.toJson<DateTime>(creeLe),
      'tentatives': serializer.toJson<int>(tentatives),
    };
  }

  SyncFileAttenteData copyWith({
    int? seq,
    String? nomTable,
    String? ligneId,
    String? donnees,
    DateTime? creeLe,
    int? tentatives,
  }) => SyncFileAttenteData(
    seq: seq ?? this.seq,
    nomTable: nomTable ?? this.nomTable,
    ligneId: ligneId ?? this.ligneId,
    donnees: donnees ?? this.donnees,
    creeLe: creeLe ?? this.creeLe,
    tentatives: tentatives ?? this.tentatives,
  );
  SyncFileAttenteData copyWithCompanion(SyncFileAttenteCompanion data) {
    return SyncFileAttenteData(
      seq: data.seq.present ? data.seq.value : this.seq,
      nomTable: data.nomTable.present ? data.nomTable.value : this.nomTable,
      ligneId: data.ligneId.present ? data.ligneId.value : this.ligneId,
      donnees: data.donnees.present ? data.donnees.value : this.donnees,
      creeLe: data.creeLe.present ? data.creeLe.value : this.creeLe,
      tentatives: data.tentatives.present
          ? data.tentatives.value
          : this.tentatives,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncFileAttenteData(')
          ..write('seq: $seq, ')
          ..write('nomTable: $nomTable, ')
          ..write('ligneId: $ligneId, ')
          ..write('donnees: $donnees, ')
          ..write('creeLe: $creeLe, ')
          ..write('tentatives: $tentatives')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, nomTable, ligneId, donnees, creeLe, tentatives);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncFileAttenteData &&
          other.seq == this.seq &&
          other.nomTable == this.nomTable &&
          other.ligneId == this.ligneId &&
          other.donnees == this.donnees &&
          other.creeLe == this.creeLe &&
          other.tentatives == this.tentatives);
}

class SyncFileAttenteCompanion extends UpdateCompanion<SyncFileAttenteData> {
  final Value<int> seq;
  final Value<String> nomTable;
  final Value<String> ligneId;
  final Value<String> donnees;
  final Value<DateTime> creeLe;
  final Value<int> tentatives;
  const SyncFileAttenteCompanion({
    this.seq = const Value.absent(),
    this.nomTable = const Value.absent(),
    this.ligneId = const Value.absent(),
    this.donnees = const Value.absent(),
    this.creeLe = const Value.absent(),
    this.tentatives = const Value.absent(),
  });
  SyncFileAttenteCompanion.insert({
    this.seq = const Value.absent(),
    required String nomTable,
    required String ligneId,
    required String donnees,
    required DateTime creeLe,
    this.tentatives = const Value.absent(),
  }) : nomTable = Value(nomTable),
       ligneId = Value(ligneId),
       donnees = Value(donnees),
       creeLe = Value(creeLe);
  static Insertable<SyncFileAttenteData> custom({
    Expression<int>? seq,
    Expression<String>? nomTable,
    Expression<String>? ligneId,
    Expression<String>? donnees,
    Expression<DateTime>? creeLe,
    Expression<int>? tentatives,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (nomTable != null) 'nom_table': nomTable,
      if (ligneId != null) 'ligne_id': ligneId,
      if (donnees != null) 'donnees': donnees,
      if (creeLe != null) 'cree_le': creeLe,
      if (tentatives != null) 'tentatives': tentatives,
    });
  }

  SyncFileAttenteCompanion copyWith({
    Value<int>? seq,
    Value<String>? nomTable,
    Value<String>? ligneId,
    Value<String>? donnees,
    Value<DateTime>? creeLe,
    Value<int>? tentatives,
  }) {
    return SyncFileAttenteCompanion(
      seq: seq ?? this.seq,
      nomTable: nomTable ?? this.nomTable,
      ligneId: ligneId ?? this.ligneId,
      donnees: donnees ?? this.donnees,
      creeLe: creeLe ?? this.creeLe,
      tentatives: tentatives ?? this.tentatives,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (nomTable.present) {
      map['nom_table'] = Variable<String>(nomTable.value);
    }
    if (ligneId.present) {
      map['ligne_id'] = Variable<String>(ligneId.value);
    }
    if (donnees.present) {
      map['donnees'] = Variable<String>(donnees.value);
    }
    if (creeLe.present) {
      map['cree_le'] = Variable<DateTime>(creeLe.value);
    }
    if (tentatives.present) {
      map['tentatives'] = Variable<int>(tentatives.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncFileAttenteCompanion(')
          ..write('seq: $seq, ')
          ..write('nomTable: $nomTable, ')
          ..write('ligneId: $ligneId, ')
          ..write('donnees: $donnees, ')
          ..write('creeLe: $creeLe, ')
          ..write('tentatives: $tentatives')
          ..write(')'))
        .toString();
  }
}

class $SyncEtatTable extends SyncEtat
    with TableInfo<$SyncEtatTable, SyncEtatData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEtatTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cleMeta = const VerificationMeta('cle');
  @override
  late final GeneratedColumn<String> cle = GeneratedColumn<String>(
    'cle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valeurMeta = const VerificationMeta('valeur');
  @override
  late final GeneratedColumn<String> valeur = GeneratedColumn<String>(
    'valeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cle, valeur];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_etat';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncEtatData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cle')) {
      context.handle(
        _cleMeta,
        cle.isAcceptableOrUnknown(data['cle']!, _cleMeta),
      );
    } else if (isInserting) {
      context.missing(_cleMeta);
    }
    if (data.containsKey('valeur')) {
      context.handle(
        _valeurMeta,
        valeur.isAcceptableOrUnknown(data['valeur']!, _valeurMeta),
      );
    } else if (isInserting) {
      context.missing(_valeurMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cle};
  @override
  SyncEtatData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEtatData(
      cle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cle'],
      )!,
      valeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valeur'],
      )!,
    );
  }

  @override
  $SyncEtatTable createAlias(String alias) {
    return $SyncEtatTable(attachedDatabase, alias);
  }
}

class SyncEtatData extends DataClass implements Insertable<SyncEtatData> {
  final String cle;
  final String valeur;
  const SyncEtatData({required this.cle, required this.valeur});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cle'] = Variable<String>(cle);
    map['valeur'] = Variable<String>(valeur);
    return map;
  }

  SyncEtatCompanion toCompanion(bool nullToAbsent) {
    return SyncEtatCompanion(cle: Value(cle), valeur: Value(valeur));
  }

  factory SyncEtatData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEtatData(
      cle: serializer.fromJson<String>(json['cle']),
      valeur: serializer.fromJson<String>(json['valeur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cle': serializer.toJson<String>(cle),
      'valeur': serializer.toJson<String>(valeur),
    };
  }

  SyncEtatData copyWith({String? cle, String? valeur}) =>
      SyncEtatData(cle: cle ?? this.cle, valeur: valeur ?? this.valeur);
  SyncEtatData copyWithCompanion(SyncEtatCompanion data) {
    return SyncEtatData(
      cle: data.cle.present ? data.cle.value : this.cle,
      valeur: data.valeur.present ? data.valeur.value : this.valeur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEtatData(')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cle, valeur);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEtatData &&
          other.cle == this.cle &&
          other.valeur == this.valeur);
}

class SyncEtatCompanion extends UpdateCompanion<SyncEtatData> {
  final Value<String> cle;
  final Value<String> valeur;
  final Value<int> rowid;
  const SyncEtatCompanion({
    this.cle = const Value.absent(),
    this.valeur = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEtatCompanion.insert({
    required String cle,
    required String valeur,
    this.rowid = const Value.absent(),
  }) : cle = Value(cle),
       valeur = Value(valeur);
  static Insertable<SyncEtatData> custom({
    Expression<String>? cle,
    Expression<String>? valeur,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cle != null) 'cle': cle,
      if (valeur != null) 'valeur': valeur,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEtatCompanion copyWith({
    Value<String>? cle,
    Value<String>? valeur,
    Value<int>? rowid,
  }) {
    return SyncEtatCompanion(
      cle: cle ?? this.cle,
      valeur: valeur ?? this.valeur,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cle.present) {
      map['cle'] = Variable<String>(cle.value);
    }
    if (valeur.present) {
      map['valeur'] = Variable<String>(valeur.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEtatCompanion(')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $RolesTable roles = $RolesTable(this);
  late final $UtilisateursTable utilisateurs = $UtilisateursTable(this);
  late final $UtilisateurRolesTable utilisateurRoles = $UtilisateurRolesTable(
    this,
  );
  late final $MachinesTable machines = $MachinesTable(this);
  late final $UtilisateurMachinesTable utilisateurMachines =
      $UtilisateurMachinesTable(this);
  late final $ClientsTable clients = $ClientsTable(this);
  late final $ClientContactsTable clientContacts = $ClientContactsTable(this);
  late final $MatieresTable matieres = $MatieresTable(this);
  late final $EtapesTable etapes = $EtapesTable(this);
  late final $MotifsTable motifs = $MotifsTable(this);
  late final $NiveauxPrioriteTable niveauxPriorite = $NiveauxPrioriteTable(
    this,
  );
  late final $ParametresTable parametres = $ParametresTable(this);
  late final $PreferencesUtilisateurTable preferencesUtilisateur =
      $PreferencesUtilisateurTable(this);
  late final $AppareilsTable appareils = $AppareilsTable(this);
  late final $SequencesTable sequences = $SequencesTable(this);
  late final $MethodesTarificationTable methodesTarification =
      $MethodesTarificationTable(this);
  late final $ArticlesClientTable articlesClient = $ArticlesClientTable(this);
  late final $PlansTable plans = $PlansTable(this);
  late final $CommandesTable commandes = $CommandesTable(this);
  late final $PiecesTable pieces = $PiecesTable(this);
  late final $LotsTable lots = $LotsTable(this);
  late final $OperationsTable operations = $OperationsTable(this);
  late final $AffectationsTable affectations = $AffectationsTable(this);
  late final $PointagesTable pointages = $PointagesTable(this);
  late final $ControlesTable controles = $ControlesTable(this);
  late final $MesuresTable mesures = $MesuresTable(this);
  late final $AchatsTable achats = $AchatsTable(this);
  late final $SousTraitancesTable sousTraitances = $SousTraitancesTable(this);
  late final $FichesImprimeesTable fichesImprimees = $FichesImprimeesTable(
    this,
  );
  late final $CommentairesTable commentaires = $CommentairesTable(this);
  late final $PresencesTable presences = $PresencesTable(this);
  late final $TarificationsTable tarifications = $TarificationsTable(this);
  late final $LivraisonsTable livraisons = $LivraisonsTable(this);
  late final $LivraisonLignesTable livraisonLignes = $LivraisonLignesTable(
    this,
  );
  late final $FacturesTable factures = $FacturesTable(this);
  late final $PaiementsTable paiements = $PaiementsTable(this);
  late final $RetoursClientTable retoursClient = $RetoursClientTable(this);
  late final $HistoriquesTable historiques = $HistoriquesTable(this);
  late final $SyncFileAttenteTable syncFileAttente = $SyncFileAttenteTable(
    this,
  );
  late final $SyncEtatTable syncEtat = $SyncEtatTable(this);
  late final Index idxRoleRev = Index(
    'idx_role_rev',
    'CREATE INDEX idx_role_rev ON role (rev)',
  );
  late final Index idxUtilisateurRev = Index(
    'idx_utilisateur_rev',
    'CREATE INDEX idx_utilisateur_rev ON utilisateur (rev)',
  );
  late final Index idxUtilisateurNom = Index(
    'idx_utilisateur_nom',
    'CREATE INDEX idx_utilisateur_nom ON utilisateur (nom)',
  );
  late final Index idxUtilisateurRoleU = Index(
    'idx_utilisateur_role_u',
    'CREATE INDEX idx_utilisateur_role_u ON utilisateur_role (utilisateur_id)',
  );
  late final Index idxUtilisateurRoleRev = Index(
    'idx_utilisateur_role_rev',
    'CREATE INDEX idx_utilisateur_role_rev ON utilisateur_role (rev)',
  );
  late final Index idxMachineRev = Index(
    'idx_machine_rev',
    'CREATE INDEX idx_machine_rev ON machine (rev)',
  );
  late final Index idxUtilisateurMachineRev = Index(
    'idx_utilisateur_machine_rev',
    'CREATE INDEX idx_utilisateur_machine_rev ON utilisateur_machine (rev)',
  );
  late final Index idxClientSociete = Index(
    'idx_client_societe',
    'CREATE INDEX idx_client_societe ON client (societe_normalisee)',
  );
  late final Index idxClientRev = Index(
    'idx_client_rev',
    'CREATE INDEX idx_client_rev ON client (rev)',
  );
  late final Index idxClientContactClient = Index(
    'idx_client_contact_client',
    'CREATE INDEX idx_client_contact_client ON client_contact (client_id)',
  );
  late final Index idxMotifType = Index(
    'idx_motif_type',
    'CREATE INDEX idx_motif_type ON motif (type, ordre)',
  );
  late final Index idxArticleClient = Index(
    'idx_article_client',
    'CREATE INDEX idx_article_client ON article_client (client_id, designation)',
  );
  late final Index idxPlanArticle = Index(
    'idx_plan_article',
    'CREATE INDEX idx_plan_article ON "plan" (article_client_id)',
  );
  late final Index idxPlanPiece = Index(
    'idx_plan_piece',
    'CREATE INDEX idx_plan_piece ON "plan" (piece_id)',
  );
  late final Index idxCommandeClient = Index(
    'idx_commande_client',
    'CREATE INDEX idx_commande_client ON commande (client_id)',
  );
  late final Index idxCommandeDelai = Index(
    'idx_commande_delai',
    'CREATE INDEX idx_commande_delai ON commande (delai)',
  );
  late final Index idxCommandeDate = Index(
    'idx_commande_date',
    'CREATE INDEX idx_commande_date ON commande (date_commande)',
  );
  late final Index idxCommandeRev = Index(
    'idx_commande_rev',
    'CREATE INDEX idx_commande_rev ON commande (rev)',
  );
  late final Index idxPieceEtape = Index(
    'idx_piece_etape',
    'CREATE INDEX idx_piece_etape ON piece (etape_actuelle)',
  );
  late final Index idxPieceCommande = Index(
    'idx_piece_commande',
    'CREATE INDEX idx_piece_commande ON piece (commande_id)',
  );
  late final Index idxPieceDesignation = Index(
    'idx_piece_designation',
    'CREATE INDEX idx_piece_designation ON piece (designation)',
  );
  late final Index idxPieceStatut = Index(
    'idx_piece_statut',
    'CREATE INDEX idx_piece_statut ON piece (statut)',
  );
  late final Index idxPieceRev = Index(
    'idx_piece_rev',
    'CREATE INDEX idx_piece_rev ON piece (rev)',
  );
  late final Index idxLotPiece = Index(
    'idx_lot_piece',
    'CREATE INDEX idx_lot_piece ON lot (piece_id)',
  );
  late final Index idxLotEtape = Index(
    'idx_lot_etape',
    'CREATE INDEX idx_lot_etape ON lot (etape)',
  );
  late final Index idxOperationPiece = Index(
    'idx_operation_piece',
    'CREATE INDEX idx_operation_piece ON operation (piece_id, ordre)',
  );
  late final Index idxAffectationMachine = Index(
    'idx_affectation_machine',
    'CREATE INDEX idx_affectation_machine ON affectation (machine_id, statut, rang_file)',
  );
  late final Index idxAffectationOuvrier = Index(
    'idx_affectation_ouvrier',
    'CREATE INDEX idx_affectation_ouvrier ON affectation (ouvrier_id, statut)',
  );
  late final Index idxAffectationOperation = Index(
    'idx_affectation_operation',
    'CREATE INDEX idx_affectation_operation ON affectation (operation_id)',
  );
  late final Index idxAffectationRev = Index(
    'idx_affectation_rev',
    'CREATE INDEX idx_affectation_rev ON affectation (rev)',
  );
  late final Index idxPointageAffectation = Index(
    'idx_pointage_affectation',
    'CREATE INDEX idx_pointage_affectation ON pointage (affectation_id, horodatage)',
  );
  late final Index idxPointageOuvrier = Index(
    'idx_pointage_ouvrier',
    'CREATE INDEX idx_pointage_ouvrier ON pointage (ouvrier_id, horodatage)',
  );
  late final Index idxPointageRev = Index(
    'idx_pointage_rev',
    'CREATE INDEX idx_pointage_rev ON pointage (rev)',
  );
  late final Index idxControlePiece = Index(
    'idx_controle_piece',
    'CREATE INDEX idx_controle_piece ON controle (piece_id, date)',
  );
  late final Index idxAchatPiece = Index(
    'idx_achat_piece',
    'CREATE INDEX idx_achat_piece ON achat (piece_id)',
  );
  late final Index idxFicheStatut = Index(
    'idx_fiche_statut',
    'CREATE INDEX idx_fiche_statut ON fiche_imprimee (statut)',
  );
  late final Index idxPresenceOuvrier = Index(
    'idx_presence_ouvrier',
    'CREATE INDEX idx_presence_ouvrier ON presence (ouvrier_id, debut)',
  );
  late final Index idxLivraisonClient = Index(
    'idx_livraison_client',
    'CREATE INDEX idx_livraison_client ON livraison (client_id, date)',
  );
  late final Index idxLivraisonLigneL = Index(
    'idx_livraison_ligne_l',
    'CREATE INDEX idx_livraison_ligne_l ON livraison_ligne (livraison_id)',
  );
  late final Index idxLivraisonLigneP = Index(
    'idx_livraison_ligne_p',
    'CREATE INDEX idx_livraison_ligne_p ON livraison_ligne (piece_id)',
  );
  late final Index idxPaiementClient = Index(
    'idx_paiement_client',
    'CREATE INDEX idx_paiement_client ON paiement (client_id, date)',
  );
  late final Index idxHistoriquePiece = Index(
    'idx_historique_piece',
    'CREATE INDEX idx_historique_piece ON historique (piece_id, horodatage)',
  );
  late final Index idxHistoriqueEntite = Index(
    'idx_historique_entite',
    'CREATE INDEX idx_historique_entite ON historique (entite, entite_id)',
  );
  late final Index idxHistoriqueUtilisateur = Index(
    'idx_historique_utilisateur',
    'CREATE INDEX idx_historique_utilisateur ON historique (utilisateur_id)',
  );
  late final Index idxHistoriqueRev = Index(
    'idx_historique_rev',
    'CREATE INDEX idx_historique_rev ON historique (rev)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    roles,
    utilisateurs,
    utilisateurRoles,
    machines,
    utilisateurMachines,
    clients,
    clientContacts,
    matieres,
    etapes,
    motifs,
    niveauxPriorite,
    parametres,
    preferencesUtilisateur,
    appareils,
    sequences,
    methodesTarification,
    articlesClient,
    plans,
    commandes,
    pieces,
    lots,
    operations,
    affectations,
    pointages,
    controles,
    mesures,
    achats,
    sousTraitances,
    fichesImprimees,
    commentaires,
    presences,
    tarifications,
    livraisons,
    livraisonLignes,
    factures,
    paiements,
    retoursClient,
    historiques,
    syncFileAttente,
    syncEtat,
    idxRoleRev,
    idxUtilisateurRev,
    idxUtilisateurNom,
    idxUtilisateurRoleU,
    idxUtilisateurRoleRev,
    idxMachineRev,
    idxUtilisateurMachineRev,
    idxClientSociete,
    idxClientRev,
    idxClientContactClient,
    idxMotifType,
    idxArticleClient,
    idxPlanArticle,
    idxPlanPiece,
    idxCommandeClient,
    idxCommandeDelai,
    idxCommandeDate,
    idxCommandeRev,
    idxPieceEtape,
    idxPieceCommande,
    idxPieceDesignation,
    idxPieceStatut,
    idxPieceRev,
    idxLotPiece,
    idxLotEtape,
    idxOperationPiece,
    idxAffectationMachine,
    idxAffectationOuvrier,
    idxAffectationOperation,
    idxAffectationRev,
    idxPointageAffectation,
    idxPointageOuvrier,
    idxPointageRev,
    idxControlePiece,
    idxAchatPiece,
    idxFicheStatut,
    idxPresenceOuvrier,
    idxLivraisonClient,
    idxLivraisonLigneL,
    idxLivraisonLigneP,
    idxPaiementClient,
    idxHistoriquePiece,
    idxHistoriqueEntite,
    idxHistoriqueUtilisateur,
    idxHistoriqueRev,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}
