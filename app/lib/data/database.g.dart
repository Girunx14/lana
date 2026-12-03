// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CuentasTable extends Cuentas with TableInfo<$CuentasTable, Cuenta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CuentasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoCuenta, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoCuenta>($CuentasTable.$convertertipo);
  static const VerificationMeta _saldoInicialMeta = const VerificationMeta(
    'saldoInicial',
  );
  @override
  late final GeneratedColumn<int> saldoInicial = GeneratedColumn<int>(
    'saldo_inicial',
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
    deletedAt,
    nombre,
    tipo,
    saldoInicial,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cuentas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cuenta> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('saldo_inicial')) {
      context.handle(
        _saldoInicialMeta,
        saldoInicial.isAcceptableOrUnknown(
          data['saldo_inicial']!,
          _saldoInicialMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cuenta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cuenta(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: $CuentasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      saldoInicial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo_inicial'],
      )!,
    );
  }

  @override
  $CuentasTable createAlias(String alias) {
    return $CuentasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoCuenta, String, String> $convertertipo =
      const EnumNameConverter<TipoCuenta>(TipoCuenta.values);
}

class Cuenta extends DataClass implements Insertable<Cuenta> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String nombre;
  final TipoCuenta tipo;
  final int saldoInicial;
  const Cuenta({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.nombre,
    required this.tipo,
    required this.saldoInicial,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['nombre'] = Variable<String>(nombre);
    {
      map['tipo'] = Variable<String>($CuentasTable.$convertertipo.toSql(tipo));
    }
    map['saldo_inicial'] = Variable<int>(saldoInicial);
    return map;
  }

  CuentasCompanion toCompanion(bool nullToAbsent) {
    return CuentasCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      nombre: Value(nombre),
      tipo: Value(tipo),
      saldoInicial: Value(saldoInicial),
    );
  }

  factory Cuenta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cuenta(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: $CuentasTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      saldoInicial: serializer.fromJson<int>(json['saldoInicial']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(
        $CuentasTable.$convertertipo.toJson(tipo),
      ),
      'saldoInicial': serializer.toJson<int>(saldoInicial),
    };
  }

  Cuenta copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? nombre,
    TipoCuenta? tipo,
    int? saldoInicial,
  }) => Cuenta(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    saldoInicial: saldoInicial ?? this.saldoInicial,
  );
  Cuenta copyWithCompanion(CuentasCompanion data) {
    return Cuenta(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      saldoInicial: data.saldoInicial.present
          ? data.saldoInicial.value
          : this.saldoInicial,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cuenta(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('saldoInicial: $saldoInicial')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    nombre,
    tipo,
    saldoInicial,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cuenta &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.saldoInicial == this.saldoInicial);
}

class CuentasCompanion extends UpdateCompanion<Cuenta> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> nombre;
  final Value<TipoCuenta> tipo;
  final Value<int> saldoInicial;
  final Value<int> rowid;
  const CuentasCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CuentasCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String nombre,
    required TipoCuenta tipo,
    this.saldoInicial = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre),
       tipo = Value(tipo);
  static Insertable<Cuenta> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<int>? saldoInicial,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (saldoInicial != null) 'saldo_inicial': saldoInicial,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CuentasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? nombre,
    Value<TipoCuenta>? tipo,
    Value<int>? saldoInicial,
    Value<int>? rowid,
  }) {
    return CuentasCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      saldoInicial: saldoInicial ?? this.saldoInicial,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $CuentasTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (saldoInicial.present) {
      map['saldo_inicial'] = Variable<int>(saldoInicial.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuentasCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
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
    deletedAt,
    nombre,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String nombre;
  final int orden;
  const Categoria({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.nombre,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['nombre'] = Variable<String>(nombre);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      nombre: Value(nombre),
      orden: Value(orden),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      nombre: serializer.fromJson<String>(json['nombre']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'nombre': serializer.toJson<String>(nombre),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Categoria copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? nombre,
    int? orden,
  }) => Categoria(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    nombre: nombre ?? this.nombre,
    orden: orden ?? this.orden,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, deletedAt, nombre, orden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.nombre == this.nombre &&
          other.orden == this.orden);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> nombre;
  final Value<int> orden;
  final Value<int> rowid;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.nombre = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String nombre,
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Categoria> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? nombre,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (nombre != null) 'nombre': nombre,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? nombre,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      nombre: nombre ?? this.nombre,
      orden: orden ?? this.orden,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeudasTable extends Deudas with TableInfo<$DeudasTable, Deuda> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeudasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoInicialMeta = const VerificationMeta(
    'saldoInicial',
  );
  @override
  late final GeneratedColumn<int> saldoInicial = GeneratedColumn<int>(
    'saldo_inicial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tasaAnualBpMeta = const VerificationMeta(
    'tasaAnualBp',
  );
  @override
  late final GeneratedColumn<int> tasaAnualBp = GeneratedColumn<int>(
    'tasa_anual_bp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pagoMinimoMeta = const VerificationMeta(
    'pagoMinimo',
  );
  @override
  late final GeneratedColumn<int> pagoMinimo = GeneratedColumn<int>(
    'pago_minimo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _diaLimiteMeta = const VerificationMeta(
    'diaLimite',
  );
  @override
  late final GeneratedColumn<int> diaLimite = GeneratedColumn<int>(
    'dia_limite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaCorteMeta = const VerificationMeta(
    'diaCorte',
  );
  @override
  late final GeneratedColumn<int> diaCorte = GeneratedColumn<int>(
    'dia_corte',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  @override
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _prioridadMeta = const VerificationMeta(
    'prioridad',
  );
  @override
  late final GeneratedColumn<int> prioridad = GeneratedColumn<int>(
    'prioridad',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    nombre,
    saldoInicial,
    tasaAnualBp,
    pagoMinimo,
    diaLimite,
    diaCorte,
    cuentaId,
    prioridad,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deudas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deuda> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('saldo_inicial')) {
      context.handle(
        _saldoInicialMeta,
        saldoInicial.isAcceptableOrUnknown(
          data['saldo_inicial']!,
          _saldoInicialMeta,
        ),
      );
    }
    if (data.containsKey('tasa_anual_bp')) {
      context.handle(
        _tasaAnualBpMeta,
        tasaAnualBp.isAcceptableOrUnknown(
          data['tasa_anual_bp']!,
          _tasaAnualBpMeta,
        ),
      );
    }
    if (data.containsKey('pago_minimo')) {
      context.handle(
        _pagoMinimoMeta,
        pagoMinimo.isAcceptableOrUnknown(data['pago_minimo']!, _pagoMinimoMeta),
      );
    }
    if (data.containsKey('dia_limite')) {
      context.handle(
        _diaLimiteMeta,
        diaLimite.isAcceptableOrUnknown(data['dia_limite']!, _diaLimiteMeta),
      );
    } else if (isInserting) {
      context.missing(_diaLimiteMeta);
    }
    if (data.containsKey('dia_corte')) {
      context.handle(
        _diaCorteMeta,
        diaCorte.isAcceptableOrUnknown(data['dia_corte']!, _diaCorteMeta),
      );
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    }
    if (data.containsKey('prioridad')) {
      context.handle(
        _prioridadMeta,
        prioridad.isAcceptableOrUnknown(data['prioridad']!, _prioridadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deuda map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deuda(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      saldoInicial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo_inicial'],
      )!,
      tasaAnualBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tasa_anual_bp'],
      )!,
      pagoMinimo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pago_minimo'],
      )!,
      diaLimite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_limite'],
      )!,
      diaCorte: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_corte'],
      ),
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      ),
      prioridad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prioridad'],
      ),
    );
  }

  @override
  $DeudasTable createAlias(String alias) {
    return $DeudasTable(attachedDatabase, alias);
  }
}

class Deuda extends DataClass implements Insertable<Deuda> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String nombre;
  final int saldoInicial;
  final int tasaAnualBp;
  final int pagoMinimo;
  final int diaLimite;
  final int? diaCorte;
  final String? cuentaId;
  final int? prioridad;
  const Deuda({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.nombre,
    required this.saldoInicial,
    required this.tasaAnualBp,
    required this.pagoMinimo,
    required this.diaLimite,
    this.diaCorte,
    this.cuentaId,
    this.prioridad,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['nombre'] = Variable<String>(nombre);
    map['saldo_inicial'] = Variable<int>(saldoInicial);
    map['tasa_anual_bp'] = Variable<int>(tasaAnualBp);
    map['pago_minimo'] = Variable<int>(pagoMinimo);
    map['dia_limite'] = Variable<int>(diaLimite);
    if (!nullToAbsent || diaCorte != null) {
      map['dia_corte'] = Variable<int>(diaCorte);
    }
    if (!nullToAbsent || cuentaId != null) {
      map['cuenta_id'] = Variable<String>(cuentaId);
    }
    if (!nullToAbsent || prioridad != null) {
      map['prioridad'] = Variable<int>(prioridad);
    }
    return map;
  }

  DeudasCompanion toCompanion(bool nullToAbsent) {
    return DeudasCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      nombre: Value(nombre),
      saldoInicial: Value(saldoInicial),
      tasaAnualBp: Value(tasaAnualBp),
      pagoMinimo: Value(pagoMinimo),
      diaLimite: Value(diaLimite),
      diaCorte: diaCorte == null && nullToAbsent
          ? const Value.absent()
          : Value(diaCorte),
      cuentaId: cuentaId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaId),
      prioridad: prioridad == null && nullToAbsent
          ? const Value.absent()
          : Value(prioridad),
    );
  }

  factory Deuda.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deuda(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      nombre: serializer.fromJson<String>(json['nombre']),
      saldoInicial: serializer.fromJson<int>(json['saldoInicial']),
      tasaAnualBp: serializer.fromJson<int>(json['tasaAnualBp']),
      pagoMinimo: serializer.fromJson<int>(json['pagoMinimo']),
      diaLimite: serializer.fromJson<int>(json['diaLimite']),
      diaCorte: serializer.fromJson<int?>(json['diaCorte']),
      cuentaId: serializer.fromJson<String?>(json['cuentaId']),
      prioridad: serializer.fromJson<int?>(json['prioridad']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'nombre': serializer.toJson<String>(nombre),
      'saldoInicial': serializer.toJson<int>(saldoInicial),
      'tasaAnualBp': serializer.toJson<int>(tasaAnualBp),
      'pagoMinimo': serializer.toJson<int>(pagoMinimo),
      'diaLimite': serializer.toJson<int>(diaLimite),
      'diaCorte': serializer.toJson<int?>(diaCorte),
      'cuentaId': serializer.toJson<String?>(cuentaId),
      'prioridad': serializer.toJson<int?>(prioridad),
    };
  }

  Deuda copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? nombre,
    int? saldoInicial,
    int? tasaAnualBp,
    int? pagoMinimo,
    int? diaLimite,
    Value<int?> diaCorte = const Value.absent(),
    Value<String?> cuentaId = const Value.absent(),
    Value<int?> prioridad = const Value.absent(),
  }) => Deuda(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    nombre: nombre ?? this.nombre,
    saldoInicial: saldoInicial ?? this.saldoInicial,
    tasaAnualBp: tasaAnualBp ?? this.tasaAnualBp,
    pagoMinimo: pagoMinimo ?? this.pagoMinimo,
    diaLimite: diaLimite ?? this.diaLimite,
    diaCorte: diaCorte.present ? diaCorte.value : this.diaCorte,
    cuentaId: cuentaId.present ? cuentaId.value : this.cuentaId,
    prioridad: prioridad.present ? prioridad.value : this.prioridad,
  );
  Deuda copyWithCompanion(DeudasCompanion data) {
    return Deuda(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      saldoInicial: data.saldoInicial.present
          ? data.saldoInicial.value
          : this.saldoInicial,
      tasaAnualBp: data.tasaAnualBp.present
          ? data.tasaAnualBp.value
          : this.tasaAnualBp,
      pagoMinimo: data.pagoMinimo.present
          ? data.pagoMinimo.value
          : this.pagoMinimo,
      diaLimite: data.diaLimite.present ? data.diaLimite.value : this.diaLimite,
      diaCorte: data.diaCorte.present ? data.diaCorte.value : this.diaCorte,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      prioridad: data.prioridad.present ? data.prioridad.value : this.prioridad,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deuda(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('tasaAnualBp: $tasaAnualBp, ')
          ..write('pagoMinimo: $pagoMinimo, ')
          ..write('diaLimite: $diaLimite, ')
          ..write('diaCorte: $diaCorte, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('prioridad: $prioridad')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    nombre,
    saldoInicial,
    tasaAnualBp,
    pagoMinimo,
    diaLimite,
    diaCorte,
    cuentaId,
    prioridad,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deuda &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.nombre == this.nombre &&
          other.saldoInicial == this.saldoInicial &&
          other.tasaAnualBp == this.tasaAnualBp &&
          other.pagoMinimo == this.pagoMinimo &&
          other.diaLimite == this.diaLimite &&
          other.diaCorte == this.diaCorte &&
          other.cuentaId == this.cuentaId &&
          other.prioridad == this.prioridad);
}

class DeudasCompanion extends UpdateCompanion<Deuda> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> nombre;
  final Value<int> saldoInicial;
  final Value<int> tasaAnualBp;
  final Value<int> pagoMinimo;
  final Value<int> diaLimite;
  final Value<int?> diaCorte;
  final Value<String?> cuentaId;
  final Value<int?> prioridad;
  final Value<int> rowid;
  const DeudasCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.nombre = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.tasaAnualBp = const Value.absent(),
    this.pagoMinimo = const Value.absent(),
    this.diaLimite = const Value.absent(),
    this.diaCorte = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.prioridad = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeudasCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String nombre,
    this.saldoInicial = const Value.absent(),
    this.tasaAnualBp = const Value.absent(),
    this.pagoMinimo = const Value.absent(),
    required int diaLimite,
    this.diaCorte = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.prioridad = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre),
       diaLimite = Value(diaLimite);
  static Insertable<Deuda> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? nombre,
    Expression<int>? saldoInicial,
    Expression<int>? tasaAnualBp,
    Expression<int>? pagoMinimo,
    Expression<int>? diaLimite,
    Expression<int>? diaCorte,
    Expression<String>? cuentaId,
    Expression<int>? prioridad,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (nombre != null) 'nombre': nombre,
      if (saldoInicial != null) 'saldo_inicial': saldoInicial,
      if (tasaAnualBp != null) 'tasa_anual_bp': tasaAnualBp,
      if (pagoMinimo != null) 'pago_minimo': pagoMinimo,
      if (diaLimite != null) 'dia_limite': diaLimite,
      if (diaCorte != null) 'dia_corte': diaCorte,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (prioridad != null) 'prioridad': prioridad,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeudasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? nombre,
    Value<int>? saldoInicial,
    Value<int>? tasaAnualBp,
    Value<int>? pagoMinimo,
    Value<int>? diaLimite,
    Value<int?>? diaCorte,
    Value<String?>? cuentaId,
    Value<int?>? prioridad,
    Value<int>? rowid,
  }) {
    return DeudasCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      nombre: nombre ?? this.nombre,
      saldoInicial: saldoInicial ?? this.saldoInicial,
      tasaAnualBp: tasaAnualBp ?? this.tasaAnualBp,
      pagoMinimo: pagoMinimo ?? this.pagoMinimo,
      diaLimite: diaLimite ?? this.diaLimite,
      diaCorte: diaCorte ?? this.diaCorte,
      cuentaId: cuentaId ?? this.cuentaId,
      prioridad: prioridad ?? this.prioridad,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (saldoInicial.present) {
      map['saldo_inicial'] = Variable<int>(saldoInicial.value);
    }
    if (tasaAnualBp.present) {
      map['tasa_anual_bp'] = Variable<int>(tasaAnualBp.value);
    }
    if (pagoMinimo.present) {
      map['pago_minimo'] = Variable<int>(pagoMinimo.value);
    }
    if (diaLimite.present) {
      map['dia_limite'] = Variable<int>(diaLimite.value);
    }
    if (diaCorte.present) {
      map['dia_corte'] = Variable<int>(diaCorte.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (prioridad.present) {
      map['prioridad'] = Variable<int>(prioridad.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeudasCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('tasaAnualBp: $tasaAnualBp, ')
          ..write('pagoMinimo: $pagoMinimo, ')
          ..write('diaLimite: $diaLimite, ')
          ..write('diaCorte: $diaCorte, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('prioridad: $prioridad, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GastosFijosTable extends GastosFijos
    with TableInfo<$GastosFijosTable, GastoFijo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GastosFijosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () => ComparableExpr(monto).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaPagoMeta = const VerificationMeta(
    'diaPago',
  );
  @override
  late final GeneratedColumn<int> diaPago = GeneratedColumn<int>(
    'dia_pago',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    nombre,
    monto,
    diaPago,
    categoriaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gastos_fijos';
  @override
  VerificationContext validateIntegrity(
    Insertable<GastoFijo> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('dia_pago')) {
      context.handle(
        _diaPagoMeta,
        diaPago.isAcceptableOrUnknown(data['dia_pago']!, _diaPagoMeta),
      );
    } else if (isInserting) {
      context.missing(_diaPagoMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GastoFijo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GastoFijo(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto'],
      )!,
      diaPago: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_pago'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      ),
    );
  }

  @override
  $GastosFijosTable createAlias(String alias) {
    return $GastosFijosTable(attachedDatabase, alias);
  }
}

class GastoFijo extends DataClass implements Insertable<GastoFijo> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String nombre;
  final int monto;
  final int diaPago;
  final String? categoriaId;
  const GastoFijo({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.nombre,
    required this.monto,
    required this.diaPago,
    this.categoriaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['nombre'] = Variable<String>(nombre);
    map['monto'] = Variable<int>(monto);
    map['dia_pago'] = Variable<int>(diaPago);
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<String>(categoriaId);
    }
    return map;
  }

  GastosFijosCompanion toCompanion(bool nullToAbsent) {
    return GastosFijosCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      nombre: Value(nombre),
      monto: Value(monto),
      diaPago: Value(diaPago),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
    );
  }

  factory GastoFijo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GastoFijo(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      nombre: serializer.fromJson<String>(json['nombre']),
      monto: serializer.fromJson<int>(json['monto']),
      diaPago: serializer.fromJson<int>(json['diaPago']),
      categoriaId: serializer.fromJson<String?>(json['categoriaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'nombre': serializer.toJson<String>(nombre),
      'monto': serializer.toJson<int>(monto),
      'diaPago': serializer.toJson<int>(diaPago),
      'categoriaId': serializer.toJson<String?>(categoriaId),
    };
  }

  GastoFijo copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? nombre,
    int? monto,
    int? diaPago,
    Value<String?> categoriaId = const Value.absent(),
  }) => GastoFijo(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    nombre: nombre ?? this.nombre,
    monto: monto ?? this.monto,
    diaPago: diaPago ?? this.diaPago,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
  );
  GastoFijo copyWithCompanion(GastosFijosCompanion data) {
    return GastoFijo(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      monto: data.monto.present ? data.monto.value : this.monto,
      diaPago: data.diaPago.present ? data.diaPago.value : this.diaPago,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GastoFijo(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('monto: $monto, ')
          ..write('diaPago: $diaPago, ')
          ..write('categoriaId: $categoriaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    nombre,
    monto,
    diaPago,
    categoriaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GastoFijo &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.nombre == this.nombre &&
          other.monto == this.monto &&
          other.diaPago == this.diaPago &&
          other.categoriaId == this.categoriaId);
}

class GastosFijosCompanion extends UpdateCompanion<GastoFijo> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> nombre;
  final Value<int> monto;
  final Value<int> diaPago;
  final Value<String?> categoriaId;
  final Value<int> rowid;
  const GastosFijosCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.nombre = const Value.absent(),
    this.monto = const Value.absent(),
    this.diaPago = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GastosFijosCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String nombre,
    required int monto,
    required int diaPago,
    this.categoriaId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre),
       monto = Value(monto),
       diaPago = Value(diaPago);
  static Insertable<GastoFijo> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? nombre,
    Expression<int>? monto,
    Expression<int>? diaPago,
    Expression<String>? categoriaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (nombre != null) 'nombre': nombre,
      if (monto != null) 'monto': monto,
      if (diaPago != null) 'dia_pago': diaPago,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GastosFijosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? nombre,
    Value<int>? monto,
    Value<int>? diaPago,
    Value<String?>? categoriaId,
    Value<int>? rowid,
  }) {
    return GastosFijosCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      nombre: nombre ?? this.nombre,
      monto: monto ?? this.monto,
      diaPago: diaPago ?? this.diaPago,
      categoriaId: categoriaId ?? this.categoriaId,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>(monto.value);
    }
    if (diaPago.present) {
      map['dia_pago'] = Variable<int>(diaPago.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GastosFijosCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('monto: $monto, ')
          ..write('diaPago: $diaPago, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FuentesIngresoTable extends FuentesIngreso
    with TableInfo<$FuentesIngresoTable, FuenteIngreso> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuentesIngresoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoEstimadoMeta = const VerificationMeta(
    'montoEstimado',
  );
  @override
  late final GeneratedColumn<int> montoEstimado = GeneratedColumn<int>(
    'monto_estimado',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<FrecuenciaIngreso, String>
  frecuencia = GeneratedColumn<String>(
    'frecuencia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<FrecuenciaIngreso>($FuentesIngresoTable.$converterfrecuencia);
  static const VerificationMeta _diaPagoMeta = const VerificationMeta(
    'diaPago',
  );
  @override
  late final GeneratedColumn<int> diaPago = GeneratedColumn<int>(
    'dia_pago',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proximaFechaMeta = const VerificationMeta(
    'proximaFecha',
  );
  @override
  late final GeneratedColumn<DateTime> proximaFecha = GeneratedColumn<DateTime>(
    'proxima_fecha',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  @override
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    nombre,
    montoEstimado,
    frecuencia,
    diaPago,
    proximaFecha,
    cuentaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuentes_ingreso';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuenteIngreso> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('monto_estimado')) {
      context.handle(
        _montoEstimadoMeta,
        montoEstimado.isAcceptableOrUnknown(
          data['monto_estimado']!,
          _montoEstimadoMeta,
        ),
      );
    }
    if (data.containsKey('dia_pago')) {
      context.handle(
        _diaPagoMeta,
        diaPago.isAcceptableOrUnknown(data['dia_pago']!, _diaPagoMeta),
      );
    }
    if (data.containsKey('proxima_fecha')) {
      context.handle(
        _proximaFechaMeta,
        proximaFecha.isAcceptableOrUnknown(
          data['proxima_fecha']!,
          _proximaFechaMeta,
        ),
      );
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FuenteIngreso map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuenteIngreso(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      montoEstimado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto_estimado'],
      )!,
      frecuencia: $FuentesIngresoTable.$converterfrecuencia.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}frecuencia'],
        )!,
      ),
      diaPago: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_pago'],
      ),
      proximaFecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}proxima_fecha'],
      ),
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      ),
    );
  }

  @override
  $FuentesIngresoTable createAlias(String alias) {
    return $FuentesIngresoTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FrecuenciaIngreso, String, String>
  $converterfrecuencia = const EnumNameConverter<FrecuenciaIngreso>(
    FrecuenciaIngreso.values,
  );
}

class FuenteIngreso extends DataClass implements Insertable<FuenteIngreso> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String nombre;
  final int montoEstimado;
  final FrecuenciaIngreso frecuencia;
  final int? diaPago;
  final DateTime? proximaFecha;
  final String? cuentaId;
  const FuenteIngreso({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.nombre,
    required this.montoEstimado,
    required this.frecuencia,
    this.diaPago,
    this.proximaFecha,
    this.cuentaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['nombre'] = Variable<String>(nombre);
    map['monto_estimado'] = Variable<int>(montoEstimado);
    {
      map['frecuencia'] = Variable<String>(
        $FuentesIngresoTable.$converterfrecuencia.toSql(frecuencia),
      );
    }
    if (!nullToAbsent || diaPago != null) {
      map['dia_pago'] = Variable<int>(diaPago);
    }
    if (!nullToAbsent || proximaFecha != null) {
      map['proxima_fecha'] = Variable<DateTime>(proximaFecha);
    }
    if (!nullToAbsent || cuentaId != null) {
      map['cuenta_id'] = Variable<String>(cuentaId);
    }
    return map;
  }

  FuentesIngresoCompanion toCompanion(bool nullToAbsent) {
    return FuentesIngresoCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      nombre: Value(nombre),
      montoEstimado: Value(montoEstimado),
      frecuencia: Value(frecuencia),
      diaPago: diaPago == null && nullToAbsent
          ? const Value.absent()
          : Value(diaPago),
      proximaFecha: proximaFecha == null && nullToAbsent
          ? const Value.absent()
          : Value(proximaFecha),
      cuentaId: cuentaId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaId),
    );
  }

  factory FuenteIngreso.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuenteIngreso(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      nombre: serializer.fromJson<String>(json['nombre']),
      montoEstimado: serializer.fromJson<int>(json['montoEstimado']),
      frecuencia: $FuentesIngresoTable.$converterfrecuencia.fromJson(
        serializer.fromJson<String>(json['frecuencia']),
      ),
      diaPago: serializer.fromJson<int?>(json['diaPago']),
      proximaFecha: serializer.fromJson<DateTime?>(json['proximaFecha']),
      cuentaId: serializer.fromJson<String?>(json['cuentaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'nombre': serializer.toJson<String>(nombre),
      'montoEstimado': serializer.toJson<int>(montoEstimado),
      'frecuencia': serializer.toJson<String>(
        $FuentesIngresoTable.$converterfrecuencia.toJson(frecuencia),
      ),
      'diaPago': serializer.toJson<int?>(diaPago),
      'proximaFecha': serializer.toJson<DateTime?>(proximaFecha),
      'cuentaId': serializer.toJson<String?>(cuentaId),
    };
  }

  FuenteIngreso copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? nombre,
    int? montoEstimado,
    FrecuenciaIngreso? frecuencia,
    Value<int?> diaPago = const Value.absent(),
    Value<DateTime?> proximaFecha = const Value.absent(),
    Value<String?> cuentaId = const Value.absent(),
  }) => FuenteIngreso(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    nombre: nombre ?? this.nombre,
    montoEstimado: montoEstimado ?? this.montoEstimado,
    frecuencia: frecuencia ?? this.frecuencia,
    diaPago: diaPago.present ? diaPago.value : this.diaPago,
    proximaFecha: proximaFecha.present ? proximaFecha.value : this.proximaFecha,
    cuentaId: cuentaId.present ? cuentaId.value : this.cuentaId,
  );
  FuenteIngreso copyWithCompanion(FuentesIngresoCompanion data) {
    return FuenteIngreso(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      montoEstimado: data.montoEstimado.present
          ? data.montoEstimado.value
          : this.montoEstimado,
      frecuencia: data.frecuencia.present
          ? data.frecuencia.value
          : this.frecuencia,
      diaPago: data.diaPago.present ? data.diaPago.value : this.diaPago,
      proximaFecha: data.proximaFecha.present
          ? data.proximaFecha.value
          : this.proximaFecha,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuenteIngreso(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('montoEstimado: $montoEstimado, ')
          ..write('frecuencia: $frecuencia, ')
          ..write('diaPago: $diaPago, ')
          ..write('proximaFecha: $proximaFecha, ')
          ..write('cuentaId: $cuentaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    nombre,
    montoEstimado,
    frecuencia,
    diaPago,
    proximaFecha,
    cuentaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuenteIngreso &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.nombre == this.nombre &&
          other.montoEstimado == this.montoEstimado &&
          other.frecuencia == this.frecuencia &&
          other.diaPago == this.diaPago &&
          other.proximaFecha == this.proximaFecha &&
          other.cuentaId == this.cuentaId);
}

class FuentesIngresoCompanion extends UpdateCompanion<FuenteIngreso> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> nombre;
  final Value<int> montoEstimado;
  final Value<FrecuenciaIngreso> frecuencia;
  final Value<int?> diaPago;
  final Value<DateTime?> proximaFecha;
  final Value<String?> cuentaId;
  final Value<int> rowid;
  const FuentesIngresoCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.nombre = const Value.absent(),
    this.montoEstimado = const Value.absent(),
    this.frecuencia = const Value.absent(),
    this.diaPago = const Value.absent(),
    this.proximaFecha = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FuentesIngresoCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String nombre,
    this.montoEstimado = const Value.absent(),
    required FrecuenciaIngreso frecuencia,
    this.diaPago = const Value.absent(),
    this.proximaFecha = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre),
       frecuencia = Value(frecuencia);
  static Insertable<FuenteIngreso> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? nombre,
    Expression<int>? montoEstimado,
    Expression<String>? frecuencia,
    Expression<int>? diaPago,
    Expression<DateTime>? proximaFecha,
    Expression<String>? cuentaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (nombre != null) 'nombre': nombre,
      if (montoEstimado != null) 'monto_estimado': montoEstimado,
      if (frecuencia != null) 'frecuencia': frecuencia,
      if (diaPago != null) 'dia_pago': diaPago,
      if (proximaFecha != null) 'proxima_fecha': proximaFecha,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FuentesIngresoCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? nombre,
    Value<int>? montoEstimado,
    Value<FrecuenciaIngreso>? frecuencia,
    Value<int?>? diaPago,
    Value<DateTime?>? proximaFecha,
    Value<String?>? cuentaId,
    Value<int>? rowid,
  }) {
    return FuentesIngresoCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      nombre: nombre ?? this.nombre,
      montoEstimado: montoEstimado ?? this.montoEstimado,
      frecuencia: frecuencia ?? this.frecuencia,
      diaPago: diaPago ?? this.diaPago,
      proximaFecha: proximaFecha ?? this.proximaFecha,
      cuentaId: cuentaId ?? this.cuentaId,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (montoEstimado.present) {
      map['monto_estimado'] = Variable<int>(montoEstimado.value);
    }
    if (frecuencia.present) {
      map['frecuencia'] = Variable<String>(
        $FuentesIngresoTable.$converterfrecuencia.toSql(frecuencia.value),
      );
    }
    if (diaPago.present) {
      map['dia_pago'] = Variable<int>(diaPago.value);
    }
    if (proximaFecha.present) {
      map['proxima_fecha'] = Variable<DateTime>(proximaFecha.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuentesIngresoCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('nombre: $nombre, ')
          ..write('montoEstimado: $montoEstimado, ')
          ..write('frecuencia: $frecuencia, ')
          ..write('diaPago: $diaPago, ')
          ..write('proximaFecha: $proximaFecha, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IngresosRecibidosTable extends IngresosRecibidos
    with TableInfo<$IngresosRecibidosTable, IngresoRecibido> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IngresosRecibidosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () => ComparableExpr(monto).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  @override
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _fuenteIdMeta = const VerificationMeta(
    'fuenteId',
  );
  @override
  late final GeneratedColumn<String> fuenteId = GeneratedColumn<String>(
    'fuente_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fuentes_ingreso (id)',
    ),
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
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
    deletedAt,
    monto,
    fecha,
    cuentaId,
    fuenteId,
    nota,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ingresos_recibidos';
  @override
  VerificationContext validateIntegrity(
    Insertable<IngresoRecibido> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cuentaIdMeta);
    }
    if (data.containsKey('fuente_id')) {
      context.handle(
        _fuenteIdMeta,
        fuenteId.isAcceptableOrUnknown(data['fuente_id']!, _fuenteIdMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IngresoRecibido map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IngresoRecibido(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      )!,
      fuenteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuente_id'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
    );
  }

  @override
  $IngresosRecibidosTable createAlias(String alias) {
    return $IngresosRecibidosTable(attachedDatabase, alias);
  }
}

class IngresoRecibido extends DataClass implements Insertable<IngresoRecibido> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int monto;
  final DateTime fecha;
  final String cuentaId;
  final String? fuenteId;
  final String? nota;
  const IngresoRecibido({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.monto,
    required this.fecha,
    required this.cuentaId,
    this.fuenteId,
    this.nota,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['monto'] = Variable<int>(monto);
    map['fecha'] = Variable<DateTime>(fecha);
    map['cuenta_id'] = Variable<String>(cuentaId);
    if (!nullToAbsent || fuenteId != null) {
      map['fuente_id'] = Variable<String>(fuenteId);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    return map;
  }

  IngresosRecibidosCompanion toCompanion(bool nullToAbsent) {
    return IngresosRecibidosCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      monto: Value(monto),
      fecha: Value(fecha),
      cuentaId: Value(cuentaId),
      fuenteId: fuenteId == null && nullToAbsent
          ? const Value.absent()
          : Value(fuenteId),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
    );
  }

  factory IngresoRecibido.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IngresoRecibido(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      monto: serializer.fromJson<int>(json['monto']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      cuentaId: serializer.fromJson<String>(json['cuentaId']),
      fuenteId: serializer.fromJson<String?>(json['fuenteId']),
      nota: serializer.fromJson<String?>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'monto': serializer.toJson<int>(monto),
      'fecha': serializer.toJson<DateTime>(fecha),
      'cuentaId': serializer.toJson<String>(cuentaId),
      'fuenteId': serializer.toJson<String?>(fuenteId),
      'nota': serializer.toJson<String?>(nota),
    };
  }

  IngresoRecibido copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? monto,
    DateTime? fecha,
    String? cuentaId,
    Value<String?> fuenteId = const Value.absent(),
    Value<String?> nota = const Value.absent(),
  }) => IngresoRecibido(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    monto: monto ?? this.monto,
    fecha: fecha ?? this.fecha,
    cuentaId: cuentaId ?? this.cuentaId,
    fuenteId: fuenteId.present ? fuenteId.value : this.fuenteId,
    nota: nota.present ? nota.value : this.nota,
  );
  IngresoRecibido copyWithCompanion(IngresosRecibidosCompanion data) {
    return IngresoRecibido(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      monto: data.monto.present ? data.monto.value : this.monto,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      fuenteId: data.fuenteId.present ? data.fuenteId.value : this.fuenteId,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IngresoRecibido(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('fuenteId: $fuenteId, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    monto,
    fecha,
    cuentaId,
    fuenteId,
    nota,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IngresoRecibido &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.monto == this.monto &&
          other.fecha == this.fecha &&
          other.cuentaId == this.cuentaId &&
          other.fuenteId == this.fuenteId &&
          other.nota == this.nota);
}

class IngresosRecibidosCompanion extends UpdateCompanion<IngresoRecibido> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> monto;
  final Value<DateTime> fecha;
  final Value<String> cuentaId;
  final Value<String?> fuenteId;
  final Value<String?> nota;
  final Value<int> rowid;
  const IngresosRecibidosCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.fuenteId = const Value.absent(),
    this.nota = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IngresosRecibidosCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int monto,
    required DateTime fecha,
    required String cuentaId,
    this.fuenteId = const Value.absent(),
    this.nota = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : monto = Value(monto),
       fecha = Value(fecha),
       cuentaId = Value(cuentaId);
  static Insertable<IngresoRecibido> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? monto,
    Expression<DateTime>? fecha,
    Expression<String>? cuentaId,
    Expression<String>? fuenteId,
    Expression<String>? nota,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (monto != null) 'monto': monto,
      if (fecha != null) 'fecha': fecha,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (fuenteId != null) 'fuente_id': fuenteId,
      if (nota != null) 'nota': nota,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IngresosRecibidosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? monto,
    Value<DateTime>? fecha,
    Value<String>? cuentaId,
    Value<String?>? fuenteId,
    Value<String?>? nota,
    Value<int>? rowid,
  }) {
    return IngresosRecibidosCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      cuentaId: cuentaId ?? this.cuentaId,
      fuenteId: fuenteId ?? this.fuenteId,
      nota: nota ?? this.nota,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>(monto.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (fuenteId.present) {
      map['fuente_id'] = Variable<String>(fuenteId.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IngresosRecibidosCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('fuenteId: $fuenteId, ')
          ..write('nota: $nota, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GastosTable extends Gastos with TableInfo<$GastosTable, Gasto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GastosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () => ComparableExpr(monto).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  @override
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id)',
    ),
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gastoFijoIdMeta = const VerificationMeta(
    'gastoFijoId',
  );
  @override
  late final GeneratedColumn<String> gastoFijoId = GeneratedColumn<String>(
    'gasto_fijo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gastos_fijos (id)',
    ),
  );
  static const VerificationMeta _deudaIdMeta = const VerificationMeta(
    'deudaId',
  );
  @override
  late final GeneratedColumn<String> deudaId = GeneratedColumn<String>(
    'deuda_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deudas (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    monto,
    fecha,
    cuentaId,
    categoriaId,
    nota,
    gastoFijoId,
    deudaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gastos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Gasto> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cuentaIdMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('gasto_fijo_id')) {
      context.handle(
        _gastoFijoIdMeta,
        gastoFijoId.isAcceptableOrUnknown(
          data['gasto_fijo_id']!,
          _gastoFijoIdMeta,
        ),
      );
    }
    if (data.containsKey('deuda_id')) {
      context.handle(
        _deudaIdMeta,
        deudaId.isAcceptableOrUnknown(data['deuda_id']!, _deudaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gasto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gasto(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      gastoFijoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gasto_fijo_id'],
      ),
      deudaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deuda_id'],
      ),
    );
  }

  @override
  $GastosTable createAlias(String alias) {
    return $GastosTable(attachedDatabase, alias);
  }
}

class Gasto extends DataClass implements Insertable<Gasto> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int monto;
  final DateTime fecha;
  final String cuentaId;
  final String? categoriaId;
  final String? nota;
  final String? gastoFijoId;
  final String? deudaId;
  const Gasto({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.monto,
    required this.fecha,
    required this.cuentaId,
    this.categoriaId,
    this.nota,
    this.gastoFijoId,
    this.deudaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['monto'] = Variable<int>(monto);
    map['fecha'] = Variable<DateTime>(fecha);
    map['cuenta_id'] = Variable<String>(cuentaId);
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<String>(categoriaId);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    if (!nullToAbsent || gastoFijoId != null) {
      map['gasto_fijo_id'] = Variable<String>(gastoFijoId);
    }
    if (!nullToAbsent || deudaId != null) {
      map['deuda_id'] = Variable<String>(deudaId);
    }
    return map;
  }

  GastosCompanion toCompanion(bool nullToAbsent) {
    return GastosCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      monto: Value(monto),
      fecha: Value(fecha),
      cuentaId: Value(cuentaId),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      gastoFijoId: gastoFijoId == null && nullToAbsent
          ? const Value.absent()
          : Value(gastoFijoId),
      deudaId: deudaId == null && nullToAbsent
          ? const Value.absent()
          : Value(deudaId),
    );
  }

  factory Gasto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gasto(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      monto: serializer.fromJson<int>(json['monto']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      cuentaId: serializer.fromJson<String>(json['cuentaId']),
      categoriaId: serializer.fromJson<String?>(json['categoriaId']),
      nota: serializer.fromJson<String?>(json['nota']),
      gastoFijoId: serializer.fromJson<String?>(json['gastoFijoId']),
      deudaId: serializer.fromJson<String?>(json['deudaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'monto': serializer.toJson<int>(monto),
      'fecha': serializer.toJson<DateTime>(fecha),
      'cuentaId': serializer.toJson<String>(cuentaId),
      'categoriaId': serializer.toJson<String?>(categoriaId),
      'nota': serializer.toJson<String?>(nota),
      'gastoFijoId': serializer.toJson<String?>(gastoFijoId),
      'deudaId': serializer.toJson<String?>(deudaId),
    };
  }

  Gasto copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? monto,
    DateTime? fecha,
    String? cuentaId,
    Value<String?> categoriaId = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    Value<String?> gastoFijoId = const Value.absent(),
    Value<String?> deudaId = const Value.absent(),
  }) => Gasto(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    monto: monto ?? this.monto,
    fecha: fecha ?? this.fecha,
    cuentaId: cuentaId ?? this.cuentaId,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    nota: nota.present ? nota.value : this.nota,
    gastoFijoId: gastoFijoId.present ? gastoFijoId.value : this.gastoFijoId,
    deudaId: deudaId.present ? deudaId.value : this.deudaId,
  );
  Gasto copyWithCompanion(GastosCompanion data) {
    return Gasto(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      monto: data.monto.present ? data.monto.value : this.monto,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      nota: data.nota.present ? data.nota.value : this.nota,
      gastoFijoId: data.gastoFijoId.present
          ? data.gastoFijoId.value
          : this.gastoFijoId,
      deudaId: data.deudaId.present ? data.deudaId.value : this.deudaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gasto(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('nota: $nota, ')
          ..write('gastoFijoId: $gastoFijoId, ')
          ..write('deudaId: $deudaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    monto,
    fecha,
    cuentaId,
    categoriaId,
    nota,
    gastoFijoId,
    deudaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gasto &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.monto == this.monto &&
          other.fecha == this.fecha &&
          other.cuentaId == this.cuentaId &&
          other.categoriaId == this.categoriaId &&
          other.nota == this.nota &&
          other.gastoFijoId == this.gastoFijoId &&
          other.deudaId == this.deudaId);
}

class GastosCompanion extends UpdateCompanion<Gasto> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> monto;
  final Value<DateTime> fecha;
  final Value<String> cuentaId;
  final Value<String?> categoriaId;
  final Value<String?> nota;
  final Value<String?> gastoFijoId;
  final Value<String?> deudaId;
  final Value<int> rowid;
  const GastosCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.nota = const Value.absent(),
    this.gastoFijoId = const Value.absent(),
    this.deudaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GastosCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int monto,
    required DateTime fecha,
    required String cuentaId,
    this.categoriaId = const Value.absent(),
    this.nota = const Value.absent(),
    this.gastoFijoId = const Value.absent(),
    this.deudaId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : monto = Value(monto),
       fecha = Value(fecha),
       cuentaId = Value(cuentaId);
  static Insertable<Gasto> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? monto,
    Expression<DateTime>? fecha,
    Expression<String>? cuentaId,
    Expression<String>? categoriaId,
    Expression<String>? nota,
    Expression<String>? gastoFijoId,
    Expression<String>? deudaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (monto != null) 'monto': monto,
      if (fecha != null) 'fecha': fecha,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (nota != null) 'nota': nota,
      if (gastoFijoId != null) 'gasto_fijo_id': gastoFijoId,
      if (deudaId != null) 'deuda_id': deudaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GastosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? monto,
    Value<DateTime>? fecha,
    Value<String>? cuentaId,
    Value<String?>? categoriaId,
    Value<String?>? nota,
    Value<String?>? gastoFijoId,
    Value<String?>? deudaId,
    Value<int>? rowid,
  }) {
    return GastosCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      cuentaId: cuentaId ?? this.cuentaId,
      categoriaId: categoriaId ?? this.categoriaId,
      nota: nota ?? this.nota,
      gastoFijoId: gastoFijoId ?? this.gastoFijoId,
      deudaId: deudaId ?? this.deudaId,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>(monto.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (gastoFijoId.present) {
      map['gasto_fijo_id'] = Variable<String>(gastoFijoId.value);
    }
    if (deudaId.present) {
      map['deuda_id'] = Variable<String>(deudaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GastosCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('nota: $nota, ')
          ..write('gastoFijoId: $gastoFijoId, ')
          ..write('deudaId: $deudaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AsignacionesTable extends Asignaciones
    with TableInfo<$AsignacionesTable, Asignacion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AsignacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ingresoIdMeta = const VerificationMeta(
    'ingresoId',
  );
  @override
  late final GeneratedColumn<String> ingresoId = GeneratedColumn<String>(
    'ingreso_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingresos_recibidos (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoAsignacion, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoAsignacion>($AsignacionesTable.$convertertipo);
  static const VerificationMeta _gastoFijoIdMeta = const VerificationMeta(
    'gastoFijoId',
  );
  @override
  late final GeneratedColumn<String> gastoFijoId = GeneratedColumn<String>(
    'gasto_fijo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gastos_fijos (id)',
    ),
  );
  static const VerificationMeta _deudaIdMeta = const VerificationMeta(
    'deudaId',
  );
  @override
  late final GeneratedColumn<String> deudaId = GeneratedColumn<String>(
    'deuda_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deudas (id)',
    ),
  );
  static const VerificationMeta _vencimientoMeta = const VerificationMeta(
    'vencimiento',
  );
  @override
  late final GeneratedColumn<DateTime> vencimiento = GeneratedColumn<DateTime>(
    'vencimiento',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () => ComparableExpr(monto).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    ingresoId,
    tipo,
    gastoFijoId,
    deudaId,
    vencimiento,
    monto,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asignaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asignacion> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('ingreso_id')) {
      context.handle(
        _ingresoIdMeta,
        ingresoId.isAcceptableOrUnknown(data['ingreso_id']!, _ingresoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ingresoIdMeta);
    }
    if (data.containsKey('gasto_fijo_id')) {
      context.handle(
        _gastoFijoIdMeta,
        gastoFijoId.isAcceptableOrUnknown(
          data['gasto_fijo_id']!,
          _gastoFijoIdMeta,
        ),
      );
    }
    if (data.containsKey('deuda_id')) {
      context.handle(
        _deudaIdMeta,
        deudaId.isAcceptableOrUnknown(data['deuda_id']!, _deudaIdMeta),
      );
    }
    if (data.containsKey('vencimiento')) {
      context.handle(
        _vencimientoMeta,
        vencimiento.isAcceptableOrUnknown(
          data['vencimiento']!,
          _vencimientoMeta,
        ),
      );
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Asignacion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asignacion(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      ingresoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingreso_id'],
      )!,
      tipo: $AsignacionesTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      gastoFijoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gasto_fijo_id'],
      ),
      deudaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deuda_id'],
      ),
      vencimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vencimiento'],
      ),
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto'],
      )!,
    );
  }

  @override
  $AsignacionesTable createAlias(String alias) {
    return $AsignacionesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoAsignacion, String, String> $convertertipo =
      const EnumNameConverter<TipoAsignacion>(TipoAsignacion.values);
}

class Asignacion extends DataClass implements Insertable<Asignacion> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String ingresoId;
  final TipoAsignacion tipo;
  final String? gastoFijoId;
  final String? deudaId;
  final DateTime? vencimiento;
  final int monto;
  const Asignacion({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.ingresoId,
    required this.tipo,
    this.gastoFijoId,
    this.deudaId,
    this.vencimiento,
    required this.monto,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['ingreso_id'] = Variable<String>(ingresoId);
    {
      map['tipo'] = Variable<String>(
        $AsignacionesTable.$convertertipo.toSql(tipo),
      );
    }
    if (!nullToAbsent || gastoFijoId != null) {
      map['gasto_fijo_id'] = Variable<String>(gastoFijoId);
    }
    if (!nullToAbsent || deudaId != null) {
      map['deuda_id'] = Variable<String>(deudaId);
    }
    if (!nullToAbsent || vencimiento != null) {
      map['vencimiento'] = Variable<DateTime>(vencimiento);
    }
    map['monto'] = Variable<int>(monto);
    return map;
  }

  AsignacionesCompanion toCompanion(bool nullToAbsent) {
    return AsignacionesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      ingresoId: Value(ingresoId),
      tipo: Value(tipo),
      gastoFijoId: gastoFijoId == null && nullToAbsent
          ? const Value.absent()
          : Value(gastoFijoId),
      deudaId: deudaId == null && nullToAbsent
          ? const Value.absent()
          : Value(deudaId),
      vencimiento: vencimiento == null && nullToAbsent
          ? const Value.absent()
          : Value(vencimiento),
      monto: Value(monto),
    );
  }

  factory Asignacion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asignacion(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      ingresoId: serializer.fromJson<String>(json['ingresoId']),
      tipo: $AsignacionesTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      gastoFijoId: serializer.fromJson<String?>(json['gastoFijoId']),
      deudaId: serializer.fromJson<String?>(json['deudaId']),
      vencimiento: serializer.fromJson<DateTime?>(json['vencimiento']),
      monto: serializer.fromJson<int>(json['monto']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'ingresoId': serializer.toJson<String>(ingresoId),
      'tipo': serializer.toJson<String>(
        $AsignacionesTable.$convertertipo.toJson(tipo),
      ),
      'gastoFijoId': serializer.toJson<String?>(gastoFijoId),
      'deudaId': serializer.toJson<String?>(deudaId),
      'vencimiento': serializer.toJson<DateTime?>(vencimiento),
      'monto': serializer.toJson<int>(monto),
    };
  }

  Asignacion copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? ingresoId,
    TipoAsignacion? tipo,
    Value<String?> gastoFijoId = const Value.absent(),
    Value<String?> deudaId = const Value.absent(),
    Value<DateTime?> vencimiento = const Value.absent(),
    int? monto,
  }) => Asignacion(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    ingresoId: ingresoId ?? this.ingresoId,
    tipo: tipo ?? this.tipo,
    gastoFijoId: gastoFijoId.present ? gastoFijoId.value : this.gastoFijoId,
    deudaId: deudaId.present ? deudaId.value : this.deudaId,
    vencimiento: vencimiento.present ? vencimiento.value : this.vencimiento,
    monto: monto ?? this.monto,
  );
  Asignacion copyWithCompanion(AsignacionesCompanion data) {
    return Asignacion(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      ingresoId: data.ingresoId.present ? data.ingresoId.value : this.ingresoId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      gastoFijoId: data.gastoFijoId.present
          ? data.gastoFijoId.value
          : this.gastoFijoId,
      deudaId: data.deudaId.present ? data.deudaId.value : this.deudaId,
      vencimiento: data.vencimiento.present
          ? data.vencimiento.value
          : this.vencimiento,
      monto: data.monto.present ? data.monto.value : this.monto,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asignacion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ingresoId: $ingresoId, ')
          ..write('tipo: $tipo, ')
          ..write('gastoFijoId: $gastoFijoId, ')
          ..write('deudaId: $deudaId, ')
          ..write('vencimiento: $vencimiento, ')
          ..write('monto: $monto')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    ingresoId,
    tipo,
    gastoFijoId,
    deudaId,
    vencimiento,
    monto,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asignacion &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.ingresoId == this.ingresoId &&
          other.tipo == this.tipo &&
          other.gastoFijoId == this.gastoFijoId &&
          other.deudaId == this.deudaId &&
          other.vencimiento == this.vencimiento &&
          other.monto == this.monto);
}

class AsignacionesCompanion extends UpdateCompanion<Asignacion> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> ingresoId;
  final Value<TipoAsignacion> tipo;
  final Value<String?> gastoFijoId;
  final Value<String?> deudaId;
  final Value<DateTime?> vencimiento;
  final Value<int> monto;
  final Value<int> rowid;
  const AsignacionesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ingresoId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.gastoFijoId = const Value.absent(),
    this.deudaId = const Value.absent(),
    this.vencimiento = const Value.absent(),
    this.monto = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AsignacionesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String ingresoId,
    required TipoAsignacion tipo,
    this.gastoFijoId = const Value.absent(),
    this.deudaId = const Value.absent(),
    this.vencimiento = const Value.absent(),
    required int monto,
    this.rowid = const Value.absent(),
  }) : ingresoId = Value(ingresoId),
       tipo = Value(tipo),
       monto = Value(monto);
  static Insertable<Asignacion> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? ingresoId,
    Expression<String>? tipo,
    Expression<String>? gastoFijoId,
    Expression<String>? deudaId,
    Expression<DateTime>? vencimiento,
    Expression<int>? monto,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (ingresoId != null) 'ingreso_id': ingresoId,
      if (tipo != null) 'tipo': tipo,
      if (gastoFijoId != null) 'gasto_fijo_id': gastoFijoId,
      if (deudaId != null) 'deuda_id': deudaId,
      if (vencimiento != null) 'vencimiento': vencimiento,
      if (monto != null) 'monto': monto,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AsignacionesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? ingresoId,
    Value<TipoAsignacion>? tipo,
    Value<String?>? gastoFijoId,
    Value<String?>? deudaId,
    Value<DateTime?>? vencimiento,
    Value<int>? monto,
    Value<int>? rowid,
  }) {
    return AsignacionesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      ingresoId: ingresoId ?? this.ingresoId,
      tipo: tipo ?? this.tipo,
      gastoFijoId: gastoFijoId ?? this.gastoFijoId,
      deudaId: deudaId ?? this.deudaId,
      vencimiento: vencimiento ?? this.vencimiento,
      monto: monto ?? this.monto,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (ingresoId.present) {
      map['ingreso_id'] = Variable<String>(ingresoId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $AsignacionesTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (gastoFijoId.present) {
      map['gasto_fijo_id'] = Variable<String>(gastoFijoId.value);
    }
    if (deudaId.present) {
      map['deuda_id'] = Variable<String>(deudaId.value);
    }
    if (vencimiento.present) {
      map['vencimiento'] = Variable<DateTime>(vencimiento.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>(monto.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AsignacionesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ingresoId: $ingresoId, ')
          ..write('tipo: $tipo, ')
          ..write('gastoFijoId: $gastoFijoId, ')
          ..write('deudaId: $deudaId, ')
          ..write('vencimiento: $vencimiento, ')
          ..write('monto: $monto, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransferenciasTable extends Transferencias
    with TableInfo<$TransferenciasTable, Transferencia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransferenciasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _origenIdMeta = const VerificationMeta(
    'origenId',
  );
  @override
  late final GeneratedColumn<String> origenId = GeneratedColumn<String>(
    'origen_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _destinoIdMeta = const VerificationMeta(
    'destinoId',
  );
  @override
  late final GeneratedColumn<String> destinoId = GeneratedColumn<String>(
    'destino_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () => ComparableExpr(monto).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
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
    deletedAt,
    origenId,
    destinoId,
    monto,
    fecha,
    nota,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transferencias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transferencia> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('origen_id')) {
      context.handle(
        _origenIdMeta,
        origenId.isAcceptableOrUnknown(data['origen_id']!, _origenIdMeta),
      );
    } else if (isInserting) {
      context.missing(_origenIdMeta);
    }
    if (data.containsKey('destino_id')) {
      context.handle(
        _destinoIdMeta,
        destinoId.isAcceptableOrUnknown(data['destino_id']!, _destinoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_destinoIdMeta);
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transferencia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transferencia(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      origenId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origen_id'],
      )!,
      destinoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destino_id'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
    );
  }

  @override
  $TransferenciasTable createAlias(String alias) {
    return $TransferenciasTable(attachedDatabase, alias);
  }
}

class Transferencia extends DataClass implements Insertable<Transferencia> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String origenId;
  final String destinoId;
  final int monto;
  final DateTime fecha;
  final String? nota;
  const Transferencia({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.origenId,
    required this.destinoId,
    required this.monto,
    required this.fecha,
    this.nota,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['origen_id'] = Variable<String>(origenId);
    map['destino_id'] = Variable<String>(destinoId);
    map['monto'] = Variable<int>(monto);
    map['fecha'] = Variable<DateTime>(fecha);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    return map;
  }

  TransferenciasCompanion toCompanion(bool nullToAbsent) {
    return TransferenciasCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      origenId: Value(origenId),
      destinoId: Value(destinoId),
      monto: Value(monto),
      fecha: Value(fecha),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
    );
  }

  factory Transferencia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transferencia(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      origenId: serializer.fromJson<String>(json['origenId']),
      destinoId: serializer.fromJson<String>(json['destinoId']),
      monto: serializer.fromJson<int>(json['monto']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      nota: serializer.fromJson<String?>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'origenId': serializer.toJson<String>(origenId),
      'destinoId': serializer.toJson<String>(destinoId),
      'monto': serializer.toJson<int>(monto),
      'fecha': serializer.toJson<DateTime>(fecha),
      'nota': serializer.toJson<String?>(nota),
    };
  }

  Transferencia copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? origenId,
    String? destinoId,
    int? monto,
    DateTime? fecha,
    Value<String?> nota = const Value.absent(),
  }) => Transferencia(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    origenId: origenId ?? this.origenId,
    destinoId: destinoId ?? this.destinoId,
    monto: monto ?? this.monto,
    fecha: fecha ?? this.fecha,
    nota: nota.present ? nota.value : this.nota,
  );
  Transferencia copyWithCompanion(TransferenciasCompanion data) {
    return Transferencia(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      origenId: data.origenId.present ? data.origenId.value : this.origenId,
      destinoId: data.destinoId.present ? data.destinoId.value : this.destinoId,
      monto: data.monto.present ? data.monto.value : this.monto,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transferencia(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('origenId: $origenId, ')
          ..write('destinoId: $destinoId, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    origenId,
    destinoId,
    monto,
    fecha,
    nota,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transferencia &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.origenId == this.origenId &&
          other.destinoId == this.destinoId &&
          other.monto == this.monto &&
          other.fecha == this.fecha &&
          other.nota == this.nota);
}

class TransferenciasCompanion extends UpdateCompanion<Transferencia> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> origenId;
  final Value<String> destinoId;
  final Value<int> monto;
  final Value<DateTime> fecha;
  final Value<String?> nota;
  final Value<int> rowid;
  const TransferenciasCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.origenId = const Value.absent(),
    this.destinoId = const Value.absent(),
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.nota = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransferenciasCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String origenId,
    required String destinoId,
    required int monto,
    required DateTime fecha,
    this.nota = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : origenId = Value(origenId),
       destinoId = Value(destinoId),
       monto = Value(monto),
       fecha = Value(fecha);
  static Insertable<Transferencia> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? origenId,
    Expression<String>? destinoId,
    Expression<int>? monto,
    Expression<DateTime>? fecha,
    Expression<String>? nota,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (origenId != null) 'origen_id': origenId,
      if (destinoId != null) 'destino_id': destinoId,
      if (monto != null) 'monto': monto,
      if (fecha != null) 'fecha': fecha,
      if (nota != null) 'nota': nota,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransferenciasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? origenId,
    Value<String>? destinoId,
    Value<int>? monto,
    Value<DateTime>? fecha,
    Value<String?>? nota,
    Value<int>? rowid,
  }) {
    return TransferenciasCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      origenId: origenId ?? this.origenId,
      destinoId: destinoId ?? this.destinoId,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      nota: nota ?? this.nota,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (origenId.present) {
      map['origen_id'] = Variable<String>(origenId.value);
    }
    if (destinoId.present) {
      map['destino_id'] = Variable<String>(destinoId.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>(monto.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransferenciasCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('origenId: $origenId, ')
          ..write('destinoId: $destinoId, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstrategiaDeuda, String>
  estrategia = GeneratedColumn<String>(
    'estrategia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('avalancha'),
  ).withConverter<EstrategiaDeuda>($AjustesTable.$converterestrategia);
  static const VerificationMeta _paraVivirMeta = const VerificationMeta(
    'paraVivir',
  );
  @override
  late final GeneratedColumn<int> paraVivir = GeneratedColumn<int>(
    'para_vivir',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _metaFondoMeta = const VerificationMeta(
    'metaFondo',
  );
  @override
  late final GeneratedColumn<int> metaFondo = GeneratedColumn<int>(
    'meta_fondo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cuentaFondoIdMeta = const VerificationMeta(
    'cuentaFondoId',
  );
  @override
  late final GeneratedColumn<String> cuentaFondoId = GeneratedColumn<String>(
    'cuenta_fondo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cuentas (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    estrategia,
    paraVivir,
    metaFondo,
    cuentaFondoId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ajuste> instance, {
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('para_vivir')) {
      context.handle(
        _paraVivirMeta,
        paraVivir.isAcceptableOrUnknown(data['para_vivir']!, _paraVivirMeta),
      );
    }
    if (data.containsKey('meta_fondo')) {
      context.handle(
        _metaFondoMeta,
        metaFondo.isAcceptableOrUnknown(data['meta_fondo']!, _metaFondoMeta),
      );
    }
    if (data.containsKey('cuenta_fondo_id')) {
      context.handle(
        _cuentaFondoIdMeta,
        cuentaFondoId.isAcceptableOrUnknown(
          data['cuenta_fondo_id']!,
          _cuentaFondoIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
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
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      estrategia: $AjustesTable.$converterestrategia.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estrategia'],
        )!,
      ),
      paraVivir: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}para_vivir'],
      )!,
      metaFondo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meta_fondo'],
      )!,
      cuentaFondoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_fondo_id'],
      ),
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EstrategiaDeuda, String, String>
  $converterestrategia = const EnumNameConverter<EstrategiaDeuda>(
    EstrategiaDeuda.values,
  );
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final EstrategiaDeuda estrategia;
  final int paraVivir;
  final int metaFondo;
  final String? cuentaFondoId;
  const Ajuste({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.estrategia,
    required this.paraVivir,
    required this.metaFondo,
    this.cuentaFondoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['estrategia'] = Variable<String>(
        $AjustesTable.$converterestrategia.toSql(estrategia),
      );
    }
    map['para_vivir'] = Variable<int>(paraVivir);
    map['meta_fondo'] = Variable<int>(metaFondo);
    if (!nullToAbsent || cuentaFondoId != null) {
      map['cuenta_fondo_id'] = Variable<String>(cuentaFondoId);
    }
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      estrategia: Value(estrategia),
      paraVivir: Value(paraVivir),
      metaFondo: Value(metaFondo),
      cuentaFondoId: cuentaFondoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaFondoId),
    );
  }

  factory Ajuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      estrategia: $AjustesTable.$converterestrategia.fromJson(
        serializer.fromJson<String>(json['estrategia']),
      ),
      paraVivir: serializer.fromJson<int>(json['paraVivir']),
      metaFondo: serializer.fromJson<int>(json['metaFondo']),
      cuentaFondoId: serializer.fromJson<String?>(json['cuentaFondoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'estrategia': serializer.toJson<String>(
        $AjustesTable.$converterestrategia.toJson(estrategia),
      ),
      'paraVivir': serializer.toJson<int>(paraVivir),
      'metaFondo': serializer.toJson<int>(metaFondo),
      'cuentaFondoId': serializer.toJson<String?>(cuentaFondoId),
    };
  }

  Ajuste copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    EstrategiaDeuda? estrategia,
    int? paraVivir,
    int? metaFondo,
    Value<String?> cuentaFondoId = const Value.absent(),
  }) => Ajuste(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    estrategia: estrategia ?? this.estrategia,
    paraVivir: paraVivir ?? this.paraVivir,
    metaFondo: metaFondo ?? this.metaFondo,
    cuentaFondoId: cuentaFondoId.present
        ? cuentaFondoId.value
        : this.cuentaFondoId,
  );
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      estrategia: data.estrategia.present
          ? data.estrategia.value
          : this.estrategia,
      paraVivir: data.paraVivir.present ? data.paraVivir.value : this.paraVivir,
      metaFondo: data.metaFondo.present ? data.metaFondo.value : this.metaFondo,
      cuentaFondoId: data.cuentaFondoId.present
          ? data.cuentaFondoId.value
          : this.cuentaFondoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('estrategia: $estrategia, ')
          ..write('paraVivir: $paraVivir, ')
          ..write('metaFondo: $metaFondo, ')
          ..write('cuentaFondoId: $cuentaFondoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    estrategia,
    paraVivir,
    metaFondo,
    cuentaFondoId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.estrategia == this.estrategia &&
          other.paraVivir == this.paraVivir &&
          other.metaFondo == this.metaFondo &&
          other.cuentaFondoId == this.cuentaFondoId);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<EstrategiaDeuda> estrategia;
  final Value<int> paraVivir;
  final Value<int> metaFondo;
  final Value<String?> cuentaFondoId;
  final Value<int> rowid;
  const AjustesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.estrategia = const Value.absent(),
    this.paraVivir = const Value.absent(),
    this.metaFondo = const Value.absent(),
    this.cuentaFondoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.estrategia = const Value.absent(),
    this.paraVivir = const Value.absent(),
    this.metaFondo = const Value.absent(),
    this.cuentaFondoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<Ajuste> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? estrategia,
    Expression<int>? paraVivir,
    Expression<int>? metaFondo,
    Expression<String>? cuentaFondoId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (estrategia != null) 'estrategia': estrategia,
      if (paraVivir != null) 'para_vivir': paraVivir,
      if (metaFondo != null) 'meta_fondo': metaFondo,
      if (cuentaFondoId != null) 'cuenta_fondo_id': cuentaFondoId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<EstrategiaDeuda>? estrategia,
    Value<int>? paraVivir,
    Value<int>? metaFondo,
    Value<String?>? cuentaFondoId,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      estrategia: estrategia ?? this.estrategia,
      paraVivir: paraVivir ?? this.paraVivir,
      metaFondo: metaFondo ?? this.metaFondo,
      cuentaFondoId: cuentaFondoId ?? this.cuentaFondoId,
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
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (estrategia.present) {
      map['estrategia'] = Variable<String>(
        $AjustesTable.$converterestrategia.toSql(estrategia.value),
      );
    }
    if (paraVivir.present) {
      map['para_vivir'] = Variable<int>(paraVivir.value);
    }
    if (metaFondo.present) {
      map['meta_fondo'] = Variable<int>(metaFondo.value);
    }
    if (cuentaFondoId.present) {
      map['cuenta_fondo_id'] = Variable<String>(cuentaFondoId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('estrategia: $estrategia, ')
          ..write('paraVivir: $paraVivir, ')
          ..write('metaFondo: $metaFondo, ')
          ..write('cuentaFondoId: $cuentaFondoId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CuentasTable cuentas = $CuentasTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $DeudasTable deudas = $DeudasTable(this);
  late final $GastosFijosTable gastosFijos = $GastosFijosTable(this);
  late final $FuentesIngresoTable fuentesIngreso = $FuentesIngresoTable(this);
  late final $IngresosRecibidosTable ingresosRecibidos =
      $IngresosRecibidosTable(this);
  late final $GastosTable gastos = $GastosTable(this);
  late final $AsignacionesTable asignaciones = $AsignacionesTable(this);
  late final $TransferenciasTable transferencias = $TransferenciasTable(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cuentas,
    categorias,
    deudas,
    gastosFijos,
    fuentesIngreso,
    ingresosRecibidos,
    gastos,
    asignaciones,
    transferencias,
    ajustes,
  ];
}

typedef $$CuentasTableCreateCompanionBuilder = CuentasCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String nombre,
  required TipoCuenta tipo,
  Value<int> saldoInicial,
  Value<int> rowid,
});
typedef $$CuentasTableUpdateCompanionBuilder = CuentasCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> nombre,
  Value<TipoCuenta> tipo,
  Value<int> saldoInicial,
  Value<int> rowid,
});

final class $$CuentasTableReferences
    extends BaseReferences<_$AppDatabase, $CuentasTable, Cuenta> {
  $$CuentasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DeudasTable, List<Deuda>> _deudasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.deudas,
    aliasName: 'cuentas__id__deudas__cuenta_id',
  );

  $$DeudasTableProcessedTableManager get deudasRefs {
    final manager = $$DeudasTableTableManager(
      $_db,
      $_db.deudas,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_deudasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FuentesIngresoTable, List<FuenteIngreso>>
  _fuentesIngresoRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fuentesIngreso,
    aliasName: 'cuentas__id__fuentes_ingreso__cuenta_id',
  );

  $$FuentesIngresoTableProcessedTableManager get fuentesIngresoRefs {
    final manager = $$FuentesIngresoTableTableManager(
      $_db,
      $_db.fuentesIngreso,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fuentesIngresoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IngresosRecibidosTable, List<IngresoRecibido>>
  _ingresosRecibidosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.ingresosRecibidos,
        aliasName: 'cuentas__id__ingresos_recibidos__cuenta_id',
      );

  $$IngresosRecibidosTableProcessedTableManager get ingresosRecibidosRefs {
    final manager = $$IngresosRecibidosTableTableManager(
      $_db,
      $_db.ingresosRecibidos,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _ingresosRecibidosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GastosTable, List<Gasto>> _gastosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.gastos,
    aliasName: 'cuentas__id__gastos__cuenta_id',
  );

  $$GastosTableProcessedTableManager get gastosRefs {
    final manager = $$GastosTableTableManager(
      $_db,
      $_db.gastos,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gastosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TransferenciasTable, List<Transferencia>>
  _transferenciasSalientesTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transferencias,
        aliasName: 'cuentas__id__transferencias__origen_id',
      );

  $$TransferenciasTableProcessedTableManager get transferenciasSalientes {
    final manager = $$TransferenciasTableTableManager(
      $_db,
      $_db.transferencias,
    ).filter((f) => f.origenId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transferenciasSalientesTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TransferenciasTable, List<Transferencia>>
  _transferenciasEntrantesTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transferencias,
        aliasName: 'cuentas__id__transferencias__destino_id',
      );

  $$TransferenciasTableProcessedTableManager get transferenciasEntrantes {
    final manager = $$TransferenciasTableTableManager(
      $_db,
      $_db.transferencias,
    ).filter((f) => f.destinoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transferenciasEntrantesTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AjustesTable, List<Ajuste>> _ajustesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ajustes,
    aliasName: 'cuentas__id__ajustes__cuenta_fondo_id',
  );

  $$AjustesTableProcessedTableManager get ajustesRefs {
    final manager = $$AjustesTableTableManager(
      $_db,
      $_db.ajustes,
    ).filter((f) => f.cuentaFondoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ajustesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CuentasTableFilterComposer
    extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoCuenta, TipoCuenta, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> deudasRefs(
    Expression<bool> Function($$DeudasTableFilterComposer f) f,
  ) {
    final $$DeudasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableFilterComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fuentesIngresoRefs(
    Expression<bool> Function($$FuentesIngresoTableFilterComposer f) f,
  ) {
    final $$FuentesIngresoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuentesIngreso,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuentesIngresoTableFilterComposer(
            $db: $db,
            $table: $db.fuentesIngreso,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ingresosRecibidosRefs(
    Expression<bool> Function($$IngresosRecibidosTableFilterComposer f) f,
  ) {
    final $$IngresosRecibidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingresosRecibidos,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngresosRecibidosTableFilterComposer(
            $db: $db,
            $table: $db.ingresosRecibidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gastosRefs(
    Expression<bool> Function($$GastosTableFilterComposer f) f,
  ) {
    final $$GastosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableFilterComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> transferenciasSalientes(
    Expression<bool> Function($$TransferenciasTableFilterComposer f) f,
  ) {
    final $$TransferenciasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transferencias,
      getReferencedColumn: (t) => t.origenId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransferenciasTableFilterComposer(
            $db: $db,
            $table: $db.transferencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> transferenciasEntrantes(
    Expression<bool> Function($$TransferenciasTableFilterComposer f) f,
  ) {
    final $$TransferenciasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transferencias,
      getReferencedColumn: (t) => t.destinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransferenciasTableFilterComposer(
            $db: $db,
            $table: $db.transferencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ajustesRefs(
    Expression<bool> Function($$AjustesTableFilterComposer f) f,
  ) {
    final $$AjustesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ajustes,
      getReferencedColumn: (t) => t.cuentaFondoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AjustesTableFilterComposer(
            $db: $db,
            $table: $db.ajustes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuentasTableOrderingComposer
    extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CuentasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoCuenta, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => column,
  );

  Expression<T> deudasRefs<T extends Object>(
    Expression<T> Function($$DeudasTableAnnotationComposer a) f,
  ) {
    final $$DeudasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableAnnotationComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fuentesIngresoRefs<T extends Object>(
    Expression<T> Function($$FuentesIngresoTableAnnotationComposer a) f,
  ) {
    final $$FuentesIngresoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuentesIngreso,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuentesIngresoTableAnnotationComposer(
            $db: $db,
            $table: $db.fuentesIngreso,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ingresosRecibidosRefs<T extends Object>(
    Expression<T> Function($$IngresosRecibidosTableAnnotationComposer a) f,
  ) {
    final $$IngresosRecibidosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.ingresosRecibidos,
          getReferencedColumn: (t) => t.cuentaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$IngresosRecibidosTableAnnotationComposer(
                $db: $db,
                $table: $db.ingresosRecibidos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> gastosRefs<T extends Object>(
    Expression<T> Function($$GastosTableAnnotationComposer a) f,
  ) {
    final $$GastosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> transferenciasSalientes<T extends Object>(
    Expression<T> Function($$TransferenciasTableAnnotationComposer a) f,
  ) {
    final $$TransferenciasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transferencias,
      getReferencedColumn: (t) => t.origenId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransferenciasTableAnnotationComposer(
            $db: $db,
            $table: $db.transferencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> transferenciasEntrantes<T extends Object>(
    Expression<T> Function($$TransferenciasTableAnnotationComposer a) f,
  ) {
    final $$TransferenciasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transferencias,
      getReferencedColumn: (t) => t.destinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransferenciasTableAnnotationComposer(
            $db: $db,
            $table: $db.transferencias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ajustesRefs<T extends Object>(
    Expression<T> Function($$AjustesTableAnnotationComposer a) f,
  ) {
    final $$AjustesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ajustes,
      getReferencedColumn: (t) => t.cuentaFondoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AjustesTableAnnotationComposer(
            $db: $db,
            $table: $db.ajustes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuentasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CuentasTable,
          Cuenta,
          $$CuentasTableFilterComposer,
          $$CuentasTableOrderingComposer,
          $$CuentasTableAnnotationComposer,
          $$CuentasTableCreateCompanionBuilder,
          $$CuentasTableUpdateCompanionBuilder,
          (Cuenta, $$CuentasTableReferences),
          Cuenta,
          PrefetchHooks Function({
            bool deudasRefs,
            bool fuentesIngresoRefs,
            bool ingresosRecibidosRefs,
            bool gastosRefs,
            bool transferenciasSalientes,
            bool transferenciasEntrantes,
            bool ajustesRefs,
          })
        > {
  $$CuentasTableTableManager(_$AppDatabase db, $CuentasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CuentasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CuentasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CuentasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<TipoCuenta> tipo = const Value.absent(),
                Value<int> saldoInicial = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuentasCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                tipo: tipo,
                saldoInicial: saldoInicial,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String nombre,
                required TipoCuenta tipo,
                Value<int> saldoInicial = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuentasCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                tipo: tipo,
                saldoInicial: saldoInicial,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CuentasTable, Cuenta>(table),
                  $$CuentasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                deudasRefs = false,
                fuentesIngresoRefs = false,
                ingresosRecibidosRefs = false,
                gastosRefs = false,
                transferenciasSalientes = false,
                transferenciasEntrantes = false,
                ajustesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (deudasRefs) db.deudas,
                    if (fuentesIngresoRefs) db.fuentesIngreso,
                    if (ingresosRecibidosRefs) db.ingresosRecibidos,
                    if (gastosRefs) db.gastos,
                    if (transferenciasSalientes) db.transferencias,
                    if (transferenciasEntrantes) db.transferencias,
                    if (ajustesRefs) db.ajustes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (deudasRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Deuda,
                          $DeudasTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._deudasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).deudasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                      if (fuentesIngresoRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          FuenteIngreso,
                          $FuentesIngresoTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._fuentesIngresoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).fuentesIngresoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                      if (ingresosRecibidosRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          IngresoRecibido,
                          $IngresosRecibidosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._ingresosRecibidosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).ingresosRecibidosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                      if (gastosRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Gasto,
                          $GastosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._gastosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).gastosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                      if (transferenciasSalientes)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Transferencia,
                          $TransferenciasTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._transferenciasSalientesTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).transferenciasSalientes,
                          currentColumn: 'id',
                          referencedColumn: 'origen_id',
                          typedResults: items,
                        ),
                      if (transferenciasEntrantes)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Transferencia,
                          $TransferenciasTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._transferenciasEntrantesTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).transferenciasEntrantes,
                          currentColumn: 'id',
                          referencedColumn: 'destino_id',
                          typedResults: items,
                        ),
                      if (ajustesRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          $CuentasTable,
                          Ajuste,
                          $AjustesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences
                              ._ajustesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(
                                db,
                                table,
                                p0,
                              ).ajustesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_fondo_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CuentasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CuentasTable,
      Cuenta,
      $$CuentasTableFilterComposer,
      $$CuentasTableOrderingComposer,
      $$CuentasTableAnnotationComposer,
      $$CuentasTableCreateCompanionBuilder,
      $$CuentasTableUpdateCompanionBuilder,
      (Cuenta, $$CuentasTableReferences),
      Cuenta,
      PrefetchHooks Function({
        bool deudasRefs,
        bool fuentesIngresoRefs,
        bool ingresosRecibidosRefs,
        bool gastosRefs,
        bool transferenciasSalientes,
        bool transferenciasEntrantes,
        bool ajustesRefs,
      })
    >;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String nombre,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> nombre,
  Value<int> orden,
  Value<int> rowid,
});

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GastosFijosTable, List<GastoFijo>>
  _gastosFijosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.gastosFijos,
    aliasName: 'categorias__id__gastos_fijos__categoria_id',
  );

  $$GastosFijosTableProcessedTableManager get gastosFijosRefs {
    final manager = $$GastosFijosTableTableManager(
      $_db,
      $_db.gastosFijos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gastosFijosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GastosTable, List<Gasto>> _gastosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.gastos,
    aliasName: 'categorias__id__gastos__categoria_id',
  );

  $$GastosTableProcessedTableManager get gastosRefs {
    final manager = $$GastosTableTableManager(
      $_db,
      $_db.gastos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gastosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> gastosFijosRefs(
    Expression<bool> Function($$GastosFijosTableFilterComposer f) f,
  ) {
    final $$GastosFijosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableFilterComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gastosRefs(
    Expression<bool> Function($$GastosTableFilterComposer f) f,
  ) {
    final $$GastosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableFilterComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  Expression<T> gastosFijosRefs<T extends Object>(
    Expression<T> Function($$GastosFijosTableAnnotationComposer a) f,
  ) {
    final $$GastosFijosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gastosRefs<T extends Object>(
    Expression<T> Function($$GastosTableAnnotationComposer a) f,
  ) {
    final $$GastosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({bool gastosFijosRefs, bool gastosRefs})
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String nombre,
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({gastosFijosRefs = false, gastosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (gastosFijosRefs) db.gastosFijos,
                    if (gastosRefs) db.gastos,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (gastosFijosRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          GastoFijo,
                          $GastosFijosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._gastosFijosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).gastosFijosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                      if (gastosRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          Gasto,
                          $GastosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._gastosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).gastosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({bool gastosFijosRefs, bool gastosRefs})
    >;
typedef $$DeudasTableCreateCompanionBuilder = DeudasCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String nombre,
  Value<int> saldoInicial,
  Value<int> tasaAnualBp,
  Value<int> pagoMinimo,
  required int diaLimite,
  Value<int?> diaCorte,
  Value<String?> cuentaId,
  Value<int?> prioridad,
  Value<int> rowid,
});
typedef $$DeudasTableUpdateCompanionBuilder = DeudasCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> nombre,
  Value<int> saldoInicial,
  Value<int> tasaAnualBp,
  Value<int> pagoMinimo,
  Value<int> diaLimite,
  Value<int?> diaCorte,
  Value<String?> cuentaId,
  Value<int?> prioridad,
  Value<int> rowid,
});

final class $$DeudasTableReferences
    extends BaseReferences<_$AppDatabase, $DeudasTable, Deuda> {
  $$DeudasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('deudas__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$GastosTable, List<Gasto>> _gastosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.gastos,
    aliasName: 'deudas__id__gastos__deuda_id',
  );

  $$GastosTableProcessedTableManager get gastosRefs {
    final manager = $$GastosTableTableManager(
      $_db,
      $_db.gastos,
    ).filter((f) => f.deudaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gastosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AsignacionesTable, List<Asignacion>>
  _asignacionesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.asignaciones,
    aliasName: 'deudas__id__asignaciones__deuda_id',
  );

  $$AsignacionesTableProcessedTableManager get asignacionesRefs {
    final manager = $$AsignacionesTableTableManager(
      $_db,
      $_db.asignaciones,
    ).filter((f) => f.deudaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_asignacionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DeudasTableFilterComposer
    extends Composer<_$AppDatabase, $DeudasTable> {
  $$DeudasTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tasaAnualBp => $composableBuilder(
    column: $table.tasaAnualBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pagoMinimo => $composableBuilder(
    column: $table.pagoMinimo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diaLimite => $composableBuilder(
    column: $table.diaLimite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diaCorte => $composableBuilder(
    column: $table.diaCorte,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prioridad => $composableBuilder(
    column: $table.prioridad,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> gastosRefs(
    Expression<bool> Function($$GastosTableFilterComposer f) f,
  ) {
    final $$GastosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.deudaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableFilterComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asignacionesRefs(
    Expression<bool> Function($$AsignacionesTableFilterComposer f) f,
  ) {
    final $$AsignacionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asignaciones,
      getReferencedColumn: (t) => t.deudaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsignacionesTableFilterComposer(
            $db: $db,
            $table: $db.asignaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeudasTableOrderingComposer
    extends Composer<_$AppDatabase, $DeudasTable> {
  $$DeudasTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tasaAnualBp => $composableBuilder(
    column: $table.tasaAnualBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pagoMinimo => $composableBuilder(
    column: $table.pagoMinimo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaLimite => $composableBuilder(
    column: $table.diaLimite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaCorte => $composableBuilder(
    column: $table.diaCorte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prioridad => $composableBuilder(
    column: $table.prioridad,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeudasTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeudasTable> {
  $$DeudasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tasaAnualBp => $composableBuilder(
    column: $table.tasaAnualBp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pagoMinimo => $composableBuilder(
    column: $table.pagoMinimo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diaLimite =>
      $composableBuilder(column: $table.diaLimite, builder: (column) => column);

  GeneratedColumn<int> get diaCorte =>
      $composableBuilder(column: $table.diaCorte, builder: (column) => column);

  GeneratedColumn<int> get prioridad =>
      $composableBuilder(column: $table.prioridad, builder: (column) => column);

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> gastosRefs<T extends Object>(
    Expression<T> Function($$GastosTableAnnotationComposer a) f,
  ) {
    final $$GastosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.deudaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asignacionesRefs<T extends Object>(
    Expression<T> Function($$AsignacionesTableAnnotationComposer a) f,
  ) {
    final $$AsignacionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asignaciones,
      getReferencedColumn: (t) => t.deudaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsignacionesTableAnnotationComposer(
            $db: $db,
            $table: $db.asignaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeudasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeudasTable,
          Deuda,
          $$DeudasTableFilterComposer,
          $$DeudasTableOrderingComposer,
          $$DeudasTableAnnotationComposer,
          $$DeudasTableCreateCompanionBuilder,
          $$DeudasTableUpdateCompanionBuilder,
          (Deuda, $$DeudasTableReferences),
          Deuda,
          PrefetchHooks Function({
            bool cuentaId,
            bool gastosRefs,
            bool asignacionesRefs,
          })
        > {
  $$DeudasTableTableManager(_$AppDatabase db, $DeudasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeudasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeudasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeudasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int> saldoInicial = const Value.absent(),
                Value<int> tasaAnualBp = const Value.absent(),
                Value<int> pagoMinimo = const Value.absent(),
                Value<int> diaLimite = const Value.absent(),
                Value<int?> diaCorte = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<int?> prioridad = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeudasCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                saldoInicial: saldoInicial,
                tasaAnualBp: tasaAnualBp,
                pagoMinimo: pagoMinimo,
                diaLimite: diaLimite,
                diaCorte: diaCorte,
                cuentaId: cuentaId,
                prioridad: prioridad,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String nombre,
                Value<int> saldoInicial = const Value.absent(),
                Value<int> tasaAnualBp = const Value.absent(),
                Value<int> pagoMinimo = const Value.absent(),
                required int diaLimite,
                Value<int?> diaCorte = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<int?> prioridad = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeudasCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                saldoInicial: saldoInicial,
                tasaAnualBp: tasaAnualBp,
                pagoMinimo: pagoMinimo,
                diaLimite: diaLimite,
                diaCorte: diaCorte,
                cuentaId: cuentaId,
                prioridad: prioridad,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeudasTable, Deuda>(table),
                  $$DeudasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cuentaId = false,
                gastosRefs = false,
                asignacionesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (gastosRefs) db.gastos,
                    if (asignacionesRefs) db.asignaciones,
                  ],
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
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $$DeudasTableReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $$DeudasTableReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (gastosRefs)
                        await $_getPrefetchedDataByColumns<
                          Deuda,
                          $DeudasTable,
                          Gasto,
                          $GastosTable
                        >(
                          currentTable: table,
                          referencedTable: $$DeudasTableReferences
                              ._gastosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DeudasTableReferences(db, table, p0).gastosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deuda_id',
                          typedResults: items,
                        ),
                      if (asignacionesRefs)
                        await $_getPrefetchedDataByColumns<
                          Deuda,
                          $DeudasTable,
                          Asignacion,
                          $AsignacionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DeudasTableReferences
                              ._asignacionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DeudasTableReferences(
                                db,
                                table,
                                p0,
                              ).asignacionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deuda_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DeudasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeudasTable,
      Deuda,
      $$DeudasTableFilterComposer,
      $$DeudasTableOrderingComposer,
      $$DeudasTableAnnotationComposer,
      $$DeudasTableCreateCompanionBuilder,
      $$DeudasTableUpdateCompanionBuilder,
      (Deuda, $$DeudasTableReferences),
      Deuda,
      PrefetchHooks Function({
        bool cuentaId,
        bool gastosRefs,
        bool asignacionesRefs,
      })
    >;
typedef $$GastosFijosTableCreateCompanionBuilder =
    GastosFijosCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String nombre,
      required int monto,
      required int diaPago,
      Value<String?> categoriaId,
      Value<int> rowid,
    });
typedef $$GastosFijosTableUpdateCompanionBuilder =
    GastosFijosCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> nombre,
      Value<int> monto,
      Value<int> diaPago,
      Value<String?> categoriaId,
      Value<int> rowid,
    });

final class $$GastosFijosTableReferences
    extends BaseReferences<_$AppDatabase, $GastosFijosTable, GastoFijo> {
  $$GastosFijosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('gastos_fijos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$GastosTable, List<Gasto>> _gastosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.gastos,
    aliasName: 'gastos_fijos__id__gastos__gasto_fijo_id',
  );

  $$GastosTableProcessedTableManager get gastosRefs {
    final manager = $$GastosTableTableManager(
      $_db,
      $_db.gastos,
    ).filter((f) => f.gastoFijoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gastosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AsignacionesTable, List<Asignacion>>
  _asignacionesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.asignaciones,
    aliasName: 'gastos_fijos__id__asignaciones__gasto_fijo_id',
  );

  $$AsignacionesTableProcessedTableManager get asignacionesRefs {
    final manager = $$AsignacionesTableTableManager(
      $_db,
      $_db.asignaciones,
    ).filter((f) => f.gastoFijoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_asignacionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GastosFijosTableFilterComposer
    extends Composer<_$AppDatabase, $GastosFijosTable> {
  $$GastosFijosTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diaPago => $composableBuilder(
    column: $table.diaPago,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> gastosRefs(
    Expression<bool> Function($$GastosTableFilterComposer f) f,
  ) {
    final $$GastosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.gastoFijoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableFilterComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asignacionesRefs(
    Expression<bool> Function($$AsignacionesTableFilterComposer f) f,
  ) {
    final $$AsignacionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asignaciones,
      getReferencedColumn: (t) => t.gastoFijoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsignacionesTableFilterComposer(
            $db: $db,
            $table: $db.asignaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GastosFijosTableOrderingComposer
    extends Composer<_$AppDatabase, $GastosFijosTable> {
  $$GastosFijosTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaPago => $composableBuilder(
    column: $table.diaPago,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GastosFijosTableAnnotationComposer
    extends Composer<_$AppDatabase, $GastosFijosTable> {
  $$GastosFijosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<int> get diaPago =>
      $composableBuilder(column: $table.diaPago, builder: (column) => column);

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> gastosRefs<T extends Object>(
    Expression<T> Function($$GastosTableAnnotationComposer a) f,
  ) {
    final $$GastosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gastos,
      getReferencedColumn: (t) => t.gastoFijoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asignacionesRefs<T extends Object>(
    Expression<T> Function($$AsignacionesTableAnnotationComposer a) f,
  ) {
    final $$AsignacionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asignaciones,
      getReferencedColumn: (t) => t.gastoFijoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsignacionesTableAnnotationComposer(
            $db: $db,
            $table: $db.asignaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GastosFijosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GastosFijosTable,
          GastoFijo,
          $$GastosFijosTableFilterComposer,
          $$GastosFijosTableOrderingComposer,
          $$GastosFijosTableAnnotationComposer,
          $$GastosFijosTableCreateCompanionBuilder,
          $$GastosFijosTableUpdateCompanionBuilder,
          (GastoFijo, $$GastosFijosTableReferences),
          GastoFijo,
          PrefetchHooks Function({
            bool categoriaId,
            bool gastosRefs,
            bool asignacionesRefs,
          })
        > {
  $$GastosFijosTableTableManager(_$AppDatabase db, $GastosFijosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GastosFijosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GastosFijosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GastosFijosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int> monto = const Value.absent(),
                Value<int> diaPago = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GastosFijosCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                monto: monto,
                diaPago: diaPago,
                categoriaId: categoriaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String nombre,
                required int monto,
                required int diaPago,
                Value<String?> categoriaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GastosFijosCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                monto: monto,
                diaPago: diaPago,
                categoriaId: categoriaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GastosFijosTable, GastoFijo>(table),
                  $$GastosFijosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoriaId = false,
                gastosRefs = false,
                asignacionesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (gastosRefs) db.gastos,
                    if (asignacionesRefs) db.asignaciones,
                  ],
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
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$GastosFijosTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$GastosFijosTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (gastosRefs)
                        await $_getPrefetchedDataByColumns<
                          GastoFijo,
                          $GastosFijosTable,
                          Gasto,
                          $GastosTable
                        >(
                          currentTable: table,
                          referencedTable: $$GastosFijosTableReferences
                              ._gastosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GastosFijosTableReferences(
                                db,
                                table,
                                p0,
                              ).gastosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'gasto_fijo_id',
                          typedResults: items,
                        ),
                      if (asignacionesRefs)
                        await $_getPrefetchedDataByColumns<
                          GastoFijo,
                          $GastosFijosTable,
                          Asignacion,
                          $AsignacionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$GastosFijosTableReferences
                              ._asignacionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GastosFijosTableReferences(
                                db,
                                table,
                                p0,
                              ).asignacionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'gasto_fijo_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GastosFijosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GastosFijosTable,
      GastoFijo,
      $$GastosFijosTableFilterComposer,
      $$GastosFijosTableOrderingComposer,
      $$GastosFijosTableAnnotationComposer,
      $$GastosFijosTableCreateCompanionBuilder,
      $$GastosFijosTableUpdateCompanionBuilder,
      (GastoFijo, $$GastosFijosTableReferences),
      GastoFijo,
      PrefetchHooks Function({
        bool categoriaId,
        bool gastosRefs,
        bool asignacionesRefs,
      })
    >;
typedef $$FuentesIngresoTableCreateCompanionBuilder =
    FuentesIngresoCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String nombre,
      Value<int> montoEstimado,
      required FrecuenciaIngreso frecuencia,
      Value<int?> diaPago,
      Value<DateTime?> proximaFecha,
      Value<String?> cuentaId,
      Value<int> rowid,
    });
typedef $$FuentesIngresoTableUpdateCompanionBuilder =
    FuentesIngresoCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> nombre,
      Value<int> montoEstimado,
      Value<FrecuenciaIngreso> frecuencia,
      Value<int?> diaPago,
      Value<DateTime?> proximaFecha,
      Value<String?> cuentaId,
      Value<int> rowid,
    });

final class $$FuentesIngresoTableReferences
    extends BaseReferences<_$AppDatabase, $FuentesIngresoTable, FuenteIngreso> {
  $$FuentesIngresoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('fuentes_ingreso__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$IngresosRecibidosTable, List<IngresoRecibido>>
  _ingresosRecibidosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.ingresosRecibidos,
        aliasName: 'fuentes_ingreso__id__ingresos_recibidos__fuente_id',
      );

  $$IngresosRecibidosTableProcessedTableManager get ingresosRecibidosRefs {
    final manager = $$IngresosRecibidosTableTableManager(
      $_db,
      $_db.ingresosRecibidos,
    ).filter((f) => f.fuenteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _ingresosRecibidosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FuentesIngresoTableFilterComposer
    extends Composer<_$AppDatabase, $FuentesIngresoTable> {
  $$FuentesIngresoTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montoEstimado => $composableBuilder(
    column: $table.montoEstimado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FrecuenciaIngreso, FrecuenciaIngreso, String>
  get frecuencia => $composableBuilder(
    column: $table.frecuencia,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get diaPago => $composableBuilder(
    column: $table.diaPago,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get proximaFecha => $composableBuilder(
    column: $table.proximaFecha,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ingresosRecibidosRefs(
    Expression<bool> Function($$IngresosRecibidosTableFilterComposer f) f,
  ) {
    final $$IngresosRecibidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingresosRecibidos,
      getReferencedColumn: (t) => t.fuenteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngresosRecibidosTableFilterComposer(
            $db: $db,
            $table: $db.ingresosRecibidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FuentesIngresoTableOrderingComposer
    extends Composer<_$AppDatabase, $FuentesIngresoTable> {
  $$FuentesIngresoTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montoEstimado => $composableBuilder(
    column: $table.montoEstimado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frecuencia => $composableBuilder(
    column: $table.frecuencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaPago => $composableBuilder(
    column: $table.diaPago,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get proximaFecha => $composableBuilder(
    column: $table.proximaFecha,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuentesIngresoTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuentesIngresoTable> {
  $$FuentesIngresoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get montoEstimado => $composableBuilder(
    column: $table.montoEstimado,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<FrecuenciaIngreso, String> get frecuencia =>
      $composableBuilder(
        column: $table.frecuencia,
        builder: (column) => column,
      );

  GeneratedColumn<int> get diaPago =>
      $composableBuilder(column: $table.diaPago, builder: (column) => column);

  GeneratedColumn<DateTime> get proximaFecha => $composableBuilder(
    column: $table.proximaFecha,
    builder: (column) => column,
  );

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ingresosRecibidosRefs<T extends Object>(
    Expression<T> Function($$IngresosRecibidosTableAnnotationComposer a) f,
  ) {
    final $$IngresosRecibidosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.ingresosRecibidos,
          getReferencedColumn: (t) => t.fuenteId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$IngresosRecibidosTableAnnotationComposer(
                $db: $db,
                $table: $db.ingresosRecibidos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FuentesIngresoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuentesIngresoTable,
          FuenteIngreso,
          $$FuentesIngresoTableFilterComposer,
          $$FuentesIngresoTableOrderingComposer,
          $$FuentesIngresoTableAnnotationComposer,
          $$FuentesIngresoTableCreateCompanionBuilder,
          $$FuentesIngresoTableUpdateCompanionBuilder,
          (FuenteIngreso, $$FuentesIngresoTableReferences),
          FuenteIngreso,
          PrefetchHooks Function({bool cuentaId, bool ingresosRecibidosRefs})
        > {
  $$FuentesIngresoTableTableManager(
    _$AppDatabase db,
    $FuentesIngresoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuentesIngresoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuentesIngresoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuentesIngresoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int> montoEstimado = const Value.absent(),
                Value<FrecuenciaIngreso> frecuencia = const Value.absent(),
                Value<int?> diaPago = const Value.absent(),
                Value<DateTime?> proximaFecha = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuentesIngresoCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                montoEstimado: montoEstimado,
                frecuencia: frecuencia,
                diaPago: diaPago,
                proximaFecha: proximaFecha,
                cuentaId: cuentaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String nombre,
                Value<int> montoEstimado = const Value.absent(),
                required FrecuenciaIngreso frecuencia,
                Value<int?> diaPago = const Value.absent(),
                Value<DateTime?> proximaFecha = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuentesIngresoCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                nombre: nombre,
                montoEstimado: montoEstimado,
                frecuencia: frecuencia,
                diaPago: diaPago,
                proximaFecha: proximaFecha,
                cuentaId: cuentaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FuentesIngresoTable, FuenteIngreso>(table),
                  $$FuentesIngresoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({cuentaId = false, ingresosRecibidosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ingresosRecibidosRefs) db.ingresosRecibidos,
                  ],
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
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $$FuentesIngresoTableReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $$FuentesIngresoTableReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ingresosRecibidosRefs)
                        await $_getPrefetchedDataByColumns<
                          FuenteIngreso,
                          $FuentesIngresoTable,
                          IngresoRecibido,
                          $IngresosRecibidosTable
                        >(
                          currentTable: table,
                          referencedTable: $$FuentesIngresoTableReferences
                              ._ingresosRecibidosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FuentesIngresoTableReferences(
                                db,
                                table,
                                p0,
                              ).ingresosRecibidosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fuente_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FuentesIngresoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuentesIngresoTable,
      FuenteIngreso,
      $$FuentesIngresoTableFilterComposer,
      $$FuentesIngresoTableOrderingComposer,
      $$FuentesIngresoTableAnnotationComposer,
      $$FuentesIngresoTableCreateCompanionBuilder,
      $$FuentesIngresoTableUpdateCompanionBuilder,
      (FuenteIngreso, $$FuentesIngresoTableReferences),
      FuenteIngreso,
      PrefetchHooks Function({bool cuentaId, bool ingresosRecibidosRefs})
    >;
typedef $$IngresosRecibidosTableCreateCompanionBuilder =
    IngresosRecibidosCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required int monto,
      required DateTime fecha,
      required String cuentaId,
      Value<String?> fuenteId,
      Value<String?> nota,
      Value<int> rowid,
    });
typedef $$IngresosRecibidosTableUpdateCompanionBuilder =
    IngresosRecibidosCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> monto,
      Value<DateTime> fecha,
      Value<String> cuentaId,
      Value<String?> fuenteId,
      Value<String?> nota,
      Value<int> rowid,
    });

final class $$IngresosRecibidosTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $IngresosRecibidosTable,
          IngresoRecibido
        > {
  $$IngresosRecibidosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('ingresos_recibidos__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FuentesIngresoTable _fuenteIdTable(_$AppDatabase db) => db
      .fuentesIngreso
      .createAlias('ingresos_recibidos__fuente_id__fuentes_ingreso__id');

  $$FuentesIngresoTableProcessedTableManager? get fuenteId {
    final $_column = $_itemColumn<String>('fuente_id');
    if ($_column == null) return null;
    final manager = $$FuentesIngresoTableTableManager(
      $_db,
      $_db.fuentesIngreso,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fuenteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AsignacionesTable, List<Asignacion>>
  _asignacionesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.asignaciones,
    aliasName: 'ingresos_recibidos__id__asignaciones__ingreso_id',
  );

  $$AsignacionesTableProcessedTableManager get asignacionesRefs {
    final manager = $$AsignacionesTableTableManager(
      $_db,
      $_db.asignaciones,
    ).filter((f) => f.ingresoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_asignacionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IngresosRecibidosTableFilterComposer
    extends Composer<_$AppDatabase, $IngresosRecibidosTable> {
  $$IngresosRecibidosTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FuentesIngresoTableFilterComposer get fuenteId {
    final $$FuentesIngresoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fuenteId,
      referencedTable: $db.fuentesIngreso,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuentesIngresoTableFilterComposer(
            $db: $db,
            $table: $db.fuentesIngreso,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> asignacionesRefs(
    Expression<bool> Function($$AsignacionesTableFilterComposer f) f,
  ) {
    final $$AsignacionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asignaciones,
      getReferencedColumn: (t) => t.ingresoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsignacionesTableFilterComposer(
            $db: $db,
            $table: $db.asignaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngresosRecibidosTableOrderingComposer
    extends Composer<_$AppDatabase, $IngresosRecibidosTable> {
  $$IngresosRecibidosTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FuentesIngresoTableOrderingComposer get fuenteId {
    final $$FuentesIngresoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fuenteId,
      referencedTable: $db.fuentesIngreso,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuentesIngresoTableOrderingComposer(
            $db: $db,
            $table: $db.fuentesIngreso,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IngresosRecibidosTableAnnotationComposer
    extends Composer<_$AppDatabase, $IngresosRecibidosTable> {
  $$IngresosRecibidosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FuentesIngresoTableAnnotationComposer get fuenteId {
    final $$FuentesIngresoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fuenteId,
      referencedTable: $db.fuentesIngreso,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuentesIngresoTableAnnotationComposer(
            $db: $db,
            $table: $db.fuentesIngreso,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> asignacionesRefs<T extends Object>(
    Expression<T> Function($$AsignacionesTableAnnotationComposer a) f,
  ) {
    final $$AsignacionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asignaciones,
      getReferencedColumn: (t) => t.ingresoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsignacionesTableAnnotationComposer(
            $db: $db,
            $table: $db.asignaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngresosRecibidosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IngresosRecibidosTable,
          IngresoRecibido,
          $$IngresosRecibidosTableFilterComposer,
          $$IngresosRecibidosTableOrderingComposer,
          $$IngresosRecibidosTableAnnotationComposer,
          $$IngresosRecibidosTableCreateCompanionBuilder,
          $$IngresosRecibidosTableUpdateCompanionBuilder,
          (IngresoRecibido, $$IngresosRecibidosTableReferences),
          IngresoRecibido,
          PrefetchHooks Function({
            bool cuentaId,
            bool fuenteId,
            bool asignacionesRefs,
          })
        > {
  $$IngresosRecibidosTableTableManager(
    _$AppDatabase db,
    $IngresosRecibidosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IngresosRecibidosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IngresosRecibidosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IngresosRecibidosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> monto = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String> cuentaId = const Value.absent(),
                Value<String?> fuenteId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngresosRecibidosCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monto: monto,
                fecha: fecha,
                cuentaId: cuentaId,
                fuenteId: fuenteId,
                nota: nota,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required int monto,
                required DateTime fecha,
                required String cuentaId,
                Value<String?> fuenteId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngresosRecibidosCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monto: monto,
                fecha: fecha,
                cuentaId: cuentaId,
                fuenteId: fuenteId,
                nota: nota,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IngresosRecibidosTable, IngresoRecibido>(table),
                  $$IngresosRecibidosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({cuentaId = false, fuenteId = false, asignacionesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (asignacionesRefs) db.asignaciones,
                  ],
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
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $$IngresosRecibidosTableReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $$IngresosRecibidosTableReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (fuenteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fuenteId,
                            referencedTable: $$IngresosRecibidosTableReferences
                                ._fuenteIdTable(db),
                            referencedColumn: $$IngresosRecibidosTableReferences
                                ._fuenteIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (asignacionesRefs)
                        await $_getPrefetchedDataByColumns<
                          IngresoRecibido,
                          $IngresosRecibidosTable,
                          Asignacion,
                          $AsignacionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngresosRecibidosTableReferences
                              ._asignacionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngresosRecibidosTableReferences(
                                db,
                                table,
                                p0,
                              ).asignacionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ingreso_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IngresosRecibidosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IngresosRecibidosTable,
      IngresoRecibido,
      $$IngresosRecibidosTableFilterComposer,
      $$IngresosRecibidosTableOrderingComposer,
      $$IngresosRecibidosTableAnnotationComposer,
      $$IngresosRecibidosTableCreateCompanionBuilder,
      $$IngresosRecibidosTableUpdateCompanionBuilder,
      (IngresoRecibido, $$IngresosRecibidosTableReferences),
      IngresoRecibido,
      PrefetchHooks Function({
        bool cuentaId,
        bool fuenteId,
        bool asignacionesRefs,
      })
    >;
typedef $$GastosTableCreateCompanionBuilder = GastosCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required int monto,
  required DateTime fecha,
  required String cuentaId,
  Value<String?> categoriaId,
  Value<String?> nota,
  Value<String?> gastoFijoId,
  Value<String?> deudaId,
  Value<int> rowid,
});
typedef $$GastosTableUpdateCompanionBuilder = GastosCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> monto,
  Value<DateTime> fecha,
  Value<String> cuentaId,
  Value<String?> categoriaId,
  Value<String?> nota,
  Value<String?> gastoFijoId,
  Value<String?> deudaId,
  Value<int> rowid,
});

final class $$GastosTableReferences
    extends BaseReferences<_$AppDatabase, $GastosTable, Gasto> {
  $$GastosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('gastos__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('gastos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GastosFijosTable _gastoFijoIdTable(_$AppDatabase db) =>
      db.gastosFijos.createAlias('gastos__gasto_fijo_id__gastos_fijos__id');

  $$GastosFijosTableProcessedTableManager? get gastoFijoId {
    final $_column = $_itemColumn<String>('gasto_fijo_id');
    if ($_column == null) return null;
    final manager = $$GastosFijosTableTableManager(
      $_db,
      $_db.gastosFijos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gastoFijoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DeudasTable _deudaIdTable(_$AppDatabase db) =>
      db.deudas.createAlias('gastos__deuda_id__deudas__id');

  $$DeudasTableProcessedTableManager? get deudaId {
    final $_column = $_itemColumn<String>('deuda_id');
    if ($_column == null) return null;
    final manager = $$DeudasTableTableManager(
      $_db,
      $_db.deudas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deudaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GastosTableFilterComposer
    extends Composer<_$AppDatabase, $GastosTable> {
  $$GastosTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GastosFijosTableFilterComposer get gastoFijoId {
    final $$GastosFijosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gastoFijoId,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableFilterComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeudasTableFilterComposer get deudaId {
    final $$DeudasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deudaId,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableFilterComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GastosTableOrderingComposer
    extends Composer<_$AppDatabase, $GastosTable> {
  $$GastosTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GastosFijosTableOrderingComposer get gastoFijoId {
    final $$GastosFijosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gastoFijoId,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableOrderingComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeudasTableOrderingComposer get deudaId {
    final $$DeudasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deudaId,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableOrderingComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GastosTableAnnotationComposer
    extends Composer<_$AppDatabase, $GastosTable> {
  $$GastosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GastosFijosTableAnnotationComposer get gastoFijoId {
    final $$GastosFijosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gastoFijoId,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeudasTableAnnotationComposer get deudaId {
    final $$DeudasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deudaId,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableAnnotationComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GastosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GastosTable,
          Gasto,
          $$GastosTableFilterComposer,
          $$GastosTableOrderingComposer,
          $$GastosTableAnnotationComposer,
          $$GastosTableCreateCompanionBuilder,
          $$GastosTableUpdateCompanionBuilder,
          (Gasto, $$GastosTableReferences),
          Gasto,
          PrefetchHooks Function({
            bool cuentaId,
            bool categoriaId,
            bool gastoFijoId,
            bool deudaId,
          })
        > {
  $$GastosTableTableManager(_$AppDatabase db, $GastosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GastosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GastosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GastosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> monto = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String> cuentaId = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> gastoFijoId = const Value.absent(),
                Value<String?> deudaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GastosCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monto: monto,
                fecha: fecha,
                cuentaId: cuentaId,
                categoriaId: categoriaId,
                nota: nota,
                gastoFijoId: gastoFijoId,
                deudaId: deudaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required int monto,
                required DateTime fecha,
                required String cuentaId,
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> gastoFijoId = const Value.absent(),
                Value<String?> deudaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GastosCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monto: monto,
                fecha: fecha,
                cuentaId: cuentaId,
                categoriaId: categoriaId,
                nota: nota,
                gastoFijoId: gastoFijoId,
                deudaId: deudaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GastosTable, Gasto>(table),
                  $$GastosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cuentaId = false,
                categoriaId = false,
                gastoFijoId = false,
                deudaId = false,
              }) {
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
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $$GastosTableReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $$GastosTableReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$GastosTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$GastosTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (gastoFijoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.gastoFijoId,
                            referencedTable: $$GastosTableReferences
                                ._gastoFijoIdTable(db),
                            referencedColumn: $$GastosTableReferences
                                ._gastoFijoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (deudaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deudaId,
                            referencedTable: $$GastosTableReferences
                                ._deudaIdTable(db),
                            referencedColumn: $$GastosTableReferences
                                ._deudaIdTable(db)
                                .id,
                          ) as T;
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

typedef $$GastosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GastosTable,
      Gasto,
      $$GastosTableFilterComposer,
      $$GastosTableOrderingComposer,
      $$GastosTableAnnotationComposer,
      $$GastosTableCreateCompanionBuilder,
      $$GastosTableUpdateCompanionBuilder,
      (Gasto, $$GastosTableReferences),
      Gasto,
      PrefetchHooks Function({
        bool cuentaId,
        bool categoriaId,
        bool gastoFijoId,
        bool deudaId,
      })
    >;
typedef $$AsignacionesTableCreateCompanionBuilder =
    AsignacionesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String ingresoId,
      required TipoAsignacion tipo,
      Value<String?> gastoFijoId,
      Value<String?> deudaId,
      Value<DateTime?> vencimiento,
      required int monto,
      Value<int> rowid,
    });
typedef $$AsignacionesTableUpdateCompanionBuilder =
    AsignacionesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> ingresoId,
      Value<TipoAsignacion> tipo,
      Value<String?> gastoFijoId,
      Value<String?> deudaId,
      Value<DateTime?> vencimiento,
      Value<int> monto,
      Value<int> rowid,
    });

final class $$AsignacionesTableReferences
    extends BaseReferences<_$AppDatabase, $AsignacionesTable, Asignacion> {
  $$AsignacionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IngresosRecibidosTable _ingresoIdTable(_$AppDatabase db) => db
      .ingresosRecibidos
      .createAlias('asignaciones__ingreso_id__ingresos_recibidos__id');

  $$IngresosRecibidosTableProcessedTableManager get ingresoId {
    final $_column = $_itemColumn<String>('ingreso_id')!;

    final manager = $$IngresosRecibidosTableTableManager(
      $_db,
      $_db.ingresosRecibidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ingresoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GastosFijosTable _gastoFijoIdTable(_$AppDatabase db) => db.gastosFijos
      .createAlias('asignaciones__gasto_fijo_id__gastos_fijos__id');

  $$GastosFijosTableProcessedTableManager? get gastoFijoId {
    final $_column = $_itemColumn<String>('gasto_fijo_id');
    if ($_column == null) return null;
    final manager = $$GastosFijosTableTableManager(
      $_db,
      $_db.gastosFijos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gastoFijoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DeudasTable _deudaIdTable(_$AppDatabase db) =>
      db.deudas.createAlias('asignaciones__deuda_id__deudas__id');

  $$DeudasTableProcessedTableManager? get deudaId {
    final $_column = $_itemColumn<String>('deuda_id');
    if ($_column == null) return null;
    final manager = $$DeudasTableTableManager(
      $_db,
      $_db.deudas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deudaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AsignacionesTableFilterComposer
    extends Composer<_$AppDatabase, $AsignacionesTable> {
  $$AsignacionesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoAsignacion, TipoAsignacion, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get vencimiento => $composableBuilder(
    column: $table.vencimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  $$IngresosRecibidosTableFilterComposer get ingresoId {
    final $$IngresosRecibidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingresoId,
      referencedTable: $db.ingresosRecibidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngresosRecibidosTableFilterComposer(
            $db: $db,
            $table: $db.ingresosRecibidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GastosFijosTableFilterComposer get gastoFijoId {
    final $$GastosFijosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gastoFijoId,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableFilterComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeudasTableFilterComposer get deudaId {
    final $$DeudasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deudaId,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableFilterComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsignacionesTableOrderingComposer
    extends Composer<_$AppDatabase, $AsignacionesTable> {
  $$AsignacionesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get vencimiento => $composableBuilder(
    column: $table.vencimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  $$IngresosRecibidosTableOrderingComposer get ingresoId {
    final $$IngresosRecibidosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingresoId,
      referencedTable: $db.ingresosRecibidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngresosRecibidosTableOrderingComposer(
            $db: $db,
            $table: $db.ingresosRecibidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GastosFijosTableOrderingComposer get gastoFijoId {
    final $$GastosFijosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gastoFijoId,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableOrderingComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeudasTableOrderingComposer get deudaId {
    final $$DeudasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deudaId,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableOrderingComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsignacionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AsignacionesTable> {
  $$AsignacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoAsignacion, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<DateTime> get vencimiento => $composableBuilder(
    column: $table.vencimiento,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  $$IngresosRecibidosTableAnnotationComposer get ingresoId {
    final $$IngresosRecibidosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.ingresoId,
          referencedTable: $db.ingresosRecibidos,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$IngresosRecibidosTableAnnotationComposer(
                $db: $db,
                $table: $db.ingresosRecibidos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$GastosFijosTableAnnotationComposer get gastoFijoId {
    final $$GastosFijosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gastoFijoId,
      referencedTable: $db.gastosFijos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GastosFijosTableAnnotationComposer(
            $db: $db,
            $table: $db.gastosFijos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeudasTableAnnotationComposer get deudaId {
    final $$DeudasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deudaId,
      referencedTable: $db.deudas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeudasTableAnnotationComposer(
            $db: $db,
            $table: $db.deudas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsignacionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AsignacionesTable,
          Asignacion,
          $$AsignacionesTableFilterComposer,
          $$AsignacionesTableOrderingComposer,
          $$AsignacionesTableAnnotationComposer,
          $$AsignacionesTableCreateCompanionBuilder,
          $$AsignacionesTableUpdateCompanionBuilder,
          (Asignacion, $$AsignacionesTableReferences),
          Asignacion,
          PrefetchHooks Function({
            bool ingresoId,
            bool gastoFijoId,
            bool deudaId,
          })
        > {
  $$AsignacionesTableTableManager(_$AppDatabase db, $AsignacionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AsignacionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AsignacionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AsignacionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> ingresoId = const Value.absent(),
                Value<TipoAsignacion> tipo = const Value.absent(),
                Value<String?> gastoFijoId = const Value.absent(),
                Value<String?> deudaId = const Value.absent(),
                Value<DateTime?> vencimiento = const Value.absent(),
                Value<int> monto = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AsignacionesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ingresoId: ingresoId,
                tipo: tipo,
                gastoFijoId: gastoFijoId,
                deudaId: deudaId,
                vencimiento: vencimiento,
                monto: monto,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String ingresoId,
                required TipoAsignacion tipo,
                Value<String?> gastoFijoId = const Value.absent(),
                Value<String?> deudaId = const Value.absent(),
                Value<DateTime?> vencimiento = const Value.absent(),
                required int monto,
                Value<int> rowid = const Value.absent(),
              }) => AsignacionesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ingresoId: ingresoId,
                tipo: tipo,
                gastoFijoId: gastoFijoId,
                deudaId: deudaId,
                vencimiento: vencimiento,
                monto: monto,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AsignacionesTable, Asignacion>(table),
                  $$AsignacionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({ingresoId = false, gastoFijoId = false, deudaId = false}) {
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
                        if (ingresoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ingresoId,
                            referencedTable: $$AsignacionesTableReferences
                                ._ingresoIdTable(db),
                            referencedColumn: $$AsignacionesTableReferences
                                ._ingresoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (gastoFijoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.gastoFijoId,
                            referencedTable: $$AsignacionesTableReferences
                                ._gastoFijoIdTable(db),
                            referencedColumn: $$AsignacionesTableReferences
                                ._gastoFijoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (deudaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deudaId,
                            referencedTable: $$AsignacionesTableReferences
                                ._deudaIdTable(db),
                            referencedColumn: $$AsignacionesTableReferences
                                ._deudaIdTable(db)
                                .id,
                          ) as T;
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

typedef $$AsignacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AsignacionesTable,
      Asignacion,
      $$AsignacionesTableFilterComposer,
      $$AsignacionesTableOrderingComposer,
      $$AsignacionesTableAnnotationComposer,
      $$AsignacionesTableCreateCompanionBuilder,
      $$AsignacionesTableUpdateCompanionBuilder,
      (Asignacion, $$AsignacionesTableReferences),
      Asignacion,
      PrefetchHooks Function({bool ingresoId, bool gastoFijoId, bool deudaId})
    >;
typedef $$TransferenciasTableCreateCompanionBuilder =
    TransferenciasCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String origenId,
      required String destinoId,
      required int monto,
      required DateTime fecha,
      Value<String?> nota,
      Value<int> rowid,
    });
typedef $$TransferenciasTableUpdateCompanionBuilder =
    TransferenciasCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> origenId,
      Value<String> destinoId,
      Value<int> monto,
      Value<DateTime> fecha,
      Value<String?> nota,
      Value<int> rowid,
    });

final class $$TransferenciasTableReferences
    extends BaseReferences<_$AppDatabase, $TransferenciasTable, Transferencia> {
  $$TransferenciasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CuentasTable _origenIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('transferencias__origen_id__cuentas__id');

  $$CuentasTableProcessedTableManager get origenId {
    final $_column = $_itemColumn<String>('origen_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_origenIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CuentasTable _destinoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('transferencias__destino_id__cuentas__id');

  $$CuentasTableProcessedTableManager get destinoId {
    final $_column = $_itemColumn<String>('destino_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransferenciasTableFilterComposer
    extends Composer<_$AppDatabase, $TransferenciasTable> {
  $$TransferenciasTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get origenId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get destinoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransferenciasTableOrderingComposer
    extends Composer<_$AppDatabase, $TransferenciasTable> {
  $$TransferenciasTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get origenId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get destinoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransferenciasTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransferenciasTable> {
  $$TransferenciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$CuentasTableAnnotationComposer get origenId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get destinoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransferenciasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransferenciasTable,
          Transferencia,
          $$TransferenciasTableFilterComposer,
          $$TransferenciasTableOrderingComposer,
          $$TransferenciasTableAnnotationComposer,
          $$TransferenciasTableCreateCompanionBuilder,
          $$TransferenciasTableUpdateCompanionBuilder,
          (Transferencia, $$TransferenciasTableReferences),
          Transferencia,
          PrefetchHooks Function({bool origenId, bool destinoId})
        > {
  $$TransferenciasTableTableManager(
    _$AppDatabase db,
    $TransferenciasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransferenciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransferenciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransferenciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> origenId = const Value.absent(),
                Value<String> destinoId = const Value.absent(),
                Value<int> monto = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransferenciasCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                origenId: origenId,
                destinoId: destinoId,
                monto: monto,
                fecha: fecha,
                nota: nota,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String origenId,
                required String destinoId,
                required int monto,
                required DateTime fecha,
                Value<String?> nota = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransferenciasCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                origenId: origenId,
                destinoId: destinoId,
                monto: monto,
                fecha: fecha,
                nota: nota,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransferenciasTable, Transferencia>(table),
                  $$TransferenciasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({origenId = false, destinoId = false}) {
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
                    if (origenId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.origenId,
                        referencedTable: $$TransferenciasTableReferences
                            ._origenIdTable(db),
                        referencedColumn: $$TransferenciasTableReferences
                            ._origenIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (destinoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.destinoId,
                        referencedTable: $$TransferenciasTableReferences
                            ._destinoIdTable(db),
                        referencedColumn: $$TransferenciasTableReferences
                            ._destinoIdTable(db)
                            .id,
                      ) as T;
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

typedef $$TransferenciasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransferenciasTable,
      Transferencia,
      $$TransferenciasTableFilterComposer,
      $$TransferenciasTableOrderingComposer,
      $$TransferenciasTableAnnotationComposer,
      $$TransferenciasTableCreateCompanionBuilder,
      $$TransferenciasTableUpdateCompanionBuilder,
      (Transferencia, $$TransferenciasTableReferences),
      Transferencia,
      PrefetchHooks Function({bool origenId, bool destinoId})
    >;
typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<EstrategiaDeuda> estrategia,
  Value<int> paraVivir,
  Value<int> metaFondo,
  Value<String?> cuentaFondoId,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<EstrategiaDeuda> estrategia,
  Value<int> paraVivir,
  Value<int> metaFondo,
  Value<String?> cuentaFondoId,
  Value<int> rowid,
});

final class $$AjustesTableReferences
    extends BaseReferences<_$AppDatabase, $AjustesTable, Ajuste> {
  $$AjustesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CuentasTable _cuentaFondoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('ajustes__cuenta_fondo_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaFondoId {
    final $_column = $_itemColumn<String>('cuenta_fondo_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaFondoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AjustesTableFilterComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstrategiaDeuda, EstrategiaDeuda, String>
  get estrategia => $composableBuilder(
    column: $table.estrategia,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get paraVivir => $composableBuilder(
    column: $table.paraVivir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metaFondo => $composableBuilder(
    column: $table.metaFondo,
    builder: (column) => ColumnFilters(column),
  );

  $$CuentasTableFilterComposer get cuentaFondoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaFondoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AjustesTableOrderingComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estrategia => $composableBuilder(
    column: $table.estrategia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paraVivir => $composableBuilder(
    column: $table.paraVivir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metaFondo => $composableBuilder(
    column: $table.metaFondo,
    builder: (column) => ColumnOrderings(column),
  );

  $$CuentasTableOrderingComposer get cuentaFondoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaFondoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstrategiaDeuda, String> get estrategia =>
      $composableBuilder(
        column: $table.estrategia,
        builder: (column) => column,
      );

  GeneratedColumn<int> get paraVivir =>
      $composableBuilder(column: $table.paraVivir, builder: (column) => column);

  GeneratedColumn<int> get metaFondo =>
      $composableBuilder(column: $table.metaFondo, builder: (column) => column);

  $$CuentasTableAnnotationComposer get cuentaFondoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaFondoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AjustesTable,
          Ajuste,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (Ajuste, $$AjustesTableReferences),
          Ajuste,
          PrefetchHooks Function({bool cuentaFondoId})
        > {
  $$AjustesTableTableManager(_$AppDatabase db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<EstrategiaDeuda> estrategia = const Value.absent(),
                Value<int> paraVivir = const Value.absent(),
                Value<int> metaFondo = const Value.absent(),
                Value<String?> cuentaFondoId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                estrategia: estrategia,
                paraVivir: paraVivir,
                metaFondo: metaFondo,
                cuentaFondoId: cuentaFondoId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<EstrategiaDeuda> estrategia = const Value.absent(),
                Value<int> paraVivir = const Value.absent(),
                Value<int> metaFondo = const Value.absent(),
                Value<String?> cuentaFondoId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                estrategia: estrategia,
                paraVivir: paraVivir,
                metaFondo: metaFondo,
                cuentaFondoId: cuentaFondoId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, Ajuste>(table),
                  $$AjustesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cuentaFondoId = false}) {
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
                    if (cuentaFondoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cuentaFondoId,
                        referencedTable: $$AjustesTableReferences
                            ._cuentaFondoIdTable(db),
                        referencedColumn: $$AjustesTableReferences
                            ._cuentaFondoIdTable(db)
                            .id,
                      ) as T;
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

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AjustesTable,
      Ajuste,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (Ajuste, $$AjustesTableReferences),
      Ajuste,
      PrefetchHooks Function({bool cuentaFondoId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CuentasTableTableManager get cuentas =>
      $$CuentasTableTableManager(_db, _db.cuentas);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$DeudasTableTableManager get deudas =>
      $$DeudasTableTableManager(_db, _db.deudas);
  $$GastosFijosTableTableManager get gastosFijos =>
      $$GastosFijosTableTableManager(_db, _db.gastosFijos);
  $$FuentesIngresoTableTableManager get fuentesIngreso =>
      $$FuentesIngresoTableTableManager(_db, _db.fuentesIngreso);
  $$IngresosRecibidosTableTableManager get ingresosRecibidos =>
      $$IngresosRecibidosTableTableManager(_db, _db.ingresosRecibidos);
  $$GastosTableTableManager get gastos =>
      $$GastosTableTableManager(_db, _db.gastos);
  $$AsignacionesTableTableManager get asignaciones =>
      $$AsignacionesTableTableManager(_db, _db.asignaciones);
  $$TransferenciasTableTableManager get transferencias =>
      $$TransferenciasTableTableManager(_db, _db.transferencias);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
}
