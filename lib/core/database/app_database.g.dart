// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SyncOperationsTable extends SyncOperations
    with TableInfo<$SyncOperationsTable, SyncOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opTypeMeta = const VerificationMeta('opType');
  @override
  late final GeneratedColumn<String> opType = GeneratedColumn<String>(
    'op_type',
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
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dependsOnMeta = const VerificationMeta(
    'dependsOn',
  );
  @override
  late final GeneratedColumn<String> dependsOn = GeneratedColumn<String>(
    'depends_on',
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
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<int> nextAttemptAt = GeneratedColumn<int>(
    'next_attempt_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leaseUntilMeta = const VerificationMeta(
    'leaseUntil',
  );
  @override
  late final GeneratedColumn<int> leaseUntil = GeneratedColumn<int>(
    'lease_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMessageMeta = const VerificationMeta(
    'lastErrorMessage',
  );
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
    'last_error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverSnapshotJsonMeta =
      const VerificationMeta('serverSnapshotJson');
  @override
  late final GeneratedColumn<String> serverSnapshotJson =
      GeneratedColumn<String>(
        'server_snapshot_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    opType,
    payload,
    baseVersion,
    dependsOn,
    status,
    attempts,
    nextAttemptAt,
    leaseUntil,
    lastErrorCode,
    lastErrorMessage,
    serverSnapshotJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op_type')) {
      context.handle(
        _opTypeMeta,
        opType.isAcceptableOrUnknown(data['op_type']!, _opTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_opTypeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    if (data.containsKey('depends_on')) {
      context.handle(
        _dependsOnMeta,
        dependsOn.isAcceptableOrUnknown(data['depends_on']!, _dependsOnMeta),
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
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextAttemptAtMeta);
    }
    if (data.containsKey('lease_until')) {
      context.handle(
        _leaseUntilMeta,
        leaseUntil.isAcceptableOrUnknown(data['lease_until']!, _leaseUntilMeta),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('last_error_message')) {
      context.handle(
        _lastErrorMessageMeta,
        lastErrorMessage.isAcceptableOrUnknown(
          data['last_error_message']!,
          _lastErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('server_snapshot_json')) {
      context.handle(
        _serverSnapshotJsonMeta,
        serverSnapshotJson.isAcceptableOrUnknown(
          data['server_snapshot_json']!,
          _serverSnapshotJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOperation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      opType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_type'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      ),
      dependsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}depends_on'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_attempt_at'],
      )!,
      leaseUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lease_until'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      lastErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_message'],
      ),
      serverSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_snapshot_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncOperationsTable createAlias(String alias) {
    return $SyncOperationsTable(attachedDatabase, alias);
  }
}

class SyncOperation extends DataClass implements Insertable<SyncOperation> {
  final String id;
  final String entityType;
  final String entityId;
  final String opType;
  final String payload;
  final int? baseVersion;
  final String? dependsOn;
  final String status;
  final int attempts;
  final int nextAttemptAt;
  final int? leaseUntil;
  final String? lastErrorCode;
  final String? lastErrorMessage;
  final String? serverSnapshotJson;
  final int createdAt;
  const SyncOperation({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.opType,
    required this.payload,
    this.baseVersion,
    this.dependsOn,
    required this.status,
    required this.attempts,
    required this.nextAttemptAt,
    this.leaseUntil,
    this.lastErrorCode,
    this.lastErrorMessage,
    this.serverSnapshotJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['op_type'] = Variable<String>(opType);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<int>(baseVersion);
    }
    if (!nullToAbsent || dependsOn != null) {
      map['depends_on'] = Variable<String>(dependsOn);
    }
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    map['next_attempt_at'] = Variable<int>(nextAttemptAt);
    if (!nullToAbsent || leaseUntil != null) {
      map['lease_until'] = Variable<int>(leaseUntil);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    if (!nullToAbsent || lastErrorMessage != null) {
      map['last_error_message'] = Variable<String>(lastErrorMessage);
    }
    if (!nullToAbsent || serverSnapshotJson != null) {
      map['server_snapshot_json'] = Variable<String>(serverSnapshotJson);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SyncOperationsCompanion toCompanion(bool nullToAbsent) {
    return SyncOperationsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      opType: Value(opType),
      payload: Value(payload),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      dependsOn: dependsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(dependsOn),
      status: Value(status),
      attempts: Value(attempts),
      nextAttemptAt: Value(nextAttemptAt),
      leaseUntil: leaseUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(leaseUntil),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      lastErrorMessage: lastErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorMessage),
      serverSnapshotJson: serverSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(serverSnapshotJson),
      createdAt: Value(createdAt),
    );
  }

  factory SyncOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOperation(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      opType: serializer.fromJson<String>(json['opType']),
      payload: serializer.fromJson<String>(json['payload']),
      baseVersion: serializer.fromJson<int?>(json['baseVersion']),
      dependsOn: serializer.fromJson<String?>(json['dependsOn']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<int>(json['nextAttemptAt']),
      leaseUntil: serializer.fromJson<int?>(json['leaseUntil']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      lastErrorMessage: serializer.fromJson<String?>(json['lastErrorMessage']),
      serverSnapshotJson: serializer.fromJson<String?>(
        json['serverSnapshotJson'],
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'opType': serializer.toJson<String>(opType),
      'payload': serializer.toJson<String>(payload),
      'baseVersion': serializer.toJson<int?>(baseVersion),
      'dependsOn': serializer.toJson<String?>(dependsOn),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<int>(nextAttemptAt),
      'leaseUntil': serializer.toJson<int?>(leaseUntil),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'lastErrorMessage': serializer.toJson<String?>(lastErrorMessage),
      'serverSnapshotJson': serializer.toJson<String?>(serverSnapshotJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SyncOperation copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? opType,
    String? payload,
    Value<int?> baseVersion = const Value.absent(),
    Value<String?> dependsOn = const Value.absent(),
    String? status,
    int? attempts,
    int? nextAttemptAt,
    Value<int?> leaseUntil = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    Value<String?> lastErrorMessage = const Value.absent(),
    Value<String?> serverSnapshotJson = const Value.absent(),
    int? createdAt,
  }) => SyncOperation(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    opType: opType ?? this.opType,
    payload: payload ?? this.payload,
    baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
    dependsOn: dependsOn.present ? dependsOn.value : this.dependsOn,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    leaseUntil: leaseUntil.present ? leaseUntil.value : this.leaseUntil,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    lastErrorMessage: lastErrorMessage.present
        ? lastErrorMessage.value
        : this.lastErrorMessage,
    serverSnapshotJson: serverSnapshotJson.present
        ? serverSnapshotJson.value
        : this.serverSnapshotJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncOperation copyWithCompanion(SyncOperationsCompanion data) {
    return SyncOperation(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      opType: data.opType.present ? data.opType.value : this.opType,
      payload: data.payload.present ? data.payload.value : this.payload,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      dependsOn: data.dependsOn.present ? data.dependsOn.value : this.dependsOn,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      leaseUntil: data.leaseUntil.present
          ? data.leaseUntil.value
          : this.leaseUntil,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      lastErrorMessage: data.lastErrorMessage.present
          ? data.lastErrorMessage.value
          : this.lastErrorMessage,
      serverSnapshotJson: data.serverSnapshotJson.present
          ? data.serverSnapshotJson.value
          : this.serverSnapshotJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOperation(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('opType: $opType, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('dependsOn: $dependsOn, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('leaseUntil: $leaseUntil, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('serverSnapshotJson: $serverSnapshotJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    opType,
    payload,
    baseVersion,
    dependsOn,
    status,
    attempts,
    nextAttemptAt,
    leaseUntil,
    lastErrorCode,
    lastErrorMessage,
    serverSnapshotJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOperation &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.opType == this.opType &&
          other.payload == this.payload &&
          other.baseVersion == this.baseVersion &&
          other.dependsOn == this.dependsOn &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.leaseUntil == this.leaseUntil &&
          other.lastErrorCode == this.lastErrorCode &&
          other.lastErrorMessage == this.lastErrorMessage &&
          other.serverSnapshotJson == this.serverSnapshotJson &&
          other.createdAt == this.createdAt);
}

class SyncOperationsCompanion extends UpdateCompanion<SyncOperation> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> opType;
  final Value<String> payload;
  final Value<int?> baseVersion;
  final Value<String?> dependsOn;
  final Value<String> status;
  final Value<int> attempts;
  final Value<int> nextAttemptAt;
  final Value<int?> leaseUntil;
  final Value<String?> lastErrorCode;
  final Value<String?> lastErrorMessage;
  final Value<String?> serverSnapshotJson;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SyncOperationsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.opType = const Value.absent(),
    this.payload = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.dependsOn = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.leaseUntil = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.serverSnapshotJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOperationsCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String opType,
    required String payload,
    this.baseVersion = const Value.absent(),
    this.dependsOn = const Value.absent(),
    required String status,
    this.attempts = const Value.absent(),
    required int nextAttemptAt,
    this.leaseUntil = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.serverSnapshotJson = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       opType = Value(opType),
       payload = Value(payload),
       status = Value(status),
       nextAttemptAt = Value(nextAttemptAt),
       createdAt = Value(createdAt);
  static Insertable<SyncOperation> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? opType,
    Expression<String>? payload,
    Expression<int>? baseVersion,
    Expression<String>? dependsOn,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<int>? nextAttemptAt,
    Expression<int>? leaseUntil,
    Expression<String>? lastErrorCode,
    Expression<String>? lastErrorMessage,
    Expression<String>? serverSnapshotJson,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (opType != null) 'op_type': opType,
      if (payload != null) 'payload': payload,
      if (baseVersion != null) 'base_version': baseVersion,
      if (dependsOn != null) 'depends_on': dependsOn,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (leaseUntil != null) 'lease_until': leaseUntil,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (lastErrorMessage != null) 'last_error_message': lastErrorMessage,
      if (serverSnapshotJson != null)
        'server_snapshot_json': serverSnapshotJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOperationsCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? opType,
    Value<String>? payload,
    Value<int?>? baseVersion,
    Value<String?>? dependsOn,
    Value<String>? status,
    Value<int>? attempts,
    Value<int>? nextAttemptAt,
    Value<int?>? leaseUntil,
    Value<String?>? lastErrorCode,
    Value<String?>? lastErrorMessage,
    Value<String?>? serverSnapshotJson,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SyncOperationsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      opType: opType ?? this.opType,
      payload: payload ?? this.payload,
      baseVersion: baseVersion ?? this.baseVersion,
      dependsOn: dependsOn ?? this.dependsOn,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      leaseUntil: leaseUntil ?? this.leaseUntil,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      serverSnapshotJson: serverSnapshotJson ?? this.serverSnapshotJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (opType.present) {
      map['op_type'] = Variable<String>(opType.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (dependsOn.present) {
      map['depends_on'] = Variable<String>(dependsOn.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt.value);
    }
    if (leaseUntil.present) {
      map['lease_until'] = Variable<int>(leaseUntil.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (lastErrorMessage.present) {
      map['last_error_message'] = Variable<String>(lastErrorMessage.value);
    }
    if (serverSnapshotJson.present) {
      map['server_snapshot_json'] = Variable<String>(serverSnapshotJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOperationsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('opType: $opType, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('dependsOn: $dependsOn, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('leaseUntil: $leaseUntil, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('serverSnapshotJson: $serverSnapshotJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FileBlobsTable extends FileBlobs
    with TableInfo<$FileBlobsTable, FileBlob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileBlobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalPathMeta = const VerificationMeta(
    'originalPath',
  );
  @override
  late final GeneratedColumn<String> originalPath = GeneratedColumn<String>(
    'original_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadPathMeta = const VerificationMeta(
    'uploadPath',
  );
  @override
  late final GeneratedColumn<String> uploadPath = GeneratedColumn<String>(
    'upload_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadSha256Meta = const VerificationMeta(
    'uploadSha256',
  );
  @override
  late final GeneratedColumn<String> uploadSha256 = GeneratedColumn<String>(
    'upload_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preserveOriginalMeta = const VerificationMeta(
    'preserveOriginal',
  );
  @override
  late final GeneratedColumn<bool> preserveOriginal = GeneratedColumn<bool>(
    'preserve_original',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("preserve_original" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cleanupAfterMeta = const VerificationMeta(
    'cleanupAfter',
  );
  @override
  late final GeneratedColumn<int> cleanupAfter = GeneratedColumn<int>(
    'cleanup_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    originalPath,
    uploadPath,
    sha256,
    uploadSha256,
    sizeBytes,
    mimeType,
    preserveOriginal,
    state,
    cleanupAfter,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_blobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<FileBlob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('original_path')) {
      context.handle(
        _originalPathMeta,
        originalPath.isAcceptableOrUnknown(
          data['original_path']!,
          _originalPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalPathMeta);
    }
    if (data.containsKey('upload_path')) {
      context.handle(
        _uploadPathMeta,
        uploadPath.isAcceptableOrUnknown(data['upload_path']!, _uploadPathMeta),
      );
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('upload_sha256')) {
      context.handle(
        _uploadSha256Meta,
        uploadSha256.isAcceptableOrUnknown(
          data['upload_sha256']!,
          _uploadSha256Meta,
        ),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('preserve_original')) {
      context.handle(
        _preserveOriginalMeta,
        preserveOriginal.isAcceptableOrUnknown(
          data['preserve_original']!,
          _preserveOriginalMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('cleanup_after')) {
      context.handle(
        _cleanupAfterMeta,
        cleanupAfter.isAcceptableOrUnknown(
          data['cleanup_after']!,
          _cleanupAfterMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FileBlob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileBlob(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      originalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_path'],
      )!,
      uploadPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_path'],
      ),
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      uploadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_sha256'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      preserveOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}preserve_original'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      cleanupAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cleanup_after'],
      ),
    );
  }

  @override
  $FileBlobsTable createAlias(String alias) {
    return $FileBlobsTable(attachedDatabase, alias);
  }
}

class FileBlob extends DataClass implements Insertable<FileBlob> {
  final String id;
  final String originalPath;
  final String? uploadPath;
  final String sha256;
  final String? uploadSha256;
  final int sizeBytes;
  final String mimeType;
  final bool preserveOriginal;
  final String state;
  final int? cleanupAfter;
  const FileBlob({
    required this.id,
    required this.originalPath,
    this.uploadPath,
    required this.sha256,
    this.uploadSha256,
    required this.sizeBytes,
    required this.mimeType,
    required this.preserveOriginal,
    required this.state,
    this.cleanupAfter,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['original_path'] = Variable<String>(originalPath);
    if (!nullToAbsent || uploadPath != null) {
      map['upload_path'] = Variable<String>(uploadPath);
    }
    map['sha256'] = Variable<String>(sha256);
    if (!nullToAbsent || uploadSha256 != null) {
      map['upload_sha256'] = Variable<String>(uploadSha256);
    }
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['mime_type'] = Variable<String>(mimeType);
    map['preserve_original'] = Variable<bool>(preserveOriginal);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || cleanupAfter != null) {
      map['cleanup_after'] = Variable<int>(cleanupAfter);
    }
    return map;
  }

  FileBlobsCompanion toCompanion(bool nullToAbsent) {
    return FileBlobsCompanion(
      id: Value(id),
      originalPath: Value(originalPath),
      uploadPath: uploadPath == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadPath),
      sha256: Value(sha256),
      uploadSha256: uploadSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadSha256),
      sizeBytes: Value(sizeBytes),
      mimeType: Value(mimeType),
      preserveOriginal: Value(preserveOriginal),
      state: Value(state),
      cleanupAfter: cleanupAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(cleanupAfter),
    );
  }

  factory FileBlob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileBlob(
      id: serializer.fromJson<String>(json['id']),
      originalPath: serializer.fromJson<String>(json['originalPath']),
      uploadPath: serializer.fromJson<String?>(json['uploadPath']),
      sha256: serializer.fromJson<String>(json['sha256']),
      uploadSha256: serializer.fromJson<String?>(json['uploadSha256']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      preserveOriginal: serializer.fromJson<bool>(json['preserveOriginal']),
      state: serializer.fromJson<String>(json['state']),
      cleanupAfter: serializer.fromJson<int?>(json['cleanupAfter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'originalPath': serializer.toJson<String>(originalPath),
      'uploadPath': serializer.toJson<String?>(uploadPath),
      'sha256': serializer.toJson<String>(sha256),
      'uploadSha256': serializer.toJson<String?>(uploadSha256),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'mimeType': serializer.toJson<String>(mimeType),
      'preserveOriginal': serializer.toJson<bool>(preserveOriginal),
      'state': serializer.toJson<String>(state),
      'cleanupAfter': serializer.toJson<int?>(cleanupAfter),
    };
  }

  FileBlob copyWith({
    String? id,
    String? originalPath,
    Value<String?> uploadPath = const Value.absent(),
    String? sha256,
    Value<String?> uploadSha256 = const Value.absent(),
    int? sizeBytes,
    String? mimeType,
    bool? preserveOriginal,
    String? state,
    Value<int?> cleanupAfter = const Value.absent(),
  }) => FileBlob(
    id: id ?? this.id,
    originalPath: originalPath ?? this.originalPath,
    uploadPath: uploadPath.present ? uploadPath.value : this.uploadPath,
    sha256: sha256 ?? this.sha256,
    uploadSha256: uploadSha256.present ? uploadSha256.value : this.uploadSha256,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    mimeType: mimeType ?? this.mimeType,
    preserveOriginal: preserveOriginal ?? this.preserveOriginal,
    state: state ?? this.state,
    cleanupAfter: cleanupAfter.present ? cleanupAfter.value : this.cleanupAfter,
  );
  FileBlob copyWithCompanion(FileBlobsCompanion data) {
    return FileBlob(
      id: data.id.present ? data.id.value : this.id,
      originalPath: data.originalPath.present
          ? data.originalPath.value
          : this.originalPath,
      uploadPath: data.uploadPath.present
          ? data.uploadPath.value
          : this.uploadPath,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      uploadSha256: data.uploadSha256.present
          ? data.uploadSha256.value
          : this.uploadSha256,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      preserveOriginal: data.preserveOriginal.present
          ? data.preserveOriginal.value
          : this.preserveOriginal,
      state: data.state.present ? data.state.value : this.state,
      cleanupAfter: data.cleanupAfter.present
          ? data.cleanupAfter.value
          : this.cleanupAfter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileBlob(')
          ..write('id: $id, ')
          ..write('originalPath: $originalPath, ')
          ..write('uploadPath: $uploadPath, ')
          ..write('sha256: $sha256, ')
          ..write('uploadSha256: $uploadSha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('mimeType: $mimeType, ')
          ..write('preserveOriginal: $preserveOriginal, ')
          ..write('state: $state, ')
          ..write('cleanupAfter: $cleanupAfter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    originalPath,
    uploadPath,
    sha256,
    uploadSha256,
    sizeBytes,
    mimeType,
    preserveOriginal,
    state,
    cleanupAfter,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileBlob &&
          other.id == this.id &&
          other.originalPath == this.originalPath &&
          other.uploadPath == this.uploadPath &&
          other.sha256 == this.sha256 &&
          other.uploadSha256 == this.uploadSha256 &&
          other.sizeBytes == this.sizeBytes &&
          other.mimeType == this.mimeType &&
          other.preserveOriginal == this.preserveOriginal &&
          other.state == this.state &&
          other.cleanupAfter == this.cleanupAfter);
}

class FileBlobsCompanion extends UpdateCompanion<FileBlob> {
  final Value<String> id;
  final Value<String> originalPath;
  final Value<String?> uploadPath;
  final Value<String> sha256;
  final Value<String?> uploadSha256;
  final Value<int> sizeBytes;
  final Value<String> mimeType;
  final Value<bool> preserveOriginal;
  final Value<String> state;
  final Value<int?> cleanupAfter;
  final Value<int> rowid;
  const FileBlobsCompanion({
    this.id = const Value.absent(),
    this.originalPath = const Value.absent(),
    this.uploadPath = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.uploadSha256 = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.preserveOriginal = const Value.absent(),
    this.state = const Value.absent(),
    this.cleanupAfter = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FileBlobsCompanion.insert({
    required String id,
    required String originalPath,
    this.uploadPath = const Value.absent(),
    required String sha256,
    this.uploadSha256 = const Value.absent(),
    required int sizeBytes,
    required String mimeType,
    this.preserveOriginal = const Value.absent(),
    required String state,
    this.cleanupAfter = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       originalPath = Value(originalPath),
       sha256 = Value(sha256),
       sizeBytes = Value(sizeBytes),
       mimeType = Value(mimeType),
       state = Value(state);
  static Insertable<FileBlob> custom({
    Expression<String>? id,
    Expression<String>? originalPath,
    Expression<String>? uploadPath,
    Expression<String>? sha256,
    Expression<String>? uploadSha256,
    Expression<int>? sizeBytes,
    Expression<String>? mimeType,
    Expression<bool>? preserveOriginal,
    Expression<String>? state,
    Expression<int>? cleanupAfter,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (originalPath != null) 'original_path': originalPath,
      if (uploadPath != null) 'upload_path': uploadPath,
      if (sha256 != null) 'sha256': sha256,
      if (uploadSha256 != null) 'upload_sha256': uploadSha256,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (mimeType != null) 'mime_type': mimeType,
      if (preserveOriginal != null) 'preserve_original': preserveOriginal,
      if (state != null) 'state': state,
      if (cleanupAfter != null) 'cleanup_after': cleanupAfter,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FileBlobsCompanion copyWith({
    Value<String>? id,
    Value<String>? originalPath,
    Value<String?>? uploadPath,
    Value<String>? sha256,
    Value<String?>? uploadSha256,
    Value<int>? sizeBytes,
    Value<String>? mimeType,
    Value<bool>? preserveOriginal,
    Value<String>? state,
    Value<int?>? cleanupAfter,
    Value<int>? rowid,
  }) {
    return FileBlobsCompanion(
      id: id ?? this.id,
      originalPath: originalPath ?? this.originalPath,
      uploadPath: uploadPath ?? this.uploadPath,
      sha256: sha256 ?? this.sha256,
      uploadSha256: uploadSha256 ?? this.uploadSha256,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      mimeType: mimeType ?? this.mimeType,
      preserveOriginal: preserveOriginal ?? this.preserveOriginal,
      state: state ?? this.state,
      cleanupAfter: cleanupAfter ?? this.cleanupAfter,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (originalPath.present) {
      map['original_path'] = Variable<String>(originalPath.value);
    }
    if (uploadPath.present) {
      map['upload_path'] = Variable<String>(uploadPath.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (uploadSha256.present) {
      map['upload_sha256'] = Variable<String>(uploadSha256.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (preserveOriginal.present) {
      map['preserve_original'] = Variable<bool>(preserveOriginal.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (cleanupAfter.present) {
      map['cleanup_after'] = Variable<int>(cleanupAfter.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FileBlobsCompanion(')
          ..write('id: $id, ')
          ..write('originalPath: $originalPath, ')
          ..write('uploadPath: $uploadPath, ')
          ..write('sha256: $sha256, ')
          ..write('uploadSha256: $uploadSha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('mimeType: $mimeType, ')
          ..write('preserveOriginal: $preserveOriginal, ')
          ..write('state: $state, ')
          ..write('cleanupAfter: $cleanupAfter, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorsTable extends SyncCursors
    with TableInfo<$SyncCursorsTable, SyncCursor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<String> cursor = GeneratedColumn<String>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPulledAtMeta = const VerificationMeta(
    'lastPulledAt',
  );
  @override
  late final GeneratedColumn<int> lastPulledAt = GeneratedColumn<int>(
    'last_pulled_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [scope, cursor, lastPulledAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCursor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    } else if (isInserting) {
      context.missing(_cursorMeta);
    }
    if (data.containsKey('last_pulled_at')) {
      context.handle(
        _lastPulledAtMeta,
        lastPulledAt.isAcceptableOrUnknown(
          data['last_pulled_at']!,
          _lastPulledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastPulledAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scope};
  @override
  SyncCursor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCursor(
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor'],
      )!,
      lastPulledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pulled_at'],
      )!,
    );
  }

  @override
  $SyncCursorsTable createAlias(String alias) {
    return $SyncCursorsTable(attachedDatabase, alias);
  }
}

class SyncCursor extends DataClass implements Insertable<SyncCursor> {
  final String scope;
  final String cursor;
  final int lastPulledAt;
  const SyncCursor({
    required this.scope,
    required this.cursor,
    required this.lastPulledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope'] = Variable<String>(scope);
    map['cursor'] = Variable<String>(cursor);
    map['last_pulled_at'] = Variable<int>(lastPulledAt);
    return map;
  }

  SyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorsCompanion(
      scope: Value(scope),
      cursor: Value(cursor),
      lastPulledAt: Value(lastPulledAt),
    );
  }

  factory SyncCursor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCursor(
      scope: serializer.fromJson<String>(json['scope']),
      cursor: serializer.fromJson<String>(json['cursor']),
      lastPulledAt: serializer.fromJson<int>(json['lastPulledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scope': serializer.toJson<String>(scope),
      'cursor': serializer.toJson<String>(cursor),
      'lastPulledAt': serializer.toJson<int>(lastPulledAt),
    };
  }

  SyncCursor copyWith({String? scope, String? cursor, int? lastPulledAt}) =>
      SyncCursor(
        scope: scope ?? this.scope,
        cursor: cursor ?? this.cursor,
        lastPulledAt: lastPulledAt ?? this.lastPulledAt,
      );
  SyncCursor copyWithCompanion(SyncCursorsCompanion data) {
    return SyncCursor(
      scope: data.scope.present ? data.scope.value : this.scope,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      lastPulledAt: data.lastPulledAt.present
          ? data.lastPulledAt.value
          : this.lastPulledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursor(')
          ..write('scope: $scope, ')
          ..write('cursor: $cursor, ')
          ..write('lastPulledAt: $lastPulledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scope, cursor, lastPulledAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCursor &&
          other.scope == this.scope &&
          other.cursor == this.cursor &&
          other.lastPulledAt == this.lastPulledAt);
}

class SyncCursorsCompanion extends UpdateCompanion<SyncCursor> {
  final Value<String> scope;
  final Value<String> cursor;
  final Value<int> lastPulledAt;
  final Value<int> rowid;
  const SyncCursorsCompanion({
    this.scope = const Value.absent(),
    this.cursor = const Value.absent(),
    this.lastPulledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCursorsCompanion.insert({
    required String scope,
    required String cursor,
    required int lastPulledAt,
    this.rowid = const Value.absent(),
  }) : scope = Value(scope),
       cursor = Value(cursor),
       lastPulledAt = Value(lastPulledAt);
  static Insertable<SyncCursor> custom({
    Expression<String>? scope,
    Expression<String>? cursor,
    Expression<int>? lastPulledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scope != null) 'scope': scope,
      if (cursor != null) 'cursor': cursor,
      if (lastPulledAt != null) 'last_pulled_at': lastPulledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCursorsCompanion copyWith({
    Value<String>? scope,
    Value<String>? cursor,
    Value<int>? lastPulledAt,
    Value<int>? rowid,
  }) {
    return SyncCursorsCompanion(
      scope: scope ?? this.scope,
      cursor: cursor ?? this.cursor,
      lastPulledAt: lastPulledAt ?? this.lastPulledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<String>(cursor.value);
    }
    if (lastPulledAt.present) {
      map['last_pulled_at'] = Variable<int>(lastPulledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorsCompanion(')
          ..write('scope: $scope, ')
          ..write('cursor: $cursor, ')
          ..write('lastPulledAt: $lastPulledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLeasesTable extends SyncLeases
    with TableInfo<$SyncLeasesTable, SyncLease> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLeasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lockNameMeta = const VerificationMeta(
    'lockName',
  );
  @override
  late final GeneratedColumn<String> lockName = GeneratedColumn<String>(
    'lock_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [lockName, ownerId, expiresAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_leases';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLease> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lock_name')) {
      context.handle(
        _lockNameMeta,
        lockName.isAcceptableOrUnknown(data['lock_name']!, _lockNameMeta),
      );
    } else if (isInserting) {
      context.missing(_lockNameMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lockName};
  @override
  SyncLease map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLease(
      lockName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lock_name'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
    );
  }

  @override
  $SyncLeasesTable createAlias(String alias) {
    return $SyncLeasesTable(attachedDatabase, alias);
  }
}

class SyncLease extends DataClass implements Insertable<SyncLease> {
  final String lockName;
  final String ownerId;
  final int expiresAt;
  const SyncLease({
    required this.lockName,
    required this.ownerId,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lock_name'] = Variable<String>(lockName);
    map['owner_id'] = Variable<String>(ownerId);
    map['expires_at'] = Variable<int>(expiresAt);
    return map;
  }

  SyncLeasesCompanion toCompanion(bool nullToAbsent) {
    return SyncLeasesCompanion(
      lockName: Value(lockName),
      ownerId: Value(ownerId),
      expiresAt: Value(expiresAt),
    );
  }

  factory SyncLease.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLease(
      lockName: serializer.fromJson<String>(json['lockName']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lockName': serializer.toJson<String>(lockName),
      'ownerId': serializer.toJson<String>(ownerId),
      'expiresAt': serializer.toJson<int>(expiresAt),
    };
  }

  SyncLease copyWith({String? lockName, String? ownerId, int? expiresAt}) =>
      SyncLease(
        lockName: lockName ?? this.lockName,
        ownerId: ownerId ?? this.ownerId,
        expiresAt: expiresAt ?? this.expiresAt,
      );
  SyncLease copyWithCompanion(SyncLeasesCompanion data) {
    return SyncLease(
      lockName: data.lockName.present ? data.lockName.value : this.lockName,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLease(')
          ..write('lockName: $lockName, ')
          ..write('ownerId: $ownerId, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(lockName, ownerId, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLease &&
          other.lockName == this.lockName &&
          other.ownerId == this.ownerId &&
          other.expiresAt == this.expiresAt);
}

class SyncLeasesCompanion extends UpdateCompanion<SyncLease> {
  final Value<String> lockName;
  final Value<String> ownerId;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const SyncLeasesCompanion({
    this.lockName = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncLeasesCompanion.insert({
    required String lockName,
    required String ownerId,
    required int expiresAt,
    this.rowid = const Value.absent(),
  }) : lockName = Value(lockName),
       ownerId = Value(ownerId),
       expiresAt = Value(expiresAt);
  static Insertable<SyncLease> custom({
    Expression<String>? lockName,
    Expression<String>? ownerId,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lockName != null) 'lock_name': lockName,
      if (ownerId != null) 'owner_id': ownerId,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncLeasesCompanion copyWith({
    Value<String>? lockName,
    Value<String>? ownerId,
    Value<int>? expiresAt,
    Value<int>? rowid,
  }) {
    return SyncLeasesCompanion(
      lockName: lockName ?? this.lockName,
      ownerId: ownerId ?? this.ownerId,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lockName.present) {
      map['lock_name'] = Variable<String>(lockName.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLeasesCompanion(')
          ..write('lockName: $lockName, ')
          ..write('ownerId: $ownerId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedProjectsTable extends CachedProjects
    with TableInfo<$CachedProjectsTable, CachedProject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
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
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtServerMeta = const VerificationMeta(
    'updatedAtServer',
  );
  @override
  late final GeneratedColumn<int> updatedAtServer = GeneratedColumn<int>(
    'updated_at_server',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    code,
    name,
    address,
    status,
    settingsJson,
    serverVersion,
    updatedAtServer,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedProject> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_server')) {
      context.handle(
        _updatedAtServerMeta,
        updatedAtServer.isAcceptableOrUnknown(
          data['updated_at_server']!,
          _updatedAtServerMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedProject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedProject(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      )!,
      updatedAtServer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_server'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CachedProjectsTable createAlias(String alias) {
    return $CachedProjectsTable(attachedDatabase, alias);
  }
}

class CachedProject extends DataClass implements Insertable<CachedProject> {
  final String id;
  final String organizationId;
  final String code;
  final String name;
  final String? address;
  final String status;
  final String settingsJson;
  final int serverVersion;
  final int? updatedAtServer;
  final int? deletedAt;
  const CachedProject({
    required this.id,
    required this.organizationId,
    required this.code,
    required this.name,
    this.address,
    required this.status,
    required this.settingsJson,
    required this.serverVersion,
    this.updatedAtServer,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    map['status'] = Variable<String>(status);
    map['settings_json'] = Variable<String>(settingsJson);
    map['server_version'] = Variable<int>(serverVersion);
    if (!nullToAbsent || updatedAtServer != null) {
      map['updated_at_server'] = Variable<int>(updatedAtServer);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  CachedProjectsCompanion toCompanion(bool nullToAbsent) {
    return CachedProjectsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      code: Value(code),
      name: Value(name),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      status: Value(status),
      settingsJson: Value(settingsJson),
      serverVersion: Value(serverVersion),
      updatedAtServer: updatedAtServer == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAtServer),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CachedProject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedProject(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String?>(json['address']),
      status: serializer.fromJson<String>(json['status']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      serverVersion: serializer.fromJson<int>(json['serverVersion']),
      updatedAtServer: serializer.fromJson<int?>(json['updatedAtServer']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String?>(address),
      'status': serializer.toJson<String>(status),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'serverVersion': serializer.toJson<int>(serverVersion),
      'updatedAtServer': serializer.toJson<int?>(updatedAtServer),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CachedProject copyWith({
    String? id,
    String? organizationId,
    String? code,
    String? name,
    Value<String?> address = const Value.absent(),
    String? status,
    String? settingsJson,
    int? serverVersion,
    Value<int?> updatedAtServer = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => CachedProject(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    code: code ?? this.code,
    name: name ?? this.name,
    address: address.present ? address.value : this.address,
    status: status ?? this.status,
    settingsJson: settingsJson ?? this.settingsJson,
    serverVersion: serverVersion ?? this.serverVersion,
    updatedAtServer: updatedAtServer.present
        ? updatedAtServer.value
        : this.updatedAtServer,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CachedProject copyWithCompanion(CachedProjectsCompanion data) {
    return CachedProject(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      status: data.status.present ? data.status.value : this.status,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      updatedAtServer: data.updatedAtServer.present
          ? data.updatedAtServer.value
          : this.updatedAtServer,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedProject(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('status: $status, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    code,
    name,
    address,
    status,
    settingsJson,
    serverVersion,
    updatedAtServer,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedProject &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.code == this.code &&
          other.name == this.name &&
          other.address == this.address &&
          other.status == this.status &&
          other.settingsJson == this.settingsJson &&
          other.serverVersion == this.serverVersion &&
          other.updatedAtServer == this.updatedAtServer &&
          other.deletedAt == this.deletedAt);
}

class CachedProjectsCompanion extends UpdateCompanion<CachedProject> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> code;
  final Value<String> name;
  final Value<String?> address;
  final Value<String> status;
  final Value<String> settingsJson;
  final Value<int> serverVersion;
  final Value<int?> updatedAtServer;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CachedProjectsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.status = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedProjectsCompanion.insert({
    required String id,
    required String organizationId,
    required String code,
    required String name,
    this.address = const Value.absent(),
    this.status = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       code = Value(code),
       name = Value(name);
  static Insertable<CachedProject> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? address,
    Expression<String>? status,
    Expression<String>? settingsJson,
    Expression<int>? serverVersion,
    Expression<int>? updatedAtServer,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (status != null) 'status': status,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (serverVersion != null) 'server_version': serverVersion,
      if (updatedAtServer != null) 'updated_at_server': updatedAtServer,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? code,
    Value<String>? name,
    Value<String?>? address,
    Value<String>? status,
    Value<String>? settingsJson,
    Value<int>? serverVersion,
    Value<int?>? updatedAtServer,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CachedProjectsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      code: code ?? this.code,
      name: name ?? this.name,
      address: address ?? this.address,
      status: status ?? this.status,
      settingsJson: settingsJson ?? this.settingsJson,
      serverVersion: serverVersion ?? this.serverVersion,
      updatedAtServer: updatedAtServer ?? this.updatedAtServer,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (updatedAtServer.present) {
      map['updated_at_server'] = Variable<int>(updatedAtServer.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedProjectsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('status: $status, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedBuildingsTable extends CachedBuildings
    with TableInfo<$CachedBuildingsTable, CachedBuilding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedBuildingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    name,
    sortOrder,
    serverVersion,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_buildings';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedBuilding> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedBuilding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedBuilding(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CachedBuildingsTable createAlias(String alias) {
    return $CachedBuildingsTable(attachedDatabase, alias);
  }
}

class CachedBuilding extends DataClass implements Insertable<CachedBuilding> {
  final String id;
  final String organizationId;
  final String projectId;
  final String name;
  final int sortOrder;
  final int serverVersion;
  final int? deletedAt;
  const CachedBuilding({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.name,
    required this.sortOrder,
    required this.serverVersion,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['server_version'] = Variable<int>(serverVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  CachedBuildingsCompanion toCompanion(bool nullToAbsent) {
    return CachedBuildingsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      name: Value(name),
      sortOrder: Value(sortOrder),
      serverVersion: Value(serverVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CachedBuilding.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedBuilding(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      serverVersion: serializer.fromJson<int>(json['serverVersion']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'serverVersion': serializer.toJson<int>(serverVersion),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CachedBuilding copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    String? name,
    int? sortOrder,
    int? serverVersion,
    Value<int?> deletedAt = const Value.absent(),
  }) => CachedBuilding(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    serverVersion: serverVersion ?? this.serverVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CachedBuilding copyWithCompanion(CachedBuildingsCompanion data) {
    return CachedBuilding(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedBuilding(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    projectId,
    name,
    sortOrder,
    serverVersion,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedBuilding &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.serverVersion == this.serverVersion &&
          other.deletedAt == this.deletedAt);
}

class CachedBuildingsCompanion extends UpdateCompanion<CachedBuilding> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> serverVersion;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CachedBuildingsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedBuildingsCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    required String name,
    this.sortOrder = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       name = Value(name);
  static Insertable<CachedBuilding> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? serverVersion,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (serverVersion != null) 'server_version': serverVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedBuildingsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? serverVersion,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CachedBuildingsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      serverVersion: serverVersion ?? this.serverVersion,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedBuildingsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedFloorsTable extends CachedFloors
    with TableInfo<$CachedFloorsTable, CachedFloor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedFloorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIndexMeta = const VerificationMeta(
    'levelIndex',
  );
  @override
  late final GeneratedColumn<int> levelIndex = GeneratedColumn<int>(
    'level_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    buildingId,
    label,
    levelIndex,
    serverVersion,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_floors';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedFloor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buildingIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('level_index')) {
      context.handle(
        _levelIndexMeta,
        levelIndex.isAcceptableOrUnknown(data['level_index']!, _levelIndexMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedFloor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedFloor(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      levelIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_index'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CachedFloorsTable createAlias(String alias) {
    return $CachedFloorsTable(attachedDatabase, alias);
  }
}

class CachedFloor extends DataClass implements Insertable<CachedFloor> {
  final String id;
  final String organizationId;
  final String projectId;
  final String buildingId;
  final String label;
  final int levelIndex;
  final int serverVersion;
  final int? deletedAt;
  const CachedFloor({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.buildingId,
    required this.label,
    required this.levelIndex,
    required this.serverVersion,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    map['building_id'] = Variable<String>(buildingId);
    map['label'] = Variable<String>(label);
    map['level_index'] = Variable<int>(levelIndex);
    map['server_version'] = Variable<int>(serverVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  CachedFloorsCompanion toCompanion(bool nullToAbsent) {
    return CachedFloorsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      buildingId: Value(buildingId),
      label: Value(label),
      levelIndex: Value(levelIndex),
      serverVersion: Value(serverVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CachedFloor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedFloor(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      buildingId: serializer.fromJson<String>(json['buildingId']),
      label: serializer.fromJson<String>(json['label']),
      levelIndex: serializer.fromJson<int>(json['levelIndex']),
      serverVersion: serializer.fromJson<int>(json['serverVersion']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'buildingId': serializer.toJson<String>(buildingId),
      'label': serializer.toJson<String>(label),
      'levelIndex': serializer.toJson<int>(levelIndex),
      'serverVersion': serializer.toJson<int>(serverVersion),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CachedFloor copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    String? buildingId,
    String? label,
    int? levelIndex,
    int? serverVersion,
    Value<int?> deletedAt = const Value.absent(),
  }) => CachedFloor(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    buildingId: buildingId ?? this.buildingId,
    label: label ?? this.label,
    levelIndex: levelIndex ?? this.levelIndex,
    serverVersion: serverVersion ?? this.serverVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CachedFloor copyWithCompanion(CachedFloorsCompanion data) {
    return CachedFloor(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      label: data.label.present ? data.label.value : this.label,
      levelIndex: data.levelIndex.present
          ? data.levelIndex.value
          : this.levelIndex,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedFloor(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('buildingId: $buildingId, ')
          ..write('label: $label, ')
          ..write('levelIndex: $levelIndex, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    projectId,
    buildingId,
    label,
    levelIndex,
    serverVersion,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedFloor &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.buildingId == this.buildingId &&
          other.label == this.label &&
          other.levelIndex == this.levelIndex &&
          other.serverVersion == this.serverVersion &&
          other.deletedAt == this.deletedAt);
}

class CachedFloorsCompanion extends UpdateCompanion<CachedFloor> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String> buildingId;
  final Value<String> label;
  final Value<int> levelIndex;
  final Value<int> serverVersion;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CachedFloorsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.label = const Value.absent(),
    this.levelIndex = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedFloorsCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    required String buildingId,
    required String label,
    this.levelIndex = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       buildingId = Value(buildingId),
       label = Value(label);
  static Insertable<CachedFloor> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? buildingId,
    Expression<String>? label,
    Expression<int>? levelIndex,
    Expression<int>? serverVersion,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (buildingId != null) 'building_id': buildingId,
      if (label != null) 'label': label,
      if (levelIndex != null) 'level_index': levelIndex,
      if (serverVersion != null) 'server_version': serverVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedFloorsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String>? buildingId,
    Value<String>? label,
    Value<int>? levelIndex,
    Value<int>? serverVersion,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CachedFloorsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      buildingId: buildingId ?? this.buildingId,
      label: label ?? this.label,
      levelIndex: levelIndex ?? this.levelIndex,
      serverVersion: serverVersion ?? this.serverVersion,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (levelIndex.present) {
      map['level_index'] = Variable<int>(levelIndex.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedFloorsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('buildingId: $buildingId, ')
          ..write('label: $label, ')
          ..write('levelIndex: $levelIndex, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedUnitsTable extends CachedUnits
    with TableInfo<$CachedUnitsTable, CachedUnit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedUnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _floorIdMeta = const VerificationMeta(
    'floorId',
  );
  @override
  late final GeneratedColumn<String> floorId = GeneratedColumn<String>(
    'floor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitTypeIdMeta = const VerificationMeta(
    'unitTypeId',
  );
  @override
  late final GeneratedColumn<String> unitTypeId = GeneratedColumn<String>(
    'unit_type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingNameMeta = const VerificationMeta(
    'buildingName',
  );
  @override
  late final GeneratedColumn<String> buildingName = GeneratedColumn<String>(
    'building_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _floorLabelMeta = const VerificationMeta(
    'floorLabel',
  );
  @override
  late final GeneratedColumn<String> floorLabel = GeneratedColumn<String>(
    'floor_label',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _handoverStatusMeta = const VerificationMeta(
    'handoverStatus',
  );
  @override
  late final GeneratedColumn<String> handoverStatus = GeneratedColumn<String>(
    'handover_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtServerMeta = const VerificationMeta(
    'updatedAtServer',
  );
  @override
  late final GeneratedColumn<int> updatedAtServer = GeneratedColumn<int>(
    'updated_at_server',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    buildingId,
    floorId,
    unitTypeId,
    code,
    buildingName,
    floorLabel,
    status,
    handoverStatus,
    serverVersion,
    updatedAtServer,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_units';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedUnit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    }
    if (data.containsKey('floor_id')) {
      context.handle(
        _floorIdMeta,
        floorId.isAcceptableOrUnknown(data['floor_id']!, _floorIdMeta),
      );
    }
    if (data.containsKey('unit_type_id')) {
      context.handle(
        _unitTypeIdMeta,
        unitTypeId.isAcceptableOrUnknown(
          data['unit_type_id']!,
          _unitTypeIdMeta,
        ),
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
    if (data.containsKey('building_name')) {
      context.handle(
        _buildingNameMeta,
        buildingName.isAcceptableOrUnknown(
          data['building_name']!,
          _buildingNameMeta,
        ),
      );
    }
    if (data.containsKey('floor_label')) {
      context.handle(
        _floorLabelMeta,
        floorLabel.isAcceptableOrUnknown(data['floor_label']!, _floorLabelMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('handover_status')) {
      context.handle(
        _handoverStatusMeta,
        handoverStatus.isAcceptableOrUnknown(
          data['handover_status']!,
          _handoverStatusMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_server')) {
      context.handle(
        _updatedAtServerMeta,
        updatedAtServer.isAcceptableOrUnknown(
          data['updated_at_server']!,
          _updatedAtServerMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedUnit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedUnit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      ),
      floorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}floor_id'],
      ),
      unitTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_type_id'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      buildingName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_name'],
      ),
      floorLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}floor_label'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      handoverStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}handover_status'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      )!,
      updatedAtServer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_server'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CachedUnitsTable createAlias(String alias) {
    return $CachedUnitsTable(attachedDatabase, alias);
  }
}

class CachedUnit extends DataClass implements Insertable<CachedUnit> {
  final String id;
  final String organizationId;
  final String projectId;
  final String? buildingId;
  final String? floorId;
  final String? unitTypeId;
  final String code;
  final String? buildingName;
  final String? floorLabel;
  final String status;
  final String? handoverStatus;
  final int serverVersion;
  final int? updatedAtServer;
  final int? deletedAt;
  const CachedUnit({
    required this.id,
    required this.organizationId,
    required this.projectId,
    this.buildingId,
    this.floorId,
    this.unitTypeId,
    required this.code,
    this.buildingName,
    this.floorLabel,
    required this.status,
    this.handoverStatus,
    required this.serverVersion,
    this.updatedAtServer,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    if (!nullToAbsent || buildingId != null) {
      map['building_id'] = Variable<String>(buildingId);
    }
    if (!nullToAbsent || floorId != null) {
      map['floor_id'] = Variable<String>(floorId);
    }
    if (!nullToAbsent || unitTypeId != null) {
      map['unit_type_id'] = Variable<String>(unitTypeId);
    }
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || buildingName != null) {
      map['building_name'] = Variable<String>(buildingName);
    }
    if (!nullToAbsent || floorLabel != null) {
      map['floor_label'] = Variable<String>(floorLabel);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || handoverStatus != null) {
      map['handover_status'] = Variable<String>(handoverStatus);
    }
    map['server_version'] = Variable<int>(serverVersion);
    if (!nullToAbsent || updatedAtServer != null) {
      map['updated_at_server'] = Variable<int>(updatedAtServer);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  CachedUnitsCompanion toCompanion(bool nullToAbsent) {
    return CachedUnitsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      buildingId: buildingId == null && nullToAbsent
          ? const Value.absent()
          : Value(buildingId),
      floorId: floorId == null && nullToAbsent
          ? const Value.absent()
          : Value(floorId),
      unitTypeId: unitTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitTypeId),
      code: Value(code),
      buildingName: buildingName == null && nullToAbsent
          ? const Value.absent()
          : Value(buildingName),
      floorLabel: floorLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(floorLabel),
      status: Value(status),
      handoverStatus: handoverStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(handoverStatus),
      serverVersion: Value(serverVersion),
      updatedAtServer: updatedAtServer == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAtServer),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CachedUnit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedUnit(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      buildingId: serializer.fromJson<String?>(json['buildingId']),
      floorId: serializer.fromJson<String?>(json['floorId']),
      unitTypeId: serializer.fromJson<String?>(json['unitTypeId']),
      code: serializer.fromJson<String>(json['code']),
      buildingName: serializer.fromJson<String?>(json['buildingName']),
      floorLabel: serializer.fromJson<String?>(json['floorLabel']),
      status: serializer.fromJson<String>(json['status']),
      handoverStatus: serializer.fromJson<String?>(json['handoverStatus']),
      serverVersion: serializer.fromJson<int>(json['serverVersion']),
      updatedAtServer: serializer.fromJson<int?>(json['updatedAtServer']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'buildingId': serializer.toJson<String?>(buildingId),
      'floorId': serializer.toJson<String?>(floorId),
      'unitTypeId': serializer.toJson<String?>(unitTypeId),
      'code': serializer.toJson<String>(code),
      'buildingName': serializer.toJson<String?>(buildingName),
      'floorLabel': serializer.toJson<String?>(floorLabel),
      'status': serializer.toJson<String>(status),
      'handoverStatus': serializer.toJson<String?>(handoverStatus),
      'serverVersion': serializer.toJson<int>(serverVersion),
      'updatedAtServer': serializer.toJson<int?>(updatedAtServer),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CachedUnit copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    Value<String?> buildingId = const Value.absent(),
    Value<String?> floorId = const Value.absent(),
    Value<String?> unitTypeId = const Value.absent(),
    String? code,
    Value<String?> buildingName = const Value.absent(),
    Value<String?> floorLabel = const Value.absent(),
    String? status,
    Value<String?> handoverStatus = const Value.absent(),
    int? serverVersion,
    Value<int?> updatedAtServer = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => CachedUnit(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    buildingId: buildingId.present ? buildingId.value : this.buildingId,
    floorId: floorId.present ? floorId.value : this.floorId,
    unitTypeId: unitTypeId.present ? unitTypeId.value : this.unitTypeId,
    code: code ?? this.code,
    buildingName: buildingName.present ? buildingName.value : this.buildingName,
    floorLabel: floorLabel.present ? floorLabel.value : this.floorLabel,
    status: status ?? this.status,
    handoverStatus: handoverStatus.present
        ? handoverStatus.value
        : this.handoverStatus,
    serverVersion: serverVersion ?? this.serverVersion,
    updatedAtServer: updatedAtServer.present
        ? updatedAtServer.value
        : this.updatedAtServer,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CachedUnit copyWithCompanion(CachedUnitsCompanion data) {
    return CachedUnit(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      floorId: data.floorId.present ? data.floorId.value : this.floorId,
      unitTypeId: data.unitTypeId.present
          ? data.unitTypeId.value
          : this.unitTypeId,
      code: data.code.present ? data.code.value : this.code,
      buildingName: data.buildingName.present
          ? data.buildingName.value
          : this.buildingName,
      floorLabel: data.floorLabel.present
          ? data.floorLabel.value
          : this.floorLabel,
      status: data.status.present ? data.status.value : this.status,
      handoverStatus: data.handoverStatus.present
          ? data.handoverStatus.value
          : this.handoverStatus,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      updatedAtServer: data.updatedAtServer.present
          ? data.updatedAtServer.value
          : this.updatedAtServer,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedUnit(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('buildingId: $buildingId, ')
          ..write('floorId: $floorId, ')
          ..write('unitTypeId: $unitTypeId, ')
          ..write('code: $code, ')
          ..write('buildingName: $buildingName, ')
          ..write('floorLabel: $floorLabel, ')
          ..write('status: $status, ')
          ..write('handoverStatus: $handoverStatus, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    projectId,
    buildingId,
    floorId,
    unitTypeId,
    code,
    buildingName,
    floorLabel,
    status,
    handoverStatus,
    serverVersion,
    updatedAtServer,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedUnit &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.buildingId == this.buildingId &&
          other.floorId == this.floorId &&
          other.unitTypeId == this.unitTypeId &&
          other.code == this.code &&
          other.buildingName == this.buildingName &&
          other.floorLabel == this.floorLabel &&
          other.status == this.status &&
          other.handoverStatus == this.handoverStatus &&
          other.serverVersion == this.serverVersion &&
          other.updatedAtServer == this.updatedAtServer &&
          other.deletedAt == this.deletedAt);
}

class CachedUnitsCompanion extends UpdateCompanion<CachedUnit> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String?> buildingId;
  final Value<String?> floorId;
  final Value<String?> unitTypeId;
  final Value<String> code;
  final Value<String?> buildingName;
  final Value<String?> floorLabel;
  final Value<String> status;
  final Value<String?> handoverStatus;
  final Value<int> serverVersion;
  final Value<int?> updatedAtServer;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CachedUnitsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.floorId = const Value.absent(),
    this.unitTypeId = const Value.absent(),
    this.code = const Value.absent(),
    this.buildingName = const Value.absent(),
    this.floorLabel = const Value.absent(),
    this.status = const Value.absent(),
    this.handoverStatus = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedUnitsCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    this.buildingId = const Value.absent(),
    this.floorId = const Value.absent(),
    this.unitTypeId = const Value.absent(),
    required String code,
    this.buildingName = const Value.absent(),
    this.floorLabel = const Value.absent(),
    this.status = const Value.absent(),
    this.handoverStatus = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       code = Value(code);
  static Insertable<CachedUnit> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? buildingId,
    Expression<String>? floorId,
    Expression<String>? unitTypeId,
    Expression<String>? code,
    Expression<String>? buildingName,
    Expression<String>? floorLabel,
    Expression<String>? status,
    Expression<String>? handoverStatus,
    Expression<int>? serverVersion,
    Expression<int>? updatedAtServer,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (buildingId != null) 'building_id': buildingId,
      if (floorId != null) 'floor_id': floorId,
      if (unitTypeId != null) 'unit_type_id': unitTypeId,
      if (code != null) 'code': code,
      if (buildingName != null) 'building_name': buildingName,
      if (floorLabel != null) 'floor_label': floorLabel,
      if (status != null) 'status': status,
      if (handoverStatus != null) 'handover_status': handoverStatus,
      if (serverVersion != null) 'server_version': serverVersion,
      if (updatedAtServer != null) 'updated_at_server': updatedAtServer,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedUnitsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String?>? buildingId,
    Value<String?>? floorId,
    Value<String?>? unitTypeId,
    Value<String>? code,
    Value<String?>? buildingName,
    Value<String?>? floorLabel,
    Value<String>? status,
    Value<String?>? handoverStatus,
    Value<int>? serverVersion,
    Value<int?>? updatedAtServer,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CachedUnitsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      buildingId: buildingId ?? this.buildingId,
      floorId: floorId ?? this.floorId,
      unitTypeId: unitTypeId ?? this.unitTypeId,
      code: code ?? this.code,
      buildingName: buildingName ?? this.buildingName,
      floorLabel: floorLabel ?? this.floorLabel,
      status: status ?? this.status,
      handoverStatus: handoverStatus ?? this.handoverStatus,
      serverVersion: serverVersion ?? this.serverVersion,
      updatedAtServer: updatedAtServer ?? this.updatedAtServer,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (floorId.present) {
      map['floor_id'] = Variable<String>(floorId.value);
    }
    if (unitTypeId.present) {
      map['unit_type_id'] = Variable<String>(unitTypeId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (buildingName.present) {
      map['building_name'] = Variable<String>(buildingName.value);
    }
    if (floorLabel.present) {
      map['floor_label'] = Variable<String>(floorLabel.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (handoverStatus.present) {
      map['handover_status'] = Variable<String>(handoverStatus.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (updatedAtServer.present) {
      map['updated_at_server'] = Variable<int>(updatedAtServer.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedUnitsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('buildingId: $buildingId, ')
          ..write('floorId: $floorId, ')
          ..write('unitTypeId: $unitTypeId, ')
          ..write('code: $code, ')
          ..write('buildingName: $buildingName, ')
          ..write('floorLabel: $floorLabel, ')
          ..write('status: $status, ')
          ..write('handoverStatus: $handoverStatus, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedRoomsTable extends CachedRooms
    with TableInfo<$CachedRoomsTable, CachedRoom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRoomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    unitId,
    name,
    sortOrder,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_rooms';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedRoom> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedRoom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRoom(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CachedRoomsTable createAlias(String alias) {
    return $CachedRoomsTable(attachedDatabase, alias);
  }
}

class CachedRoom extends DataClass implements Insertable<CachedRoom> {
  final String id;
  final String organizationId;
  final String projectId;
  final String unitId;
  final String name;
  final int sortOrder;
  final int? deletedAt;
  const CachedRoom({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.unitId,
    required this.name,
    required this.sortOrder,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    map['unit_id'] = Variable<String>(unitId);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  CachedRoomsCompanion toCompanion(bool nullToAbsent) {
    return CachedRoomsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      unitId: Value(unitId),
      name: Value(name),
      sortOrder: Value(sortOrder),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CachedRoom.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRoom(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'unitId': serializer.toJson<String>(unitId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CachedRoom copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    String? unitId,
    String? name,
    int? sortOrder,
    Value<int?> deletedAt = const Value.absent(),
  }) => CachedRoom(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    unitId: unitId ?? this.unitId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CachedRoom copyWithCompanion(CachedRoomsCompanion data) {
    return CachedRoom(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRoom(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitId: $unitId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    projectId,
    unitId,
    name,
    sortOrder,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRoom &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.unitId == this.unitId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.deletedAt == this.deletedAt);
}

class CachedRoomsCompanion extends UpdateCompanion<CachedRoom> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String> unitId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CachedRoomsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedRoomsCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    required String unitId,
    required String name,
    this.sortOrder = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       unitId = Value(unitId),
       name = Value(name);
  static Insertable<CachedRoom> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? unitId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (unitId != null) 'unit_id': unitId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedRoomsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String>? unitId,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CachedRoomsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      unitId: unitId ?? this.unitId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedRoomsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitId: $unitId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedTemplateVersionsTable extends CachedTemplateVersions
    with TableInfo<$CachedTemplateVersionsTable, CachedTemplateVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTemplateVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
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
  static const VerificationMeta _versionNumberMeta = const VerificationMeta(
    'versionNumber',
  );
  @override
  late final GeneratedColumn<int> versionNumber = GeneratedColumn<int>(
    'version_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _treeJsonMeta = const VerificationMeta(
    'treeJson',
  );
  @override
  late final GeneratedColumn<String> treeJson = GeneratedColumn<String>(
    'tree_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<int> cachedAt = GeneratedColumn<int>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    templateId,
    name,
    versionNumber,
    treeJson,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_template_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTemplateVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('version_number')) {
      context.handle(
        _versionNumberMeta,
        versionNumber.isAcceptableOrUnknown(
          data['version_number']!,
          _versionNumberMeta,
        ),
      );
    }
    if (data.containsKey('tree_json')) {
      context.handle(
        _treeJsonMeta,
        treeJson.isAcceptableOrUnknown(data['tree_json']!, _treeJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_treeJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedTemplateVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTemplateVersion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      versionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_number'],
      )!,
      treeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tree_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedTemplateVersionsTable createAlias(String alias) {
    return $CachedTemplateVersionsTable(attachedDatabase, alias);
  }
}

class CachedTemplateVersion extends DataClass
    implements Insertable<CachedTemplateVersion> {
  final String id;
  final String organizationId;
  final String templateId;
  final String name;
  final int versionNumber;
  final String treeJson;
  final int cachedAt;
  const CachedTemplateVersion({
    required this.id,
    required this.organizationId,
    required this.templateId,
    required this.name,
    required this.versionNumber,
    required this.treeJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['template_id'] = Variable<String>(templateId);
    map['name'] = Variable<String>(name);
    map['version_number'] = Variable<int>(versionNumber);
    map['tree_json'] = Variable<String>(treeJson);
    map['cached_at'] = Variable<int>(cachedAt);
    return map;
  }

  CachedTemplateVersionsCompanion toCompanion(bool nullToAbsent) {
    return CachedTemplateVersionsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      templateId: Value(templateId),
      name: Value(name),
      versionNumber: Value(versionNumber),
      treeJson: Value(treeJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedTemplateVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTemplateVersion(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      templateId: serializer.fromJson<String>(json['templateId']),
      name: serializer.fromJson<String>(json['name']),
      versionNumber: serializer.fromJson<int>(json['versionNumber']),
      treeJson: serializer.fromJson<String>(json['treeJson']),
      cachedAt: serializer.fromJson<int>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'templateId': serializer.toJson<String>(templateId),
      'name': serializer.toJson<String>(name),
      'versionNumber': serializer.toJson<int>(versionNumber),
      'treeJson': serializer.toJson<String>(treeJson),
      'cachedAt': serializer.toJson<int>(cachedAt),
    };
  }

  CachedTemplateVersion copyWith({
    String? id,
    String? organizationId,
    String? templateId,
    String? name,
    int? versionNumber,
    String? treeJson,
    int? cachedAt,
  }) => CachedTemplateVersion(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    templateId: templateId ?? this.templateId,
    name: name ?? this.name,
    versionNumber: versionNumber ?? this.versionNumber,
    treeJson: treeJson ?? this.treeJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedTemplateVersion copyWithCompanion(
    CachedTemplateVersionsCompanion data,
  ) {
    return CachedTemplateVersion(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      name: data.name.present ? data.name.value : this.name,
      versionNumber: data.versionNumber.present
          ? data.versionNumber.value
          : this.versionNumber,
      treeJson: data.treeJson.present ? data.treeJson.value : this.treeJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTemplateVersion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('treeJson: $treeJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    templateId,
    name,
    versionNumber,
    treeJson,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTemplateVersion &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.templateId == this.templateId &&
          other.name == this.name &&
          other.versionNumber == this.versionNumber &&
          other.treeJson == this.treeJson &&
          other.cachedAt == this.cachedAt);
}

class CachedTemplateVersionsCompanion
    extends UpdateCompanion<CachedTemplateVersion> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> templateId;
  final Value<String> name;
  final Value<int> versionNumber;
  final Value<String> treeJson;
  final Value<int> cachedAt;
  final Value<int> rowid;
  const CachedTemplateVersionsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.name = const Value.absent(),
    this.versionNumber = const Value.absent(),
    this.treeJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedTemplateVersionsCompanion.insert({
    required String id,
    required String organizationId,
    required String templateId,
    required String name,
    this.versionNumber = const Value.absent(),
    required String treeJson,
    required int cachedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       templateId = Value(templateId),
       name = Value(name),
       treeJson = Value(treeJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedTemplateVersion> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? templateId,
    Expression<String>? name,
    Expression<int>? versionNumber,
    Expression<String>? treeJson,
    Expression<int>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (templateId != null) 'template_id': templateId,
      if (name != null) 'name': name,
      if (versionNumber != null) 'version_number': versionNumber,
      if (treeJson != null) 'tree_json': treeJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedTemplateVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? templateId,
    Value<String>? name,
    Value<int>? versionNumber,
    Value<String>? treeJson,
    Value<int>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedTemplateVersionsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      versionNumber: versionNumber ?? this.versionNumber,
      treeJson: treeJson ?? this.treeJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (versionNumber.present) {
      map['version_number'] = Variable<int>(versionNumber.value);
    }
    if (treeJson.present) {
      map['tree_json'] = Variable<String>(treeJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<int>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTemplateVersionsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('treeJson: $treeJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalInspectionsTable extends LocalInspections
    with TableInfo<$LocalInspectionsTable, LocalInspection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalInspectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCodeMeta = const VerificationMeta(
    'unitCode',
  );
  @override
  late final GeneratedColumn<String> unitCode = GeneratedColumn<String>(
    'unit_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _buildingNameMeta = const VerificationMeta(
    'buildingName',
  );
  @override
  late final GeneratedColumn<String> buildingName = GeneratedColumn<String>(
    'building_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _floorLabelMeta = const VerificationMeta(
    'floorLabel',
  );
  @override
  late final GeneratedColumn<String> floorLabel = GeneratedColumn<String>(
    'floor_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _templateVersionIdMeta = const VerificationMeta(
    'templateVersionId',
  );
  @override
  late final GeneratedColumn<String> templateVersionId =
      GeneratedColumn<String>(
        'template_version_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _inspectorIdMeta = const VerificationMeta(
    'inspectorId',
  );
  @override
  late final GeneratedColumn<String> inspectorId = GeneratedColumn<String>(
    'inspector_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inspectionTypeMeta = const VerificationMeta(
    'inspectionType',
  );
  @override
  late final GeneratedColumn<String> inspectionType = GeneratedColumn<String>(
    'inspection_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('initial'),
  );
  static const VerificationMeta _parentInspectionIdMeta =
      const VerificationMeta('parentInspectionId');
  @override
  late final GeneratedColumn<String> parentInspectionId =
      GeneratedColumn<String>(
        'parent_inspection_id',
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
  static const VerificationMeta _scheduledForMeta = const VerificationMeta(
    'scheduledFor',
  );
  @override
  late final GeneratedColumn<String> scheduledFor = GeneratedColumn<String>(
    'scheduled_for',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _submittedAtMeta = const VerificationMeta(
    'submittedAt',
  );
  @override
  late final GeneratedColumn<String> submittedAt = GeneratedColumn<String>(
    'submitted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _returnedReasonMeta = const VerificationMeta(
    'returnedReason',
  );
  @override
  late final GeneratedColumn<String> returnedReason = GeneratedColumn<String>(
    'returned_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _updatedAtLocalMeta = const VerificationMeta(
    'updatedAtLocal',
  );
  @override
  late final GeneratedColumn<int> updatedAtLocal = GeneratedColumn<int>(
    'updated_at_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtServerMeta = const VerificationMeta(
    'updatedAtServer',
  );
  @override
  late final GeneratedColumn<int> updatedAtServer = GeneratedColumn<int>(
    'updated_at_server',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    unitId,
    unitCode,
    buildingName,
    floorLabel,
    templateVersionId,
    inspectorId,
    inspectionType,
    parentInspectionId,
    status,
    scheduledFor,
    startedAt,
    submittedAt,
    returnedReason,
    serverVersion,
    syncStatus,
    updatedAtLocal,
    updatedAtServer,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_inspections';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalInspection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('unit_code')) {
      context.handle(
        _unitCodeMeta,
        unitCode.isAcceptableOrUnknown(data['unit_code']!, _unitCodeMeta),
      );
    }
    if (data.containsKey('building_name')) {
      context.handle(
        _buildingNameMeta,
        buildingName.isAcceptableOrUnknown(
          data['building_name']!,
          _buildingNameMeta,
        ),
      );
    }
    if (data.containsKey('floor_label')) {
      context.handle(
        _floorLabelMeta,
        floorLabel.isAcceptableOrUnknown(data['floor_label']!, _floorLabelMeta),
      );
    }
    if (data.containsKey('template_version_id')) {
      context.handle(
        _templateVersionIdMeta,
        templateVersionId.isAcceptableOrUnknown(
          data['template_version_id']!,
          _templateVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templateVersionIdMeta);
    }
    if (data.containsKey('inspector_id')) {
      context.handle(
        _inspectorIdMeta,
        inspectorId.isAcceptableOrUnknown(
          data['inspector_id']!,
          _inspectorIdMeta,
        ),
      );
    }
    if (data.containsKey('inspection_type')) {
      context.handle(
        _inspectionTypeMeta,
        inspectionType.isAcceptableOrUnknown(
          data['inspection_type']!,
          _inspectionTypeMeta,
        ),
      );
    }
    if (data.containsKey('parent_inspection_id')) {
      context.handle(
        _parentInspectionIdMeta,
        parentInspectionId.isAcceptableOrUnknown(
          data['parent_inspection_id']!,
          _parentInspectionIdMeta,
        ),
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
    if (data.containsKey('scheduled_for')) {
      context.handle(
        _scheduledForMeta,
        scheduledFor.isAcceptableOrUnknown(
          data['scheduled_for']!,
          _scheduledForMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
        _submittedAtMeta,
        submittedAt.isAcceptableOrUnknown(
          data['submitted_at']!,
          _submittedAtMeta,
        ),
      );
    }
    if (data.containsKey('returned_reason')) {
      context.handle(
        _returnedReasonMeta,
        returnedReason.isAcceptableOrUnknown(
          data['returned_reason']!,
          _returnedReasonMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('updated_at_local')) {
      context.handle(
        _updatedAtLocalMeta,
        updatedAtLocal.isAcceptableOrUnknown(
          data['updated_at_local']!,
          _updatedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtLocalMeta);
    }
    if (data.containsKey('updated_at_server')) {
      context.handle(
        _updatedAtServerMeta,
        updatedAtServer.isAcceptableOrUnknown(
          data['updated_at_server']!,
          _updatedAtServerMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalInspection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalInspection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      unitCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_code'],
      ),
      buildingName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_name'],
      ),
      floorLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}floor_label'],
      ),
      templateVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_version_id'],
      )!,
      inspectorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inspector_id'],
      ),
      inspectionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inspection_type'],
      )!,
      parentInspectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_inspection_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      scheduledFor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_for'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      ),
      submittedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}submitted_at'],
      ),
      returnedReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}returned_reason'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_local'],
      )!,
      updatedAtServer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_server'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $LocalInspectionsTable createAlias(String alias) {
    return $LocalInspectionsTable(attachedDatabase, alias);
  }
}

class LocalInspection extends DataClass implements Insertable<LocalInspection> {
  final String id;
  final String organizationId;
  final String projectId;
  final String unitId;
  final String? unitCode;
  final String? buildingName;
  final String? floorLabel;
  final String templateVersionId;
  final String? inspectorId;
  final String inspectionType;
  final String? parentInspectionId;
  final String status;
  final String? scheduledFor;
  final String? startedAt;
  final String? submittedAt;
  final String? returnedReason;
  final int? serverVersion;
  final String syncStatus;
  final int updatedAtLocal;
  final int? updatedAtServer;
  final int? deletedAt;
  const LocalInspection({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.unitId,
    this.unitCode,
    this.buildingName,
    this.floorLabel,
    required this.templateVersionId,
    this.inspectorId,
    required this.inspectionType,
    this.parentInspectionId,
    required this.status,
    this.scheduledFor,
    this.startedAt,
    this.submittedAt,
    this.returnedReason,
    this.serverVersion,
    required this.syncStatus,
    required this.updatedAtLocal,
    this.updatedAtServer,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    map['unit_id'] = Variable<String>(unitId);
    if (!nullToAbsent || unitCode != null) {
      map['unit_code'] = Variable<String>(unitCode);
    }
    if (!nullToAbsent || buildingName != null) {
      map['building_name'] = Variable<String>(buildingName);
    }
    if (!nullToAbsent || floorLabel != null) {
      map['floor_label'] = Variable<String>(floorLabel);
    }
    map['template_version_id'] = Variable<String>(templateVersionId);
    if (!nullToAbsent || inspectorId != null) {
      map['inspector_id'] = Variable<String>(inspectorId);
    }
    map['inspection_type'] = Variable<String>(inspectionType);
    if (!nullToAbsent || parentInspectionId != null) {
      map['parent_inspection_id'] = Variable<String>(parentInspectionId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || scheduledFor != null) {
      map['scheduled_for'] = Variable<String>(scheduledFor);
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<String>(startedAt);
    }
    if (!nullToAbsent || submittedAt != null) {
      map['submitted_at'] = Variable<String>(submittedAt);
    }
    if (!nullToAbsent || returnedReason != null) {
      map['returned_reason'] = Variable<String>(returnedReason);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<int>(serverVersion);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at_local'] = Variable<int>(updatedAtLocal);
    if (!nullToAbsent || updatedAtServer != null) {
      map['updated_at_server'] = Variable<int>(updatedAtServer);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  LocalInspectionsCompanion toCompanion(bool nullToAbsent) {
    return LocalInspectionsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      unitId: Value(unitId),
      unitCode: unitCode == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCode),
      buildingName: buildingName == null && nullToAbsent
          ? const Value.absent()
          : Value(buildingName),
      floorLabel: floorLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(floorLabel),
      templateVersionId: Value(templateVersionId),
      inspectorId: inspectorId == null && nullToAbsent
          ? const Value.absent()
          : Value(inspectorId),
      inspectionType: Value(inspectionType),
      parentInspectionId: parentInspectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentInspectionId),
      status: Value(status),
      scheduledFor: scheduledFor == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledFor),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      submittedAt: submittedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(submittedAt),
      returnedReason: returnedReason == null && nullToAbsent
          ? const Value.absent()
          : Value(returnedReason),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      updatedAtLocal: Value(updatedAtLocal),
      updatedAtServer: updatedAtServer == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAtServer),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalInspection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalInspection(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      unitCode: serializer.fromJson<String?>(json['unitCode']),
      buildingName: serializer.fromJson<String?>(json['buildingName']),
      floorLabel: serializer.fromJson<String?>(json['floorLabel']),
      templateVersionId: serializer.fromJson<String>(json['templateVersionId']),
      inspectorId: serializer.fromJson<String?>(json['inspectorId']),
      inspectionType: serializer.fromJson<String>(json['inspectionType']),
      parentInspectionId: serializer.fromJson<String?>(
        json['parentInspectionId'],
      ),
      status: serializer.fromJson<String>(json['status']),
      scheduledFor: serializer.fromJson<String?>(json['scheduledFor']),
      startedAt: serializer.fromJson<String?>(json['startedAt']),
      submittedAt: serializer.fromJson<String?>(json['submittedAt']),
      returnedReason: serializer.fromJson<String?>(json['returnedReason']),
      serverVersion: serializer.fromJson<int?>(json['serverVersion']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAtLocal: serializer.fromJson<int>(json['updatedAtLocal']),
      updatedAtServer: serializer.fromJson<int?>(json['updatedAtServer']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'unitId': serializer.toJson<String>(unitId),
      'unitCode': serializer.toJson<String?>(unitCode),
      'buildingName': serializer.toJson<String?>(buildingName),
      'floorLabel': serializer.toJson<String?>(floorLabel),
      'templateVersionId': serializer.toJson<String>(templateVersionId),
      'inspectorId': serializer.toJson<String?>(inspectorId),
      'inspectionType': serializer.toJson<String>(inspectionType),
      'parentInspectionId': serializer.toJson<String?>(parentInspectionId),
      'status': serializer.toJson<String>(status),
      'scheduledFor': serializer.toJson<String?>(scheduledFor),
      'startedAt': serializer.toJson<String?>(startedAt),
      'submittedAt': serializer.toJson<String?>(submittedAt),
      'returnedReason': serializer.toJson<String?>(returnedReason),
      'serverVersion': serializer.toJson<int?>(serverVersion),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAtLocal': serializer.toJson<int>(updatedAtLocal),
      'updatedAtServer': serializer.toJson<int?>(updatedAtServer),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  LocalInspection copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    String? unitId,
    Value<String?> unitCode = const Value.absent(),
    Value<String?> buildingName = const Value.absent(),
    Value<String?> floorLabel = const Value.absent(),
    String? templateVersionId,
    Value<String?> inspectorId = const Value.absent(),
    String? inspectionType,
    Value<String?> parentInspectionId = const Value.absent(),
    String? status,
    Value<String?> scheduledFor = const Value.absent(),
    Value<String?> startedAt = const Value.absent(),
    Value<String?> submittedAt = const Value.absent(),
    Value<String?> returnedReason = const Value.absent(),
    Value<int?> serverVersion = const Value.absent(),
    String? syncStatus,
    int? updatedAtLocal,
    Value<int?> updatedAtServer = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => LocalInspection(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    unitId: unitId ?? this.unitId,
    unitCode: unitCode.present ? unitCode.value : this.unitCode,
    buildingName: buildingName.present ? buildingName.value : this.buildingName,
    floorLabel: floorLabel.present ? floorLabel.value : this.floorLabel,
    templateVersionId: templateVersionId ?? this.templateVersionId,
    inspectorId: inspectorId.present ? inspectorId.value : this.inspectorId,
    inspectionType: inspectionType ?? this.inspectionType,
    parentInspectionId: parentInspectionId.present
        ? parentInspectionId.value
        : this.parentInspectionId,
    status: status ?? this.status,
    scheduledFor: scheduledFor.present ? scheduledFor.value : this.scheduledFor,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    submittedAt: submittedAt.present ? submittedAt.value : this.submittedAt,
    returnedReason: returnedReason.present
        ? returnedReason.value
        : this.returnedReason,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
    updatedAtServer: updatedAtServer.present
        ? updatedAtServer.value
        : this.updatedAtServer,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalInspection copyWithCompanion(LocalInspectionsCompanion data) {
    return LocalInspection(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      unitCode: data.unitCode.present ? data.unitCode.value : this.unitCode,
      buildingName: data.buildingName.present
          ? data.buildingName.value
          : this.buildingName,
      floorLabel: data.floorLabel.present
          ? data.floorLabel.value
          : this.floorLabel,
      templateVersionId: data.templateVersionId.present
          ? data.templateVersionId.value
          : this.templateVersionId,
      inspectorId: data.inspectorId.present
          ? data.inspectorId.value
          : this.inspectorId,
      inspectionType: data.inspectionType.present
          ? data.inspectionType.value
          : this.inspectionType,
      parentInspectionId: data.parentInspectionId.present
          ? data.parentInspectionId.value
          : this.parentInspectionId,
      status: data.status.present ? data.status.value : this.status,
      scheduledFor: data.scheduledFor.present
          ? data.scheduledFor.value
          : this.scheduledFor,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      submittedAt: data.submittedAt.present
          ? data.submittedAt.value
          : this.submittedAt,
      returnedReason: data.returnedReason.present
          ? data.returnedReason.value
          : this.returnedReason,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAtLocal: data.updatedAtLocal.present
          ? data.updatedAtLocal.value
          : this.updatedAtLocal,
      updatedAtServer: data.updatedAtServer.present
          ? data.updatedAtServer.value
          : this.updatedAtServer,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalInspection(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitId: $unitId, ')
          ..write('unitCode: $unitCode, ')
          ..write('buildingName: $buildingName, ')
          ..write('floorLabel: $floorLabel, ')
          ..write('templateVersionId: $templateVersionId, ')
          ..write('inspectorId: $inspectorId, ')
          ..write('inspectionType: $inspectionType, ')
          ..write('parentInspectionId: $parentInspectionId, ')
          ..write('status: $status, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('startedAt: $startedAt, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('returnedReason: $returnedReason, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    organizationId,
    projectId,
    unitId,
    unitCode,
    buildingName,
    floorLabel,
    templateVersionId,
    inspectorId,
    inspectionType,
    parentInspectionId,
    status,
    scheduledFor,
    startedAt,
    submittedAt,
    returnedReason,
    serverVersion,
    syncStatus,
    updatedAtLocal,
    updatedAtServer,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalInspection &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.unitId == this.unitId &&
          other.unitCode == this.unitCode &&
          other.buildingName == this.buildingName &&
          other.floorLabel == this.floorLabel &&
          other.templateVersionId == this.templateVersionId &&
          other.inspectorId == this.inspectorId &&
          other.inspectionType == this.inspectionType &&
          other.parentInspectionId == this.parentInspectionId &&
          other.status == this.status &&
          other.scheduledFor == this.scheduledFor &&
          other.startedAt == this.startedAt &&
          other.submittedAt == this.submittedAt &&
          other.returnedReason == this.returnedReason &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtLocal == this.updatedAtLocal &&
          other.updatedAtServer == this.updatedAtServer &&
          other.deletedAt == this.deletedAt);
}

class LocalInspectionsCompanion extends UpdateCompanion<LocalInspection> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String> unitId;
  final Value<String?> unitCode;
  final Value<String?> buildingName;
  final Value<String?> floorLabel;
  final Value<String> templateVersionId;
  final Value<String?> inspectorId;
  final Value<String> inspectionType;
  final Value<String?> parentInspectionId;
  final Value<String> status;
  final Value<String?> scheduledFor;
  final Value<String?> startedAt;
  final Value<String?> submittedAt;
  final Value<String?> returnedReason;
  final Value<int?> serverVersion;
  final Value<String> syncStatus;
  final Value<int> updatedAtLocal;
  final Value<int?> updatedAtServer;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const LocalInspectionsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.unitCode = const Value.absent(),
    this.buildingName = const Value.absent(),
    this.floorLabel = const Value.absent(),
    this.templateVersionId = const Value.absent(),
    this.inspectorId = const Value.absent(),
    this.inspectionType = const Value.absent(),
    this.parentInspectionId = const Value.absent(),
    this.status = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.returnedReason = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtLocal = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalInspectionsCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    required String unitId,
    this.unitCode = const Value.absent(),
    this.buildingName = const Value.absent(),
    this.floorLabel = const Value.absent(),
    required String templateVersionId,
    this.inspectorId = const Value.absent(),
    this.inspectionType = const Value.absent(),
    this.parentInspectionId = const Value.absent(),
    required String status,
    this.scheduledFor = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.returnedReason = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required int updatedAtLocal,
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       unitId = Value(unitId),
       templateVersionId = Value(templateVersionId),
       status = Value(status),
       updatedAtLocal = Value(updatedAtLocal);
  static Insertable<LocalInspection> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? unitId,
    Expression<String>? unitCode,
    Expression<String>? buildingName,
    Expression<String>? floorLabel,
    Expression<String>? templateVersionId,
    Expression<String>? inspectorId,
    Expression<String>? inspectionType,
    Expression<String>? parentInspectionId,
    Expression<String>? status,
    Expression<String>? scheduledFor,
    Expression<String>? startedAt,
    Expression<String>? submittedAt,
    Expression<String>? returnedReason,
    Expression<int>? serverVersion,
    Expression<String>? syncStatus,
    Expression<int>? updatedAtLocal,
    Expression<int>? updatedAtServer,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (unitId != null) 'unit_id': unitId,
      if (unitCode != null) 'unit_code': unitCode,
      if (buildingName != null) 'building_name': buildingName,
      if (floorLabel != null) 'floor_label': floorLabel,
      if (templateVersionId != null) 'template_version_id': templateVersionId,
      if (inspectorId != null) 'inspector_id': inspectorId,
      if (inspectionType != null) 'inspection_type': inspectionType,
      if (parentInspectionId != null)
        'parent_inspection_id': parentInspectionId,
      if (status != null) 'status': status,
      if (scheduledFor != null) 'scheduled_for': scheduledFor,
      if (startedAt != null) 'started_at': startedAt,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (returnedReason != null) 'returned_reason': returnedReason,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtLocal != null) 'updated_at_local': updatedAtLocal,
      if (updatedAtServer != null) 'updated_at_server': updatedAtServer,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalInspectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String>? unitId,
    Value<String?>? unitCode,
    Value<String?>? buildingName,
    Value<String?>? floorLabel,
    Value<String>? templateVersionId,
    Value<String?>? inspectorId,
    Value<String>? inspectionType,
    Value<String?>? parentInspectionId,
    Value<String>? status,
    Value<String?>? scheduledFor,
    Value<String?>? startedAt,
    Value<String?>? submittedAt,
    Value<String?>? returnedReason,
    Value<int?>? serverVersion,
    Value<String>? syncStatus,
    Value<int>? updatedAtLocal,
    Value<int?>? updatedAtServer,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return LocalInspectionsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      unitId: unitId ?? this.unitId,
      unitCode: unitCode ?? this.unitCode,
      buildingName: buildingName ?? this.buildingName,
      floorLabel: floorLabel ?? this.floorLabel,
      templateVersionId: templateVersionId ?? this.templateVersionId,
      inspectorId: inspectorId ?? this.inspectorId,
      inspectionType: inspectionType ?? this.inspectionType,
      parentInspectionId: parentInspectionId ?? this.parentInspectionId,
      status: status ?? this.status,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      startedAt: startedAt ?? this.startedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      returnedReason: returnedReason ?? this.returnedReason,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
      updatedAtServer: updatedAtServer ?? this.updatedAtServer,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (unitCode.present) {
      map['unit_code'] = Variable<String>(unitCode.value);
    }
    if (buildingName.present) {
      map['building_name'] = Variable<String>(buildingName.value);
    }
    if (floorLabel.present) {
      map['floor_label'] = Variable<String>(floorLabel.value);
    }
    if (templateVersionId.present) {
      map['template_version_id'] = Variable<String>(templateVersionId.value);
    }
    if (inspectorId.present) {
      map['inspector_id'] = Variable<String>(inspectorId.value);
    }
    if (inspectionType.present) {
      map['inspection_type'] = Variable<String>(inspectionType.value);
    }
    if (parentInspectionId.present) {
      map['parent_inspection_id'] = Variable<String>(parentInspectionId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (scheduledFor.present) {
      map['scheduled_for'] = Variable<String>(scheduledFor.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<String>(submittedAt.value);
    }
    if (returnedReason.present) {
      map['returned_reason'] = Variable<String>(returnedReason.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAtLocal.present) {
      map['updated_at_local'] = Variable<int>(updatedAtLocal.value);
    }
    if (updatedAtServer.present) {
      map['updated_at_server'] = Variable<int>(updatedAtServer.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalInspectionsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitId: $unitId, ')
          ..write('unitCode: $unitCode, ')
          ..write('buildingName: $buildingName, ')
          ..write('floorLabel: $floorLabel, ')
          ..write('templateVersionId: $templateVersionId, ')
          ..write('inspectorId: $inspectorId, ')
          ..write('inspectionType: $inspectionType, ')
          ..write('parentInspectionId: $parentInspectionId, ')
          ..write('status: $status, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('startedAt: $startedAt, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('returnedReason: $returnedReason, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalChecklistResponsesTable extends LocalChecklistResponses
    with TableInfo<$LocalChecklistResponsesTable, LocalChecklistResponse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalChecklistResponsesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inspectionIdMeta = const VerificationMeta(
    'inspectionId',
  );
  @override
  late final GeneratedColumn<String> inspectionId = GeneratedColumn<String>(
    'inspection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checklistItemIdMeta = const VerificationMeta(
    'checklistItemId',
  );
  @override
  late final GeneratedColumn<String> checklistItemId = GeneratedColumn<String>(
    'checklist_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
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
  static const VerificationMeta _answeredAtClientMeta = const VerificationMeta(
    'answeredAtClient',
  );
  @override
  late final GeneratedColumn<String> answeredAtClient = GeneratedColumn<String>(
    'answered_at_client',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local_only'),
  );
  static const VerificationMeta _updatedAtLocalMeta = const VerificationMeta(
    'updatedAtLocal',
  );
  @override
  late final GeneratedColumn<int> updatedAtLocal = GeneratedColumn<int>(
    'updated_at_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    inspectionId,
    checklistItemId,
    valueJson,
    note,
    answeredAtClient,
    syncStatus,
    updatedAtLocal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_checklist_responses';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalChecklistResponse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('inspection_id')) {
      context.handle(
        _inspectionIdMeta,
        inspectionId.isAcceptableOrUnknown(
          data['inspection_id']!,
          _inspectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inspectionIdMeta);
    }
    if (data.containsKey('checklist_item_id')) {
      context.handle(
        _checklistItemIdMeta,
        checklistItemId.isAcceptableOrUnknown(
          data['checklist_item_id']!,
          _checklistItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checklistItemIdMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('answered_at_client')) {
      context.handle(
        _answeredAtClientMeta,
        answeredAtClient.isAcceptableOrUnknown(
          data['answered_at_client']!,
          _answeredAtClientMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('updated_at_local')) {
      context.handle(
        _updatedAtLocalMeta,
        updatedAtLocal.isAcceptableOrUnknown(
          data['updated_at_local']!,
          _updatedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtLocalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalChecklistResponse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalChecklistResponse(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      inspectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inspection_id'],
      )!,
      checklistItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checklist_item_id'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      answeredAtClient: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answered_at_client'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_local'],
      )!,
    );
  }

  @override
  $LocalChecklistResponsesTable createAlias(String alias) {
    return $LocalChecklistResponsesTable(attachedDatabase, alias);
  }
}

class LocalChecklistResponse extends DataClass
    implements Insertable<LocalChecklistResponse> {
  final String id;
  final String organizationId;
  final String projectId;
  final String inspectionId;
  final String checklistItemId;
  final String valueJson;
  final String? note;
  final String? answeredAtClient;
  final String syncStatus;
  final int updatedAtLocal;
  const LocalChecklistResponse({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.inspectionId,
    required this.checklistItemId,
    required this.valueJson,
    this.note,
    this.answeredAtClient,
    required this.syncStatus,
    required this.updatedAtLocal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    map['inspection_id'] = Variable<String>(inspectionId);
    map['checklist_item_id'] = Variable<String>(checklistItemId);
    map['value_json'] = Variable<String>(valueJson);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || answeredAtClient != null) {
      map['answered_at_client'] = Variable<String>(answeredAtClient);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at_local'] = Variable<int>(updatedAtLocal);
    return map;
  }

  LocalChecklistResponsesCompanion toCompanion(bool nullToAbsent) {
    return LocalChecklistResponsesCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      inspectionId: Value(inspectionId),
      checklistItemId: Value(checklistItemId),
      valueJson: Value(valueJson),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      answeredAtClient: answeredAtClient == null && nullToAbsent
          ? const Value.absent()
          : Value(answeredAtClient),
      syncStatus: Value(syncStatus),
      updatedAtLocal: Value(updatedAtLocal),
    );
  }

  factory LocalChecklistResponse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalChecklistResponse(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      inspectionId: serializer.fromJson<String>(json['inspectionId']),
      checklistItemId: serializer.fromJson<String>(json['checklistItemId']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      note: serializer.fromJson<String?>(json['note']),
      answeredAtClient: serializer.fromJson<String?>(json['answeredAtClient']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAtLocal: serializer.fromJson<int>(json['updatedAtLocal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'inspectionId': serializer.toJson<String>(inspectionId),
      'checklistItemId': serializer.toJson<String>(checklistItemId),
      'valueJson': serializer.toJson<String>(valueJson),
      'note': serializer.toJson<String?>(note),
      'answeredAtClient': serializer.toJson<String?>(answeredAtClient),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAtLocal': serializer.toJson<int>(updatedAtLocal),
    };
  }

  LocalChecklistResponse copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    String? inspectionId,
    String? checklistItemId,
    String? valueJson,
    Value<String?> note = const Value.absent(),
    Value<String?> answeredAtClient = const Value.absent(),
    String? syncStatus,
    int? updatedAtLocal,
  }) => LocalChecklistResponse(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    inspectionId: inspectionId ?? this.inspectionId,
    checklistItemId: checklistItemId ?? this.checklistItemId,
    valueJson: valueJson ?? this.valueJson,
    note: note.present ? note.value : this.note,
    answeredAtClient: answeredAtClient.present
        ? answeredAtClient.value
        : this.answeredAtClient,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
  );
  LocalChecklistResponse copyWithCompanion(
    LocalChecklistResponsesCompanion data,
  ) {
    return LocalChecklistResponse(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      inspectionId: data.inspectionId.present
          ? data.inspectionId.value
          : this.inspectionId,
      checklistItemId: data.checklistItemId.present
          ? data.checklistItemId.value
          : this.checklistItemId,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      note: data.note.present ? data.note.value : this.note,
      answeredAtClient: data.answeredAtClient.present
          ? data.answeredAtClient.value
          : this.answeredAtClient,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAtLocal: data.updatedAtLocal.present
          ? data.updatedAtLocal.value
          : this.updatedAtLocal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalChecklistResponse(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('inspectionId: $inspectionId, ')
          ..write('checklistItemId: $checklistItemId, ')
          ..write('valueJson: $valueJson, ')
          ..write('note: $note, ')
          ..write('answeredAtClient: $answeredAtClient, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    projectId,
    inspectionId,
    checklistItemId,
    valueJson,
    note,
    answeredAtClient,
    syncStatus,
    updatedAtLocal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalChecklistResponse &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.inspectionId == this.inspectionId &&
          other.checklistItemId == this.checklistItemId &&
          other.valueJson == this.valueJson &&
          other.note == this.note &&
          other.answeredAtClient == this.answeredAtClient &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtLocal == this.updatedAtLocal);
}

class LocalChecklistResponsesCompanion
    extends UpdateCompanion<LocalChecklistResponse> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String> inspectionId;
  final Value<String> checklistItemId;
  final Value<String> valueJson;
  final Value<String?> note;
  final Value<String?> answeredAtClient;
  final Value<String> syncStatus;
  final Value<int> updatedAtLocal;
  final Value<int> rowid;
  const LocalChecklistResponsesCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.inspectionId = const Value.absent(),
    this.checklistItemId = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.note = const Value.absent(),
    this.answeredAtClient = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalChecklistResponsesCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    required String inspectionId,
    required String checklistItemId,
    required String valueJson,
    this.note = const Value.absent(),
    this.answeredAtClient = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required int updatedAtLocal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       inspectionId = Value(inspectionId),
       checklistItemId = Value(checklistItemId),
       valueJson = Value(valueJson),
       updatedAtLocal = Value(updatedAtLocal);
  static Insertable<LocalChecklistResponse> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? inspectionId,
    Expression<String>? checklistItemId,
    Expression<String>? valueJson,
    Expression<String>? note,
    Expression<String>? answeredAtClient,
    Expression<String>? syncStatus,
    Expression<int>? updatedAtLocal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (inspectionId != null) 'inspection_id': inspectionId,
      if (checklistItemId != null) 'checklist_item_id': checklistItemId,
      if (valueJson != null) 'value_json': valueJson,
      if (note != null) 'note': note,
      if (answeredAtClient != null) 'answered_at_client': answeredAtClient,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtLocal != null) 'updated_at_local': updatedAtLocal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalChecklistResponsesCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String>? inspectionId,
    Value<String>? checklistItemId,
    Value<String>? valueJson,
    Value<String?>? note,
    Value<String?>? answeredAtClient,
    Value<String>? syncStatus,
    Value<int>? updatedAtLocal,
    Value<int>? rowid,
  }) {
    return LocalChecklistResponsesCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      inspectionId: inspectionId ?? this.inspectionId,
      checklistItemId: checklistItemId ?? this.checklistItemId,
      valueJson: valueJson ?? this.valueJson,
      note: note ?? this.note,
      answeredAtClient: answeredAtClient ?? this.answeredAtClient,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (inspectionId.present) {
      map['inspection_id'] = Variable<String>(inspectionId.value);
    }
    if (checklistItemId.present) {
      map['checklist_item_id'] = Variable<String>(checklistItemId.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (answeredAtClient.present) {
      map['answered_at_client'] = Variable<String>(answeredAtClient.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAtLocal.present) {
      map['updated_at_local'] = Variable<int>(updatedAtLocal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalChecklistResponsesCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('inspectionId: $inspectionId, ')
          ..write('checklistItemId: $checklistItemId, ')
          ..write('valueJson: $valueJson, ')
          ..write('note: $note, ')
          ..write('answeredAtClient: $answeredAtClient, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDefectsTable extends LocalDefects
    with TableInfo<$LocalDefectsTable, LocalDefect> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDefectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCodeMeta = const VerificationMeta(
    'unitCode',
  );
  @override
  late final GeneratedColumn<String> unitCode = GeneratedColumn<String>(
    'unit_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inspectionIdMeta = const VerificationMeta(
    'inspectionId',
  );
  @override
  late final GeneratedColumn<String> inspectionId = GeneratedColumn<String>(
    'inspection_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<String> roomId = GeneratedColumn<String>(
    'room_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roomNameMeta = const VerificationMeta(
    'roomName',
  );
  @override
  late final GeneratedColumn<String> roomName = GeneratedColumn<String>(
    'room_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checklistItemIdMeta = const VerificationMeta(
    'checklistItemId',
  );
  @override
  late final GeneratedColumn<String> checklistItemId = GeneratedColumn<String>(
    'checklist_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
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
  static const VerificationMeta _ownerVisibleMeta = const VerificationMeta(
    'ownerVisible',
  );
  @override
  late final GeneratedColumn<bool> ownerVisible = GeneratedColumn<bool>(
    'owner_visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("owner_visible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _assigneeCompanyIdMeta = const VerificationMeta(
    'assigneeCompanyId',
  );
  @override
  late final GeneratedColumn<String> assigneeCompanyId =
      GeneratedColumn<String>(
        'assignee_company_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _assigneeCompanyNameMeta =
      const VerificationMeta('assigneeCompanyName');
  @override
  late final GeneratedColumn<String> assigneeCompanyName =
      GeneratedColumn<String>(
        'assignee_company_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _technicianUserIdMeta = const VerificationMeta(
    'technicianUserId',
  );
  @override
  late final GeneratedColumn<String> technicianUserId = GeneratedColumn<String>(
    'technician_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deadlineAtMeta = const VerificationMeta(
    'deadlineAt',
  );
  @override
  late final GeneratedColumn<String> deadlineAt = GeneratedColumn<String>(
    'deadline_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _escalationLevelMeta = const VerificationMeta(
    'escalationLevel',
  );
  @override
  late final GeneratedColumn<int> escalationLevel = GeneratedColumn<int>(
    'escalation_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reportedAtClientMeta = const VerificationMeta(
    'reportedAtClient',
  );
  @override
  late final GeneratedColumn<String> reportedAtClient = GeneratedColumn<String>(
    'reported_at_client',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _updatedAtLocalMeta = const VerificationMeta(
    'updatedAtLocal',
  );
  @override
  late final GeneratedColumn<int> updatedAtLocal = GeneratedColumn<int>(
    'updated_at_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtServerMeta = const VerificationMeta(
    'updatedAtServer',
  );
  @override
  late final GeneratedColumn<int> updatedAtServer = GeneratedColumn<int>(
    'updated_at_server',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    unitId,
    unitCode,
    inspectionId,
    roomId,
    roomName,
    checklistItemId,
    code,
    title,
    description,
    category,
    severity,
    status,
    ownerVisible,
    assigneeCompanyId,
    assigneeCompanyName,
    technicianUserId,
    deadlineAt,
    escalationLevel,
    attemptCount,
    reportedAtClient,
    serverVersion,
    syncStatus,
    updatedAtLocal,
    updatedAtServer,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_defects';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDefect> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('unit_code')) {
      context.handle(
        _unitCodeMeta,
        unitCode.isAcceptableOrUnknown(data['unit_code']!, _unitCodeMeta),
      );
    }
    if (data.containsKey('inspection_id')) {
      context.handle(
        _inspectionIdMeta,
        inspectionId.isAcceptableOrUnknown(
          data['inspection_id']!,
          _inspectionIdMeta,
        ),
      );
    }
    if (data.containsKey('room_id')) {
      context.handle(
        _roomIdMeta,
        roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta),
      );
    }
    if (data.containsKey('room_name')) {
      context.handle(
        _roomNameMeta,
        roomName.isAcceptableOrUnknown(data['room_name']!, _roomNameMeta),
      );
    }
    if (data.containsKey('checklist_item_id')) {
      context.handle(
        _checklistItemIdMeta,
        checklistItemId.isAcceptableOrUnknown(
          data['checklist_item_id']!,
          _checklistItemIdMeta,
        ),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('owner_visible')) {
      context.handle(
        _ownerVisibleMeta,
        ownerVisible.isAcceptableOrUnknown(
          data['owner_visible']!,
          _ownerVisibleMeta,
        ),
      );
    }
    if (data.containsKey('assignee_company_id')) {
      context.handle(
        _assigneeCompanyIdMeta,
        assigneeCompanyId.isAcceptableOrUnknown(
          data['assignee_company_id']!,
          _assigneeCompanyIdMeta,
        ),
      );
    }
    if (data.containsKey('assignee_company_name')) {
      context.handle(
        _assigneeCompanyNameMeta,
        assigneeCompanyName.isAcceptableOrUnknown(
          data['assignee_company_name']!,
          _assigneeCompanyNameMeta,
        ),
      );
    }
    if (data.containsKey('technician_user_id')) {
      context.handle(
        _technicianUserIdMeta,
        technicianUserId.isAcceptableOrUnknown(
          data['technician_user_id']!,
          _technicianUserIdMeta,
        ),
      );
    }
    if (data.containsKey('deadline_at')) {
      context.handle(
        _deadlineAtMeta,
        deadlineAt.isAcceptableOrUnknown(data['deadline_at']!, _deadlineAtMeta),
      );
    }
    if (data.containsKey('escalation_level')) {
      context.handle(
        _escalationLevelMeta,
        escalationLevel.isAcceptableOrUnknown(
          data['escalation_level']!,
          _escalationLevelMeta,
        ),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('reported_at_client')) {
      context.handle(
        _reportedAtClientMeta,
        reportedAtClient.isAcceptableOrUnknown(
          data['reported_at_client']!,
          _reportedAtClientMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('updated_at_local')) {
      context.handle(
        _updatedAtLocalMeta,
        updatedAtLocal.isAcceptableOrUnknown(
          data['updated_at_local']!,
          _updatedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtLocalMeta);
    }
    if (data.containsKey('updated_at_server')) {
      context.handle(
        _updatedAtServerMeta,
        updatedAtServer.isAcceptableOrUnknown(
          data['updated_at_server']!,
          _updatedAtServerMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDefect map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDefect(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      unitCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_code'],
      ),
      inspectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inspection_id'],
      ),
      roomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_id'],
      ),
      roomName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_name'],
      ),
      checklistItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checklist_item_id'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      ownerVisible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}owner_visible'],
      )!,
      assigneeCompanyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_company_id'],
      ),
      assigneeCompanyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_company_name'],
      ),
      technicianUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}technician_user_id'],
      ),
      deadlineAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deadline_at'],
      ),
      escalationLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}escalation_level'],
      )!,
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      reportedAtClient: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_at_client'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_local'],
      )!,
      updatedAtServer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_server'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $LocalDefectsTable createAlias(String alias) {
    return $LocalDefectsTable(attachedDatabase, alias);
  }
}

class LocalDefect extends DataClass implements Insertable<LocalDefect> {
  final String id;
  final String organizationId;
  final String projectId;
  final String unitId;
  final String? unitCode;
  final String? inspectionId;
  final String? roomId;
  final String? roomName;
  final String? checklistItemId;
  final String? code;
  final String title;
  final String? description;
  final String category;
  final String severity;
  final String status;
  final bool ownerVisible;
  final String? assigneeCompanyId;
  final String? assigneeCompanyName;
  final String? technicianUserId;
  final String? deadlineAt;
  final int escalationLevel;
  final int attemptCount;
  final String? reportedAtClient;
  final int? serverVersion;
  final String syncStatus;
  final int updatedAtLocal;
  final int? updatedAtServer;
  final int? deletedAt;
  const LocalDefect({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.unitId,
    this.unitCode,
    this.inspectionId,
    this.roomId,
    this.roomName,
    this.checklistItemId,
    this.code,
    required this.title,
    this.description,
    required this.category,
    required this.severity,
    required this.status,
    required this.ownerVisible,
    this.assigneeCompanyId,
    this.assigneeCompanyName,
    this.technicianUserId,
    this.deadlineAt,
    required this.escalationLevel,
    required this.attemptCount,
    this.reportedAtClient,
    this.serverVersion,
    required this.syncStatus,
    required this.updatedAtLocal,
    this.updatedAtServer,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    map['unit_id'] = Variable<String>(unitId);
    if (!nullToAbsent || unitCode != null) {
      map['unit_code'] = Variable<String>(unitCode);
    }
    if (!nullToAbsent || inspectionId != null) {
      map['inspection_id'] = Variable<String>(inspectionId);
    }
    if (!nullToAbsent || roomId != null) {
      map['room_id'] = Variable<String>(roomId);
    }
    if (!nullToAbsent || roomName != null) {
      map['room_name'] = Variable<String>(roomName);
    }
    if (!nullToAbsent || checklistItemId != null) {
      map['checklist_item_id'] = Variable<String>(checklistItemId);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['category'] = Variable<String>(category);
    map['severity'] = Variable<String>(severity);
    map['status'] = Variable<String>(status);
    map['owner_visible'] = Variable<bool>(ownerVisible);
    if (!nullToAbsent || assigneeCompanyId != null) {
      map['assignee_company_id'] = Variable<String>(assigneeCompanyId);
    }
    if (!nullToAbsent || assigneeCompanyName != null) {
      map['assignee_company_name'] = Variable<String>(assigneeCompanyName);
    }
    if (!nullToAbsent || technicianUserId != null) {
      map['technician_user_id'] = Variable<String>(technicianUserId);
    }
    if (!nullToAbsent || deadlineAt != null) {
      map['deadline_at'] = Variable<String>(deadlineAt);
    }
    map['escalation_level'] = Variable<int>(escalationLevel);
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || reportedAtClient != null) {
      map['reported_at_client'] = Variable<String>(reportedAtClient);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<int>(serverVersion);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at_local'] = Variable<int>(updatedAtLocal);
    if (!nullToAbsent || updatedAtServer != null) {
      map['updated_at_server'] = Variable<int>(updatedAtServer);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  LocalDefectsCompanion toCompanion(bool nullToAbsent) {
    return LocalDefectsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      unitId: Value(unitId),
      unitCode: unitCode == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCode),
      inspectionId: inspectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(inspectionId),
      roomId: roomId == null && nullToAbsent
          ? const Value.absent()
          : Value(roomId),
      roomName: roomName == null && nullToAbsent
          ? const Value.absent()
          : Value(roomName),
      checklistItemId: checklistItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(checklistItemId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      category: Value(category),
      severity: Value(severity),
      status: Value(status),
      ownerVisible: Value(ownerVisible),
      assigneeCompanyId: assigneeCompanyId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeCompanyId),
      assigneeCompanyName: assigneeCompanyName == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeCompanyName),
      technicianUserId: technicianUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(technicianUserId),
      deadlineAt: deadlineAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineAt),
      escalationLevel: Value(escalationLevel),
      attemptCount: Value(attemptCount),
      reportedAtClient: reportedAtClient == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedAtClient),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      updatedAtLocal: Value(updatedAtLocal),
      updatedAtServer: updatedAtServer == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAtServer),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalDefect.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDefect(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      unitCode: serializer.fromJson<String?>(json['unitCode']),
      inspectionId: serializer.fromJson<String?>(json['inspectionId']),
      roomId: serializer.fromJson<String?>(json['roomId']),
      roomName: serializer.fromJson<String?>(json['roomName']),
      checklistItemId: serializer.fromJson<String?>(json['checklistItemId']),
      code: serializer.fromJson<String?>(json['code']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      severity: serializer.fromJson<String>(json['severity']),
      status: serializer.fromJson<String>(json['status']),
      ownerVisible: serializer.fromJson<bool>(json['ownerVisible']),
      assigneeCompanyId: serializer.fromJson<String?>(
        json['assigneeCompanyId'],
      ),
      assigneeCompanyName: serializer.fromJson<String?>(
        json['assigneeCompanyName'],
      ),
      technicianUserId: serializer.fromJson<String?>(json['technicianUserId']),
      deadlineAt: serializer.fromJson<String?>(json['deadlineAt']),
      escalationLevel: serializer.fromJson<int>(json['escalationLevel']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      reportedAtClient: serializer.fromJson<String?>(json['reportedAtClient']),
      serverVersion: serializer.fromJson<int?>(json['serverVersion']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAtLocal: serializer.fromJson<int>(json['updatedAtLocal']),
      updatedAtServer: serializer.fromJson<int?>(json['updatedAtServer']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'unitId': serializer.toJson<String>(unitId),
      'unitCode': serializer.toJson<String?>(unitCode),
      'inspectionId': serializer.toJson<String?>(inspectionId),
      'roomId': serializer.toJson<String?>(roomId),
      'roomName': serializer.toJson<String?>(roomName),
      'checklistItemId': serializer.toJson<String?>(checklistItemId),
      'code': serializer.toJson<String?>(code),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'category': serializer.toJson<String>(category),
      'severity': serializer.toJson<String>(severity),
      'status': serializer.toJson<String>(status),
      'ownerVisible': serializer.toJson<bool>(ownerVisible),
      'assigneeCompanyId': serializer.toJson<String?>(assigneeCompanyId),
      'assigneeCompanyName': serializer.toJson<String?>(assigneeCompanyName),
      'technicianUserId': serializer.toJson<String?>(technicianUserId),
      'deadlineAt': serializer.toJson<String?>(deadlineAt),
      'escalationLevel': serializer.toJson<int>(escalationLevel),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'reportedAtClient': serializer.toJson<String?>(reportedAtClient),
      'serverVersion': serializer.toJson<int?>(serverVersion),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAtLocal': serializer.toJson<int>(updatedAtLocal),
      'updatedAtServer': serializer.toJson<int?>(updatedAtServer),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  LocalDefect copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    String? unitId,
    Value<String?> unitCode = const Value.absent(),
    Value<String?> inspectionId = const Value.absent(),
    Value<String?> roomId = const Value.absent(),
    Value<String?> roomName = const Value.absent(),
    Value<String?> checklistItemId = const Value.absent(),
    Value<String?> code = const Value.absent(),
    String? title,
    Value<String?> description = const Value.absent(),
    String? category,
    String? severity,
    String? status,
    bool? ownerVisible,
    Value<String?> assigneeCompanyId = const Value.absent(),
    Value<String?> assigneeCompanyName = const Value.absent(),
    Value<String?> technicianUserId = const Value.absent(),
    Value<String?> deadlineAt = const Value.absent(),
    int? escalationLevel,
    int? attemptCount,
    Value<String?> reportedAtClient = const Value.absent(),
    Value<int?> serverVersion = const Value.absent(),
    String? syncStatus,
    int? updatedAtLocal,
    Value<int?> updatedAtServer = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => LocalDefect(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    unitId: unitId ?? this.unitId,
    unitCode: unitCode.present ? unitCode.value : this.unitCode,
    inspectionId: inspectionId.present ? inspectionId.value : this.inspectionId,
    roomId: roomId.present ? roomId.value : this.roomId,
    roomName: roomName.present ? roomName.value : this.roomName,
    checklistItemId: checklistItemId.present
        ? checklistItemId.value
        : this.checklistItemId,
    code: code.present ? code.value : this.code,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    category: category ?? this.category,
    severity: severity ?? this.severity,
    status: status ?? this.status,
    ownerVisible: ownerVisible ?? this.ownerVisible,
    assigneeCompanyId: assigneeCompanyId.present
        ? assigneeCompanyId.value
        : this.assigneeCompanyId,
    assigneeCompanyName: assigneeCompanyName.present
        ? assigneeCompanyName.value
        : this.assigneeCompanyName,
    technicianUserId: technicianUserId.present
        ? technicianUserId.value
        : this.technicianUserId,
    deadlineAt: deadlineAt.present ? deadlineAt.value : this.deadlineAt,
    escalationLevel: escalationLevel ?? this.escalationLevel,
    attemptCount: attemptCount ?? this.attemptCount,
    reportedAtClient: reportedAtClient.present
        ? reportedAtClient.value
        : this.reportedAtClient,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
    updatedAtServer: updatedAtServer.present
        ? updatedAtServer.value
        : this.updatedAtServer,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalDefect copyWithCompanion(LocalDefectsCompanion data) {
    return LocalDefect(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      unitCode: data.unitCode.present ? data.unitCode.value : this.unitCode,
      inspectionId: data.inspectionId.present
          ? data.inspectionId.value
          : this.inspectionId,
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      roomName: data.roomName.present ? data.roomName.value : this.roomName,
      checklistItemId: data.checklistItemId.present
          ? data.checklistItemId.value
          : this.checklistItemId,
      code: data.code.present ? data.code.value : this.code,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      severity: data.severity.present ? data.severity.value : this.severity,
      status: data.status.present ? data.status.value : this.status,
      ownerVisible: data.ownerVisible.present
          ? data.ownerVisible.value
          : this.ownerVisible,
      assigneeCompanyId: data.assigneeCompanyId.present
          ? data.assigneeCompanyId.value
          : this.assigneeCompanyId,
      assigneeCompanyName: data.assigneeCompanyName.present
          ? data.assigneeCompanyName.value
          : this.assigneeCompanyName,
      technicianUserId: data.technicianUserId.present
          ? data.technicianUserId.value
          : this.technicianUserId,
      deadlineAt: data.deadlineAt.present
          ? data.deadlineAt.value
          : this.deadlineAt,
      escalationLevel: data.escalationLevel.present
          ? data.escalationLevel.value
          : this.escalationLevel,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      reportedAtClient: data.reportedAtClient.present
          ? data.reportedAtClient.value
          : this.reportedAtClient,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAtLocal: data.updatedAtLocal.present
          ? data.updatedAtLocal.value
          : this.updatedAtLocal,
      updatedAtServer: data.updatedAtServer.present
          ? data.updatedAtServer.value
          : this.updatedAtServer,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDefect(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitId: $unitId, ')
          ..write('unitCode: $unitCode, ')
          ..write('inspectionId: $inspectionId, ')
          ..write('roomId: $roomId, ')
          ..write('roomName: $roomName, ')
          ..write('checklistItemId: $checklistItemId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('ownerVisible: $ownerVisible, ')
          ..write('assigneeCompanyId: $assigneeCompanyId, ')
          ..write('assigneeCompanyName: $assigneeCompanyName, ')
          ..write('technicianUserId: $technicianUserId, ')
          ..write('deadlineAt: $deadlineAt, ')
          ..write('escalationLevel: $escalationLevel, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('reportedAtClient: $reportedAtClient, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    organizationId,
    projectId,
    unitId,
    unitCode,
    inspectionId,
    roomId,
    roomName,
    checklistItemId,
    code,
    title,
    description,
    category,
    severity,
    status,
    ownerVisible,
    assigneeCompanyId,
    assigneeCompanyName,
    technicianUserId,
    deadlineAt,
    escalationLevel,
    attemptCount,
    reportedAtClient,
    serverVersion,
    syncStatus,
    updatedAtLocal,
    updatedAtServer,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDefect &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.unitId == this.unitId &&
          other.unitCode == this.unitCode &&
          other.inspectionId == this.inspectionId &&
          other.roomId == this.roomId &&
          other.roomName == this.roomName &&
          other.checklistItemId == this.checklistItemId &&
          other.code == this.code &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.severity == this.severity &&
          other.status == this.status &&
          other.ownerVisible == this.ownerVisible &&
          other.assigneeCompanyId == this.assigneeCompanyId &&
          other.assigneeCompanyName == this.assigneeCompanyName &&
          other.technicianUserId == this.technicianUserId &&
          other.deadlineAt == this.deadlineAt &&
          other.escalationLevel == this.escalationLevel &&
          other.attemptCount == this.attemptCount &&
          other.reportedAtClient == this.reportedAtClient &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtLocal == this.updatedAtLocal &&
          other.updatedAtServer == this.updatedAtServer &&
          other.deletedAt == this.deletedAt);
}

class LocalDefectsCompanion extends UpdateCompanion<LocalDefect> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String> unitId;
  final Value<String?> unitCode;
  final Value<String?> inspectionId;
  final Value<String?> roomId;
  final Value<String?> roomName;
  final Value<String?> checklistItemId;
  final Value<String?> code;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> category;
  final Value<String> severity;
  final Value<String> status;
  final Value<bool> ownerVisible;
  final Value<String?> assigneeCompanyId;
  final Value<String?> assigneeCompanyName;
  final Value<String?> technicianUserId;
  final Value<String?> deadlineAt;
  final Value<int> escalationLevel;
  final Value<int> attemptCount;
  final Value<String?> reportedAtClient;
  final Value<int?> serverVersion;
  final Value<String> syncStatus;
  final Value<int> updatedAtLocal;
  final Value<int?> updatedAtServer;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const LocalDefectsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.unitCode = const Value.absent(),
    this.inspectionId = const Value.absent(),
    this.roomId = const Value.absent(),
    this.roomName = const Value.absent(),
    this.checklistItemId = const Value.absent(),
    this.code = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.severity = const Value.absent(),
    this.status = const Value.absent(),
    this.ownerVisible = const Value.absent(),
    this.assigneeCompanyId = const Value.absent(),
    this.assigneeCompanyName = const Value.absent(),
    this.technicianUserId = const Value.absent(),
    this.deadlineAt = const Value.absent(),
    this.escalationLevel = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.reportedAtClient = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtLocal = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDefectsCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    required String unitId,
    this.unitCode = const Value.absent(),
    this.inspectionId = const Value.absent(),
    this.roomId = const Value.absent(),
    this.roomName = const Value.absent(),
    this.checklistItemId = const Value.absent(),
    this.code = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    required String category,
    required String severity,
    required String status,
    this.ownerVisible = const Value.absent(),
    this.assigneeCompanyId = const Value.absent(),
    this.assigneeCompanyName = const Value.absent(),
    this.technicianUserId = const Value.absent(),
    this.deadlineAt = const Value.absent(),
    this.escalationLevel = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.reportedAtClient = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required int updatedAtLocal,
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       unitId = Value(unitId),
       title = Value(title),
       category = Value(category),
       severity = Value(severity),
       status = Value(status),
       updatedAtLocal = Value(updatedAtLocal);
  static Insertable<LocalDefect> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? unitId,
    Expression<String>? unitCode,
    Expression<String>? inspectionId,
    Expression<String>? roomId,
    Expression<String>? roomName,
    Expression<String>? checklistItemId,
    Expression<String>? code,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? severity,
    Expression<String>? status,
    Expression<bool>? ownerVisible,
    Expression<String>? assigneeCompanyId,
    Expression<String>? assigneeCompanyName,
    Expression<String>? technicianUserId,
    Expression<String>? deadlineAt,
    Expression<int>? escalationLevel,
    Expression<int>? attemptCount,
    Expression<String>? reportedAtClient,
    Expression<int>? serverVersion,
    Expression<String>? syncStatus,
    Expression<int>? updatedAtLocal,
    Expression<int>? updatedAtServer,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (unitId != null) 'unit_id': unitId,
      if (unitCode != null) 'unit_code': unitCode,
      if (inspectionId != null) 'inspection_id': inspectionId,
      if (roomId != null) 'room_id': roomId,
      if (roomName != null) 'room_name': roomName,
      if (checklistItemId != null) 'checklist_item_id': checklistItemId,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (severity != null) 'severity': severity,
      if (status != null) 'status': status,
      if (ownerVisible != null) 'owner_visible': ownerVisible,
      if (assigneeCompanyId != null) 'assignee_company_id': assigneeCompanyId,
      if (assigneeCompanyName != null)
        'assignee_company_name': assigneeCompanyName,
      if (technicianUserId != null) 'technician_user_id': technicianUserId,
      if (deadlineAt != null) 'deadline_at': deadlineAt,
      if (escalationLevel != null) 'escalation_level': escalationLevel,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (reportedAtClient != null) 'reported_at_client': reportedAtClient,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtLocal != null) 'updated_at_local': updatedAtLocal,
      if (updatedAtServer != null) 'updated_at_server': updatedAtServer,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDefectsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String>? unitId,
    Value<String?>? unitCode,
    Value<String?>? inspectionId,
    Value<String?>? roomId,
    Value<String?>? roomName,
    Value<String?>? checklistItemId,
    Value<String?>? code,
    Value<String>? title,
    Value<String?>? description,
    Value<String>? category,
    Value<String>? severity,
    Value<String>? status,
    Value<bool>? ownerVisible,
    Value<String?>? assigneeCompanyId,
    Value<String?>? assigneeCompanyName,
    Value<String?>? technicianUserId,
    Value<String?>? deadlineAt,
    Value<int>? escalationLevel,
    Value<int>? attemptCount,
    Value<String?>? reportedAtClient,
    Value<int?>? serverVersion,
    Value<String>? syncStatus,
    Value<int>? updatedAtLocal,
    Value<int?>? updatedAtServer,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return LocalDefectsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      unitId: unitId ?? this.unitId,
      unitCode: unitCode ?? this.unitCode,
      inspectionId: inspectionId ?? this.inspectionId,
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      checklistItemId: checklistItemId ?? this.checklistItemId,
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      ownerVisible: ownerVisible ?? this.ownerVisible,
      assigneeCompanyId: assigneeCompanyId ?? this.assigneeCompanyId,
      assigneeCompanyName: assigneeCompanyName ?? this.assigneeCompanyName,
      technicianUserId: technicianUserId ?? this.technicianUserId,
      deadlineAt: deadlineAt ?? this.deadlineAt,
      escalationLevel: escalationLevel ?? this.escalationLevel,
      attemptCount: attemptCount ?? this.attemptCount,
      reportedAtClient: reportedAtClient ?? this.reportedAtClient,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
      updatedAtServer: updatedAtServer ?? this.updatedAtServer,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (unitCode.present) {
      map['unit_code'] = Variable<String>(unitCode.value);
    }
    if (inspectionId.present) {
      map['inspection_id'] = Variable<String>(inspectionId.value);
    }
    if (roomId.present) {
      map['room_id'] = Variable<String>(roomId.value);
    }
    if (roomName.present) {
      map['room_name'] = Variable<String>(roomName.value);
    }
    if (checklistItemId.present) {
      map['checklist_item_id'] = Variable<String>(checklistItemId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (ownerVisible.present) {
      map['owner_visible'] = Variable<bool>(ownerVisible.value);
    }
    if (assigneeCompanyId.present) {
      map['assignee_company_id'] = Variable<String>(assigneeCompanyId.value);
    }
    if (assigneeCompanyName.present) {
      map['assignee_company_name'] = Variable<String>(
        assigneeCompanyName.value,
      );
    }
    if (technicianUserId.present) {
      map['technician_user_id'] = Variable<String>(technicianUserId.value);
    }
    if (deadlineAt.present) {
      map['deadline_at'] = Variable<String>(deadlineAt.value);
    }
    if (escalationLevel.present) {
      map['escalation_level'] = Variable<int>(escalationLevel.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (reportedAtClient.present) {
      map['reported_at_client'] = Variable<String>(reportedAtClient.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAtLocal.present) {
      map['updated_at_local'] = Variable<int>(updatedAtLocal.value);
    }
    if (updatedAtServer.present) {
      map['updated_at_server'] = Variable<int>(updatedAtServer.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDefectsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitId: $unitId, ')
          ..write('unitCode: $unitCode, ')
          ..write('inspectionId: $inspectionId, ')
          ..write('roomId: $roomId, ')
          ..write('roomName: $roomName, ')
          ..write('checklistItemId: $checklistItemId, ')
          ..write('code: $code, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('severity: $severity, ')
          ..write('status: $status, ')
          ..write('ownerVisible: $ownerVisible, ')
          ..write('assigneeCompanyId: $assigneeCompanyId, ')
          ..write('assigneeCompanyName: $assigneeCompanyName, ')
          ..write('technicianUserId: $technicianUserId, ')
          ..write('deadlineAt: $deadlineAt, ')
          ..write('escalationLevel: $escalationLevel, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('reportedAtClient: $reportedAtClient, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalEvidenceTable extends LocalEvidence
    with TableInfo<$LocalEvidenceTable, LocalEvidenceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalEvidenceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defectIdMeta = const VerificationMeta(
    'defectId',
  );
  @override
  late final GeneratedColumn<String> defectId = GeneratedColumn<String>(
    'defect_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inspectionIdMeta = const VerificationMeta(
    'inspectionId',
  );
  @override
  late final GeneratedColumn<String> inspectionId = GeneratedColumn<String>(
    'inspection_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checklistItemIdMeta = const VerificationMeta(
    'checklistItemId',
  );
  @override
  late final GeneratedColumn<String> checklistItemId = GeneratedColumn<String>(
    'checklist_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbUrlMeta = const VerificationMeta(
    'thumbUrl',
  );
  @override
  late final GeneratedColumn<String> thumbUrl = GeneratedColumn<String>(
    'thumb_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayUrlMeta = const VerificationMeta(
    'displayUrl',
  );
  @override
  late final GeneratedColumn<String> displayUrl = GeneratedColumn<String>(
    'display_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceCapturedAtMeta = const VerificationMeta(
    'deviceCapturedAt',
  );
  @override
  late final GeneratedColumn<String> deviceCapturedAt = GeneratedColumn<String>(
    'device_captured_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverReceivedAtMeta = const VerificationMeta(
    'serverReceivedAt',
  );
  @override
  late final GeneratedColumn<String> serverReceivedAt = GeneratedColumn<String>(
    'server_received_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpsLatMeta = const VerificationMeta('gpsLat');
  @override
  late final GeneratedColumn<double> gpsLat = GeneratedColumn<double>(
    'gps_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpsLngMeta = const VerificationMeta('gpsLng');
  @override
  late final GeneratedColumn<double> gpsLng = GeneratedColumn<double>(
    'gps_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpsAccuracyMetersMeta = const VerificationMeta(
    'gpsAccuracyMeters',
  );
  @override
  late final GeneratedColumn<double> gpsAccuracyMeters =
      GeneratedColumn<double>(
        'gps_accuracy_meters',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deviceModelMeta = const VerificationMeta(
    'deviceModel',
  );
  @override
  late final GeneratedColumn<String> deviceModel = GeneratedColumn<String>(
    'device_model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _annotationsJsonMeta = const VerificationMeta(
    'annotationsJson',
  );
  @override
  late final GeneratedColumn<String> annotationsJson = GeneratedColumn<String>(
    'annotations_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _annotationsVersionMeta =
      const VerificationMeta('annotationsVersion');
  @override
  late final GeneratedColumn<int> annotationsVersion = GeneratedColumn<int>(
    'annotations_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _voidedAtMeta = const VerificationMeta(
    'voidedAt',
  );
  @override
  late final GeneratedColumn<String> voidedAt = GeneratedColumn<String>(
    'voided_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voidReasonMeta = const VerificationMeta(
    'voidReason',
  );
  @override
  late final GeneratedColumn<String> voidReason = GeneratedColumn<String>(
    'void_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _updatedAtLocalMeta = const VerificationMeta(
    'updatedAtLocal',
  );
  @override
  late final GeneratedColumn<int> updatedAtLocal = GeneratedColumn<int>(
    'updated_at_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    defectId,
    inspectionId,
    checklistItemId,
    kind,
    localPath,
    thumbUrl,
    displayUrl,
    sha256,
    deviceCapturedAt,
    serverReceivedAt,
    gpsLat,
    gpsLng,
    gpsAccuracyMeters,
    deviceModel,
    annotationsJson,
    annotationsVersion,
    voidedAt,
    voidReason,
    syncStatus,
    updatedAtLocal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_evidence';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalEvidenceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('defect_id')) {
      context.handle(
        _defectIdMeta,
        defectId.isAcceptableOrUnknown(data['defect_id']!, _defectIdMeta),
      );
    }
    if (data.containsKey('inspection_id')) {
      context.handle(
        _inspectionIdMeta,
        inspectionId.isAcceptableOrUnknown(
          data['inspection_id']!,
          _inspectionIdMeta,
        ),
      );
    }
    if (data.containsKey('checklist_item_id')) {
      context.handle(
        _checklistItemIdMeta,
        checklistItemId.isAcceptableOrUnknown(
          data['checklist_item_id']!,
          _checklistItemIdMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('thumb_url')) {
      context.handle(
        _thumbUrlMeta,
        thumbUrl.isAcceptableOrUnknown(data['thumb_url']!, _thumbUrlMeta),
      );
    }
    if (data.containsKey('display_url')) {
      context.handle(
        _displayUrlMeta,
        displayUrl.isAcceptableOrUnknown(data['display_url']!, _displayUrlMeta),
      );
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    }
    if (data.containsKey('device_captured_at')) {
      context.handle(
        _deviceCapturedAtMeta,
        deviceCapturedAt.isAcceptableOrUnknown(
          data['device_captured_at']!,
          _deviceCapturedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_received_at')) {
      context.handle(
        _serverReceivedAtMeta,
        serverReceivedAt.isAcceptableOrUnknown(
          data['server_received_at']!,
          _serverReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('gps_lat')) {
      context.handle(
        _gpsLatMeta,
        gpsLat.isAcceptableOrUnknown(data['gps_lat']!, _gpsLatMeta),
      );
    }
    if (data.containsKey('gps_lng')) {
      context.handle(
        _gpsLngMeta,
        gpsLng.isAcceptableOrUnknown(data['gps_lng']!, _gpsLngMeta),
      );
    }
    if (data.containsKey('gps_accuracy_meters')) {
      context.handle(
        _gpsAccuracyMetersMeta,
        gpsAccuracyMeters.isAcceptableOrUnknown(
          data['gps_accuracy_meters']!,
          _gpsAccuracyMetersMeta,
        ),
      );
    }
    if (data.containsKey('device_model')) {
      context.handle(
        _deviceModelMeta,
        deviceModel.isAcceptableOrUnknown(
          data['device_model']!,
          _deviceModelMeta,
        ),
      );
    }
    if (data.containsKey('annotations_json')) {
      context.handle(
        _annotationsJsonMeta,
        annotationsJson.isAcceptableOrUnknown(
          data['annotations_json']!,
          _annotationsJsonMeta,
        ),
      );
    }
    if (data.containsKey('annotations_version')) {
      context.handle(
        _annotationsVersionMeta,
        annotationsVersion.isAcceptableOrUnknown(
          data['annotations_version']!,
          _annotationsVersionMeta,
        ),
      );
    }
    if (data.containsKey('voided_at')) {
      context.handle(
        _voidedAtMeta,
        voidedAt.isAcceptableOrUnknown(data['voided_at']!, _voidedAtMeta),
      );
    }
    if (data.containsKey('void_reason')) {
      context.handle(
        _voidReasonMeta,
        voidReason.isAcceptableOrUnknown(data['void_reason']!, _voidReasonMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('updated_at_local')) {
      context.handle(
        _updatedAtLocalMeta,
        updatedAtLocal.isAcceptableOrUnknown(
          data['updated_at_local']!,
          _updatedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtLocalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalEvidenceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalEvidenceData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      defectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defect_id'],
      ),
      inspectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inspection_id'],
      ),
      checklistItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checklist_item_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      thumbUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_url'],
      ),
      displayUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_url'],
      ),
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      ),
      deviceCapturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_captured_at'],
      ),
      serverReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_received_at'],
      ),
      gpsLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_lat'],
      ),
      gpsLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_lng'],
      ),
      gpsAccuracyMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_accuracy_meters'],
      ),
      deviceModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_model'],
      ),
      annotationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}annotations_json'],
      ),
      annotationsVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annotations_version'],
      )!,
      voidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voided_at'],
      ),
      voidReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}void_reason'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_local'],
      )!,
    );
  }

  @override
  $LocalEvidenceTable createAlias(String alias) {
    return $LocalEvidenceTable(attachedDatabase, alias);
  }
}

class LocalEvidenceData extends DataClass
    implements Insertable<LocalEvidenceData> {
  final String id;
  final String organizationId;
  final String projectId;
  final String? defectId;
  final String? inspectionId;
  final String? checklistItemId;
  final String kind;
  final String? localPath;
  final String? thumbUrl;
  final String? displayUrl;
  final String? sha256;
  final String? deviceCapturedAt;
  final String? serverReceivedAt;
  final double? gpsLat;
  final double? gpsLng;
  final double? gpsAccuracyMeters;
  final String? deviceModel;
  final String? annotationsJson;
  final int annotationsVersion;
  final String? voidedAt;
  final String? voidReason;
  final String syncStatus;
  final int updatedAtLocal;
  const LocalEvidenceData({
    required this.id,
    required this.organizationId,
    required this.projectId,
    this.defectId,
    this.inspectionId,
    this.checklistItemId,
    required this.kind,
    this.localPath,
    this.thumbUrl,
    this.displayUrl,
    this.sha256,
    this.deviceCapturedAt,
    this.serverReceivedAt,
    this.gpsLat,
    this.gpsLng,
    this.gpsAccuracyMeters,
    this.deviceModel,
    this.annotationsJson,
    required this.annotationsVersion,
    this.voidedAt,
    this.voidReason,
    required this.syncStatus,
    required this.updatedAtLocal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    if (!nullToAbsent || defectId != null) {
      map['defect_id'] = Variable<String>(defectId);
    }
    if (!nullToAbsent || inspectionId != null) {
      map['inspection_id'] = Variable<String>(inspectionId);
    }
    if (!nullToAbsent || checklistItemId != null) {
      map['checklist_item_id'] = Variable<String>(checklistItemId);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    if (!nullToAbsent || thumbUrl != null) {
      map['thumb_url'] = Variable<String>(thumbUrl);
    }
    if (!nullToAbsent || displayUrl != null) {
      map['display_url'] = Variable<String>(displayUrl);
    }
    if (!nullToAbsent || sha256 != null) {
      map['sha256'] = Variable<String>(sha256);
    }
    if (!nullToAbsent || deviceCapturedAt != null) {
      map['device_captured_at'] = Variable<String>(deviceCapturedAt);
    }
    if (!nullToAbsent || serverReceivedAt != null) {
      map['server_received_at'] = Variable<String>(serverReceivedAt);
    }
    if (!nullToAbsent || gpsLat != null) {
      map['gps_lat'] = Variable<double>(gpsLat);
    }
    if (!nullToAbsent || gpsLng != null) {
      map['gps_lng'] = Variable<double>(gpsLng);
    }
    if (!nullToAbsent || gpsAccuracyMeters != null) {
      map['gps_accuracy_meters'] = Variable<double>(gpsAccuracyMeters);
    }
    if (!nullToAbsent || deviceModel != null) {
      map['device_model'] = Variable<String>(deviceModel);
    }
    if (!nullToAbsent || annotationsJson != null) {
      map['annotations_json'] = Variable<String>(annotationsJson);
    }
    map['annotations_version'] = Variable<int>(annotationsVersion);
    if (!nullToAbsent || voidedAt != null) {
      map['voided_at'] = Variable<String>(voidedAt);
    }
    if (!nullToAbsent || voidReason != null) {
      map['void_reason'] = Variable<String>(voidReason);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at_local'] = Variable<int>(updatedAtLocal);
    return map;
  }

  LocalEvidenceCompanion toCompanion(bool nullToAbsent) {
    return LocalEvidenceCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      defectId: defectId == null && nullToAbsent
          ? const Value.absent()
          : Value(defectId),
      inspectionId: inspectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(inspectionId),
      checklistItemId: checklistItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(checklistItemId),
      kind: Value(kind),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      thumbUrl: thumbUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbUrl),
      displayUrl: displayUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(displayUrl),
      sha256: sha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(sha256),
      deviceCapturedAt: deviceCapturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceCapturedAt),
      serverReceivedAt: serverReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverReceivedAt),
      gpsLat: gpsLat == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsLat),
      gpsLng: gpsLng == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsLng),
      gpsAccuracyMeters: gpsAccuracyMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsAccuracyMeters),
      deviceModel: deviceModel == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceModel),
      annotationsJson: annotationsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(annotationsJson),
      annotationsVersion: Value(annotationsVersion),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      voidReason: voidReason == null && nullToAbsent
          ? const Value.absent()
          : Value(voidReason),
      syncStatus: Value(syncStatus),
      updatedAtLocal: Value(updatedAtLocal),
    );
  }

  factory LocalEvidenceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalEvidenceData(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      defectId: serializer.fromJson<String?>(json['defectId']),
      inspectionId: serializer.fromJson<String?>(json['inspectionId']),
      checklistItemId: serializer.fromJson<String?>(json['checklistItemId']),
      kind: serializer.fromJson<String>(json['kind']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      thumbUrl: serializer.fromJson<String?>(json['thumbUrl']),
      displayUrl: serializer.fromJson<String?>(json['displayUrl']),
      sha256: serializer.fromJson<String?>(json['sha256']),
      deviceCapturedAt: serializer.fromJson<String?>(json['deviceCapturedAt']),
      serverReceivedAt: serializer.fromJson<String?>(json['serverReceivedAt']),
      gpsLat: serializer.fromJson<double?>(json['gpsLat']),
      gpsLng: serializer.fromJson<double?>(json['gpsLng']),
      gpsAccuracyMeters: serializer.fromJson<double?>(
        json['gpsAccuracyMeters'],
      ),
      deviceModel: serializer.fromJson<String?>(json['deviceModel']),
      annotationsJson: serializer.fromJson<String?>(json['annotationsJson']),
      annotationsVersion: serializer.fromJson<int>(json['annotationsVersion']),
      voidedAt: serializer.fromJson<String?>(json['voidedAt']),
      voidReason: serializer.fromJson<String?>(json['voidReason']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAtLocal: serializer.fromJson<int>(json['updatedAtLocal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'defectId': serializer.toJson<String?>(defectId),
      'inspectionId': serializer.toJson<String?>(inspectionId),
      'checklistItemId': serializer.toJson<String?>(checklistItemId),
      'kind': serializer.toJson<String>(kind),
      'localPath': serializer.toJson<String?>(localPath),
      'thumbUrl': serializer.toJson<String?>(thumbUrl),
      'displayUrl': serializer.toJson<String?>(displayUrl),
      'sha256': serializer.toJson<String?>(sha256),
      'deviceCapturedAt': serializer.toJson<String?>(deviceCapturedAt),
      'serverReceivedAt': serializer.toJson<String?>(serverReceivedAt),
      'gpsLat': serializer.toJson<double?>(gpsLat),
      'gpsLng': serializer.toJson<double?>(gpsLng),
      'gpsAccuracyMeters': serializer.toJson<double?>(gpsAccuracyMeters),
      'deviceModel': serializer.toJson<String?>(deviceModel),
      'annotationsJson': serializer.toJson<String?>(annotationsJson),
      'annotationsVersion': serializer.toJson<int>(annotationsVersion),
      'voidedAt': serializer.toJson<String?>(voidedAt),
      'voidReason': serializer.toJson<String?>(voidReason),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAtLocal': serializer.toJson<int>(updatedAtLocal),
    };
  }

  LocalEvidenceData copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    Value<String?> defectId = const Value.absent(),
    Value<String?> inspectionId = const Value.absent(),
    Value<String?> checklistItemId = const Value.absent(),
    String? kind,
    Value<String?> localPath = const Value.absent(),
    Value<String?> thumbUrl = const Value.absent(),
    Value<String?> displayUrl = const Value.absent(),
    Value<String?> sha256 = const Value.absent(),
    Value<String?> deviceCapturedAt = const Value.absent(),
    Value<String?> serverReceivedAt = const Value.absent(),
    Value<double?> gpsLat = const Value.absent(),
    Value<double?> gpsLng = const Value.absent(),
    Value<double?> gpsAccuracyMeters = const Value.absent(),
    Value<String?> deviceModel = const Value.absent(),
    Value<String?> annotationsJson = const Value.absent(),
    int? annotationsVersion,
    Value<String?> voidedAt = const Value.absent(),
    Value<String?> voidReason = const Value.absent(),
    String? syncStatus,
    int? updatedAtLocal,
  }) => LocalEvidenceData(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    defectId: defectId.present ? defectId.value : this.defectId,
    inspectionId: inspectionId.present ? inspectionId.value : this.inspectionId,
    checklistItemId: checklistItemId.present
        ? checklistItemId.value
        : this.checklistItemId,
    kind: kind ?? this.kind,
    localPath: localPath.present ? localPath.value : this.localPath,
    thumbUrl: thumbUrl.present ? thumbUrl.value : this.thumbUrl,
    displayUrl: displayUrl.present ? displayUrl.value : this.displayUrl,
    sha256: sha256.present ? sha256.value : this.sha256,
    deviceCapturedAt: deviceCapturedAt.present
        ? deviceCapturedAt.value
        : this.deviceCapturedAt,
    serverReceivedAt: serverReceivedAt.present
        ? serverReceivedAt.value
        : this.serverReceivedAt,
    gpsLat: gpsLat.present ? gpsLat.value : this.gpsLat,
    gpsLng: gpsLng.present ? gpsLng.value : this.gpsLng,
    gpsAccuracyMeters: gpsAccuracyMeters.present
        ? gpsAccuracyMeters.value
        : this.gpsAccuracyMeters,
    deviceModel: deviceModel.present ? deviceModel.value : this.deviceModel,
    annotationsJson: annotationsJson.present
        ? annotationsJson.value
        : this.annotationsJson,
    annotationsVersion: annotationsVersion ?? this.annotationsVersion,
    voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
    voidReason: voidReason.present ? voidReason.value : this.voidReason,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
  );
  LocalEvidenceData copyWithCompanion(LocalEvidenceCompanion data) {
    return LocalEvidenceData(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      defectId: data.defectId.present ? data.defectId.value : this.defectId,
      inspectionId: data.inspectionId.present
          ? data.inspectionId.value
          : this.inspectionId,
      checklistItemId: data.checklistItemId.present
          ? data.checklistItemId.value
          : this.checklistItemId,
      kind: data.kind.present ? data.kind.value : this.kind,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      thumbUrl: data.thumbUrl.present ? data.thumbUrl.value : this.thumbUrl,
      displayUrl: data.displayUrl.present
          ? data.displayUrl.value
          : this.displayUrl,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      deviceCapturedAt: data.deviceCapturedAt.present
          ? data.deviceCapturedAt.value
          : this.deviceCapturedAt,
      serverReceivedAt: data.serverReceivedAt.present
          ? data.serverReceivedAt.value
          : this.serverReceivedAt,
      gpsLat: data.gpsLat.present ? data.gpsLat.value : this.gpsLat,
      gpsLng: data.gpsLng.present ? data.gpsLng.value : this.gpsLng,
      gpsAccuracyMeters: data.gpsAccuracyMeters.present
          ? data.gpsAccuracyMeters.value
          : this.gpsAccuracyMeters,
      deviceModel: data.deviceModel.present
          ? data.deviceModel.value
          : this.deviceModel,
      annotationsJson: data.annotationsJson.present
          ? data.annotationsJson.value
          : this.annotationsJson,
      annotationsVersion: data.annotationsVersion.present
          ? data.annotationsVersion.value
          : this.annotationsVersion,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      voidReason: data.voidReason.present
          ? data.voidReason.value
          : this.voidReason,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAtLocal: data.updatedAtLocal.present
          ? data.updatedAtLocal.value
          : this.updatedAtLocal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalEvidenceData(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('defectId: $defectId, ')
          ..write('inspectionId: $inspectionId, ')
          ..write('checklistItemId: $checklistItemId, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('displayUrl: $displayUrl, ')
          ..write('sha256: $sha256, ')
          ..write('deviceCapturedAt: $deviceCapturedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('gpsLat: $gpsLat, ')
          ..write('gpsLng: $gpsLng, ')
          ..write('gpsAccuracyMeters: $gpsAccuracyMeters, ')
          ..write('deviceModel: $deviceModel, ')
          ..write('annotationsJson: $annotationsJson, ')
          ..write('annotationsVersion: $annotationsVersion, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('voidReason: $voidReason, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    organizationId,
    projectId,
    defectId,
    inspectionId,
    checklistItemId,
    kind,
    localPath,
    thumbUrl,
    displayUrl,
    sha256,
    deviceCapturedAt,
    serverReceivedAt,
    gpsLat,
    gpsLng,
    gpsAccuracyMeters,
    deviceModel,
    annotationsJson,
    annotationsVersion,
    voidedAt,
    voidReason,
    syncStatus,
    updatedAtLocal,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalEvidenceData &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.defectId == this.defectId &&
          other.inspectionId == this.inspectionId &&
          other.checklistItemId == this.checklistItemId &&
          other.kind == this.kind &&
          other.localPath == this.localPath &&
          other.thumbUrl == this.thumbUrl &&
          other.displayUrl == this.displayUrl &&
          other.sha256 == this.sha256 &&
          other.deviceCapturedAt == this.deviceCapturedAt &&
          other.serverReceivedAt == this.serverReceivedAt &&
          other.gpsLat == this.gpsLat &&
          other.gpsLng == this.gpsLng &&
          other.gpsAccuracyMeters == this.gpsAccuracyMeters &&
          other.deviceModel == this.deviceModel &&
          other.annotationsJson == this.annotationsJson &&
          other.annotationsVersion == this.annotationsVersion &&
          other.voidedAt == this.voidedAt &&
          other.voidReason == this.voidReason &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtLocal == this.updatedAtLocal);
}

class LocalEvidenceCompanion extends UpdateCompanion<LocalEvidenceData> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String?> defectId;
  final Value<String?> inspectionId;
  final Value<String?> checklistItemId;
  final Value<String> kind;
  final Value<String?> localPath;
  final Value<String?> thumbUrl;
  final Value<String?> displayUrl;
  final Value<String?> sha256;
  final Value<String?> deviceCapturedAt;
  final Value<String?> serverReceivedAt;
  final Value<double?> gpsLat;
  final Value<double?> gpsLng;
  final Value<double?> gpsAccuracyMeters;
  final Value<String?> deviceModel;
  final Value<String?> annotationsJson;
  final Value<int> annotationsVersion;
  final Value<String?> voidedAt;
  final Value<String?> voidReason;
  final Value<String> syncStatus;
  final Value<int> updatedAtLocal;
  final Value<int> rowid;
  const LocalEvidenceCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.defectId = const Value.absent(),
    this.inspectionId = const Value.absent(),
    this.checklistItemId = const Value.absent(),
    this.kind = const Value.absent(),
    this.localPath = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.displayUrl = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.deviceCapturedAt = const Value.absent(),
    this.serverReceivedAt = const Value.absent(),
    this.gpsLat = const Value.absent(),
    this.gpsLng = const Value.absent(),
    this.gpsAccuracyMeters = const Value.absent(),
    this.deviceModel = const Value.absent(),
    this.annotationsJson = const Value.absent(),
    this.annotationsVersion = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalEvidenceCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    this.defectId = const Value.absent(),
    this.inspectionId = const Value.absent(),
    this.checklistItemId = const Value.absent(),
    required String kind,
    this.localPath = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.displayUrl = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.deviceCapturedAt = const Value.absent(),
    this.serverReceivedAt = const Value.absent(),
    this.gpsLat = const Value.absent(),
    this.gpsLng = const Value.absent(),
    this.gpsAccuracyMeters = const Value.absent(),
    this.deviceModel = const Value.absent(),
    this.annotationsJson = const Value.absent(),
    this.annotationsVersion = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required int updatedAtLocal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       kind = Value(kind),
       updatedAtLocal = Value(updatedAtLocal);
  static Insertable<LocalEvidenceData> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? defectId,
    Expression<String>? inspectionId,
    Expression<String>? checklistItemId,
    Expression<String>? kind,
    Expression<String>? localPath,
    Expression<String>? thumbUrl,
    Expression<String>? displayUrl,
    Expression<String>? sha256,
    Expression<String>? deviceCapturedAt,
    Expression<String>? serverReceivedAt,
    Expression<double>? gpsLat,
    Expression<double>? gpsLng,
    Expression<double>? gpsAccuracyMeters,
    Expression<String>? deviceModel,
    Expression<String>? annotationsJson,
    Expression<int>? annotationsVersion,
    Expression<String>? voidedAt,
    Expression<String>? voidReason,
    Expression<String>? syncStatus,
    Expression<int>? updatedAtLocal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (defectId != null) 'defect_id': defectId,
      if (inspectionId != null) 'inspection_id': inspectionId,
      if (checklistItemId != null) 'checklist_item_id': checklistItemId,
      if (kind != null) 'kind': kind,
      if (localPath != null) 'local_path': localPath,
      if (thumbUrl != null) 'thumb_url': thumbUrl,
      if (displayUrl != null) 'display_url': displayUrl,
      if (sha256 != null) 'sha256': sha256,
      if (deviceCapturedAt != null) 'device_captured_at': deviceCapturedAt,
      if (serverReceivedAt != null) 'server_received_at': serverReceivedAt,
      if (gpsLat != null) 'gps_lat': gpsLat,
      if (gpsLng != null) 'gps_lng': gpsLng,
      if (gpsAccuracyMeters != null) 'gps_accuracy_meters': gpsAccuracyMeters,
      if (deviceModel != null) 'device_model': deviceModel,
      if (annotationsJson != null) 'annotations_json': annotationsJson,
      if (annotationsVersion != null) 'annotations_version': annotationsVersion,
      if (voidedAt != null) 'voided_at': voidedAt,
      if (voidReason != null) 'void_reason': voidReason,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtLocal != null) 'updated_at_local': updatedAtLocal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalEvidenceCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String?>? defectId,
    Value<String?>? inspectionId,
    Value<String?>? checklistItemId,
    Value<String>? kind,
    Value<String?>? localPath,
    Value<String?>? thumbUrl,
    Value<String?>? displayUrl,
    Value<String?>? sha256,
    Value<String?>? deviceCapturedAt,
    Value<String?>? serverReceivedAt,
    Value<double?>? gpsLat,
    Value<double?>? gpsLng,
    Value<double?>? gpsAccuracyMeters,
    Value<String?>? deviceModel,
    Value<String?>? annotationsJson,
    Value<int>? annotationsVersion,
    Value<String?>? voidedAt,
    Value<String?>? voidReason,
    Value<String>? syncStatus,
    Value<int>? updatedAtLocal,
    Value<int>? rowid,
  }) {
    return LocalEvidenceCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      defectId: defectId ?? this.defectId,
      inspectionId: inspectionId ?? this.inspectionId,
      checklistItemId: checklistItemId ?? this.checklistItemId,
      kind: kind ?? this.kind,
      localPath: localPath ?? this.localPath,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      displayUrl: displayUrl ?? this.displayUrl,
      sha256: sha256 ?? this.sha256,
      deviceCapturedAt: deviceCapturedAt ?? this.deviceCapturedAt,
      serverReceivedAt: serverReceivedAt ?? this.serverReceivedAt,
      gpsLat: gpsLat ?? this.gpsLat,
      gpsLng: gpsLng ?? this.gpsLng,
      gpsAccuracyMeters: gpsAccuracyMeters ?? this.gpsAccuracyMeters,
      deviceModel: deviceModel ?? this.deviceModel,
      annotationsJson: annotationsJson ?? this.annotationsJson,
      annotationsVersion: annotationsVersion ?? this.annotationsVersion,
      voidedAt: voidedAt ?? this.voidedAt,
      voidReason: voidReason ?? this.voidReason,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (defectId.present) {
      map['defect_id'] = Variable<String>(defectId.value);
    }
    if (inspectionId.present) {
      map['inspection_id'] = Variable<String>(inspectionId.value);
    }
    if (checklistItemId.present) {
      map['checklist_item_id'] = Variable<String>(checklistItemId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (thumbUrl.present) {
      map['thumb_url'] = Variable<String>(thumbUrl.value);
    }
    if (displayUrl.present) {
      map['display_url'] = Variable<String>(displayUrl.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (deviceCapturedAt.present) {
      map['device_captured_at'] = Variable<String>(deviceCapturedAt.value);
    }
    if (serverReceivedAt.present) {
      map['server_received_at'] = Variable<String>(serverReceivedAt.value);
    }
    if (gpsLat.present) {
      map['gps_lat'] = Variable<double>(gpsLat.value);
    }
    if (gpsLng.present) {
      map['gps_lng'] = Variable<double>(gpsLng.value);
    }
    if (gpsAccuracyMeters.present) {
      map['gps_accuracy_meters'] = Variable<double>(gpsAccuracyMeters.value);
    }
    if (deviceModel.present) {
      map['device_model'] = Variable<String>(deviceModel.value);
    }
    if (annotationsJson.present) {
      map['annotations_json'] = Variable<String>(annotationsJson.value);
    }
    if (annotationsVersion.present) {
      map['annotations_version'] = Variable<int>(annotationsVersion.value);
    }
    if (voidedAt.present) {
      map['voided_at'] = Variable<String>(voidedAt.value);
    }
    if (voidReason.present) {
      map['void_reason'] = Variable<String>(voidReason.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAtLocal.present) {
      map['updated_at_local'] = Variable<int>(updatedAtLocal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalEvidenceCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('defectId: $defectId, ')
          ..write('inspectionId: $inspectionId, ')
          ..write('checklistItemId: $checklistItemId, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('displayUrl: $displayUrl, ')
          ..write('sha256: $sha256, ')
          ..write('deviceCapturedAt: $deviceCapturedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('gpsLat: $gpsLat, ')
          ..write('gpsLng: $gpsLng, ')
          ..write('gpsAccuracyMeters: $gpsAccuracyMeters, ')
          ..write('deviceModel: $deviceModel, ')
          ..write('annotationsJson: $annotationsJson, ')
          ..write('annotationsVersion: $annotationsVersion, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('voidReason: $voidReason, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedFloorPlansTable extends CachedFloorPlans
    with TableInfo<$CachedFloorPlansTable, CachedFloorPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedFloorPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitTypeIdMeta = const VerificationMeta(
    'unitTypeId',
  );
  @override
  late final GeneratedColumn<String> unitTypeId = GeneratedColumn<String>(
    'unit_type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _floorIdMeta = const VerificationMeta(
    'floorId',
  );
  @override
  late final GeneratedColumn<String> floorId = GeneratedColumn<String>(
    'floor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _thumbUrlMeta = const VerificationMeta(
    'thumbUrl',
  );
  @override
  late final GeneratedColumn<String> thumbUrl = GeneratedColumn<String>(
    'thumb_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayUrlMeta = const VerificationMeta(
    'displayUrl',
  );
  @override
  late final GeneratedColumn<String> displayUrl = GeneratedColumn<String>(
    'display_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtServerMeta = const VerificationMeta(
    'updatedAtServer',
  );
  @override
  late final GeneratedColumn<int> updatedAtServer = GeneratedColumn<int>(
    'updated_at_server',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    unitTypeId,
    floorId,
    name,
    thumbUrl,
    displayUrl,
    localPath,
    updatedAtServer,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_floor_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedFloorPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('unit_type_id')) {
      context.handle(
        _unitTypeIdMeta,
        unitTypeId.isAcceptableOrUnknown(
          data['unit_type_id']!,
          _unitTypeIdMeta,
        ),
      );
    }
    if (data.containsKey('floor_id')) {
      context.handle(
        _floorIdMeta,
        floorId.isAcceptableOrUnknown(data['floor_id']!, _floorIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('thumb_url')) {
      context.handle(
        _thumbUrlMeta,
        thumbUrl.isAcceptableOrUnknown(data['thumb_url']!, _thumbUrlMeta),
      );
    }
    if (data.containsKey('display_url')) {
      context.handle(
        _displayUrlMeta,
        displayUrl.isAcceptableOrUnknown(data['display_url']!, _displayUrlMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('updated_at_server')) {
      context.handle(
        _updatedAtServerMeta,
        updatedAtServer.isAcceptableOrUnknown(
          data['updated_at_server']!,
          _updatedAtServerMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedFloorPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedFloorPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      unitTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_type_id'],
      ),
      floorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}floor_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      thumbUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_url'],
      ),
      displayUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_url'],
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      updatedAtServer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_server'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CachedFloorPlansTable createAlias(String alias) {
    return $CachedFloorPlansTable(attachedDatabase, alias);
  }
}

class CachedFloorPlan extends DataClass implements Insertable<CachedFloorPlan> {
  final String id;
  final String organizationId;
  final String projectId;
  final String? unitTypeId;
  final String? floorId;
  final String name;
  final String? thumbUrl;
  final String? displayUrl;
  final String? localPath;
  final int? updatedAtServer;
  final int? deletedAt;
  const CachedFloorPlan({
    required this.id,
    required this.organizationId,
    required this.projectId,
    this.unitTypeId,
    this.floorId,
    required this.name,
    this.thumbUrl,
    this.displayUrl,
    this.localPath,
    this.updatedAtServer,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    if (!nullToAbsent || unitTypeId != null) {
      map['unit_type_id'] = Variable<String>(unitTypeId);
    }
    if (!nullToAbsent || floorId != null) {
      map['floor_id'] = Variable<String>(floorId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || thumbUrl != null) {
      map['thumb_url'] = Variable<String>(thumbUrl);
    }
    if (!nullToAbsent || displayUrl != null) {
      map['display_url'] = Variable<String>(displayUrl);
    }
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    if (!nullToAbsent || updatedAtServer != null) {
      map['updated_at_server'] = Variable<int>(updatedAtServer);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  CachedFloorPlansCompanion toCompanion(bool nullToAbsent) {
    return CachedFloorPlansCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      unitTypeId: unitTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitTypeId),
      floorId: floorId == null && nullToAbsent
          ? const Value.absent()
          : Value(floorId),
      name: Value(name),
      thumbUrl: thumbUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbUrl),
      displayUrl: displayUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(displayUrl),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      updatedAtServer: updatedAtServer == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAtServer),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CachedFloorPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedFloorPlan(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      unitTypeId: serializer.fromJson<String?>(json['unitTypeId']),
      floorId: serializer.fromJson<String?>(json['floorId']),
      name: serializer.fromJson<String>(json['name']),
      thumbUrl: serializer.fromJson<String?>(json['thumbUrl']),
      displayUrl: serializer.fromJson<String?>(json['displayUrl']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      updatedAtServer: serializer.fromJson<int?>(json['updatedAtServer']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'unitTypeId': serializer.toJson<String?>(unitTypeId),
      'floorId': serializer.toJson<String?>(floorId),
      'name': serializer.toJson<String>(name),
      'thumbUrl': serializer.toJson<String?>(thumbUrl),
      'displayUrl': serializer.toJson<String?>(displayUrl),
      'localPath': serializer.toJson<String?>(localPath),
      'updatedAtServer': serializer.toJson<int?>(updatedAtServer),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CachedFloorPlan copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    Value<String?> unitTypeId = const Value.absent(),
    Value<String?> floorId = const Value.absent(),
    String? name,
    Value<String?> thumbUrl = const Value.absent(),
    Value<String?> displayUrl = const Value.absent(),
    Value<String?> localPath = const Value.absent(),
    Value<int?> updatedAtServer = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => CachedFloorPlan(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    unitTypeId: unitTypeId.present ? unitTypeId.value : this.unitTypeId,
    floorId: floorId.present ? floorId.value : this.floorId,
    name: name ?? this.name,
    thumbUrl: thumbUrl.present ? thumbUrl.value : this.thumbUrl,
    displayUrl: displayUrl.present ? displayUrl.value : this.displayUrl,
    localPath: localPath.present ? localPath.value : this.localPath,
    updatedAtServer: updatedAtServer.present
        ? updatedAtServer.value
        : this.updatedAtServer,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CachedFloorPlan copyWithCompanion(CachedFloorPlansCompanion data) {
    return CachedFloorPlan(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      unitTypeId: data.unitTypeId.present
          ? data.unitTypeId.value
          : this.unitTypeId,
      floorId: data.floorId.present ? data.floorId.value : this.floorId,
      name: data.name.present ? data.name.value : this.name,
      thumbUrl: data.thumbUrl.present ? data.thumbUrl.value : this.thumbUrl,
      displayUrl: data.displayUrl.present
          ? data.displayUrl.value
          : this.displayUrl,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      updatedAtServer: data.updatedAtServer.present
          ? data.updatedAtServer.value
          : this.updatedAtServer,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedFloorPlan(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitTypeId: $unitTypeId, ')
          ..write('floorId: $floorId, ')
          ..write('name: $name, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('displayUrl: $displayUrl, ')
          ..write('localPath: $localPath, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    projectId,
    unitTypeId,
    floorId,
    name,
    thumbUrl,
    displayUrl,
    localPath,
    updatedAtServer,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedFloorPlan &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.unitTypeId == this.unitTypeId &&
          other.floorId == this.floorId &&
          other.name == this.name &&
          other.thumbUrl == this.thumbUrl &&
          other.displayUrl == this.displayUrl &&
          other.localPath == this.localPath &&
          other.updatedAtServer == this.updatedAtServer &&
          other.deletedAt == this.deletedAt);
}

class CachedFloorPlansCompanion extends UpdateCompanion<CachedFloorPlan> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String?> unitTypeId;
  final Value<String?> floorId;
  final Value<String> name;
  final Value<String?> thumbUrl;
  final Value<String?> displayUrl;
  final Value<String?> localPath;
  final Value<int?> updatedAtServer;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CachedFloorPlansCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.unitTypeId = const Value.absent(),
    this.floorId = const Value.absent(),
    this.name = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.displayUrl = const Value.absent(),
    this.localPath = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedFloorPlansCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    this.unitTypeId = const Value.absent(),
    this.floorId = const Value.absent(),
    required String name,
    this.thumbUrl = const Value.absent(),
    this.displayUrl = const Value.absent(),
    this.localPath = const Value.absent(),
    this.updatedAtServer = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       name = Value(name);
  static Insertable<CachedFloorPlan> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? unitTypeId,
    Expression<String>? floorId,
    Expression<String>? name,
    Expression<String>? thumbUrl,
    Expression<String>? displayUrl,
    Expression<String>? localPath,
    Expression<int>? updatedAtServer,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (unitTypeId != null) 'unit_type_id': unitTypeId,
      if (floorId != null) 'floor_id': floorId,
      if (name != null) 'name': name,
      if (thumbUrl != null) 'thumb_url': thumbUrl,
      if (displayUrl != null) 'display_url': displayUrl,
      if (localPath != null) 'local_path': localPath,
      if (updatedAtServer != null) 'updated_at_server': updatedAtServer,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedFloorPlansCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String?>? unitTypeId,
    Value<String?>? floorId,
    Value<String>? name,
    Value<String?>? thumbUrl,
    Value<String?>? displayUrl,
    Value<String?>? localPath,
    Value<int?>? updatedAtServer,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CachedFloorPlansCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      unitTypeId: unitTypeId ?? this.unitTypeId,
      floorId: floorId ?? this.floorId,
      name: name ?? this.name,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      displayUrl: displayUrl ?? this.displayUrl,
      localPath: localPath ?? this.localPath,
      updatedAtServer: updatedAtServer ?? this.updatedAtServer,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (unitTypeId.present) {
      map['unit_type_id'] = Variable<String>(unitTypeId.value);
    }
    if (floorId.present) {
      map['floor_id'] = Variable<String>(floorId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (thumbUrl.present) {
      map['thumb_url'] = Variable<String>(thumbUrl.value);
    }
    if (displayUrl.present) {
      map['display_url'] = Variable<String>(displayUrl.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (updatedAtServer.present) {
      map['updated_at_server'] = Variable<int>(updatedAtServer.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedFloorPlansCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('unitTypeId: $unitTypeId, ')
          ..write('floorId: $floorId, ')
          ..write('name: $name, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('displayUrl: $displayUrl, ')
          ..write('localPath: $localPath, ')
          ..write('updatedAtServer: $updatedAtServer, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDefectMarkersTable extends LocalDefectMarkers
    with TableInfo<$LocalDefectMarkersTable, LocalDefectMarker> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDefectMarkersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _defectIdMeta = const VerificationMeta(
    'defectId',
  );
  @override
  late final GeneratedColumn<String> defectId = GeneratedColumn<String>(
    'defect_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floorPlanIdMeta = const VerificationMeta(
    'floorPlanId',
  );
  @override
  late final GeneratedColumn<String> floorPlanId = GeneratedColumn<String>(
    'floor_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _updatedAtLocalMeta = const VerificationMeta(
    'updatedAtLocal',
  );
  @override
  late final GeneratedColumn<int> updatedAtLocal = GeneratedColumn<int>(
    'updated_at_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    defectId,
    floorPlanId,
    x,
    y,
    syncStatus,
    updatedAtLocal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_defect_markers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDefectMarker> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('defect_id')) {
      context.handle(
        _defectIdMeta,
        defectId.isAcceptableOrUnknown(data['defect_id']!, _defectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_defectIdMeta);
    }
    if (data.containsKey('floor_plan_id')) {
      context.handle(
        _floorPlanIdMeta,
        floorPlanId.isAcceptableOrUnknown(
          data['floor_plan_id']!,
          _floorPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_floorPlanIdMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('updated_at_local')) {
      context.handle(
        _updatedAtLocalMeta,
        updatedAtLocal.isAcceptableOrUnknown(
          data['updated_at_local']!,
          _updatedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtLocalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {defectId};
  @override
  LocalDefectMarker map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDefectMarker(
      defectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defect_id'],
      )!,
      floorPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}floor_plan_id'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_local'],
      )!,
    );
  }

  @override
  $LocalDefectMarkersTable createAlias(String alias) {
    return $LocalDefectMarkersTable(attachedDatabase, alias);
  }
}

class LocalDefectMarker extends DataClass
    implements Insertable<LocalDefectMarker> {
  final String defectId;
  final String floorPlanId;
  final double x;
  final double y;
  final String syncStatus;
  final int updatedAtLocal;
  const LocalDefectMarker({
    required this.defectId,
    required this.floorPlanId,
    required this.x,
    required this.y,
    required this.syncStatus,
    required this.updatedAtLocal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['defect_id'] = Variable<String>(defectId);
    map['floor_plan_id'] = Variable<String>(floorPlanId);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at_local'] = Variable<int>(updatedAtLocal);
    return map;
  }

  LocalDefectMarkersCompanion toCompanion(bool nullToAbsent) {
    return LocalDefectMarkersCompanion(
      defectId: Value(defectId),
      floorPlanId: Value(floorPlanId),
      x: Value(x),
      y: Value(y),
      syncStatus: Value(syncStatus),
      updatedAtLocal: Value(updatedAtLocal),
    );
  }

  factory LocalDefectMarker.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDefectMarker(
      defectId: serializer.fromJson<String>(json['defectId']),
      floorPlanId: serializer.fromJson<String>(json['floorPlanId']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAtLocal: serializer.fromJson<int>(json['updatedAtLocal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'defectId': serializer.toJson<String>(defectId),
      'floorPlanId': serializer.toJson<String>(floorPlanId),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAtLocal': serializer.toJson<int>(updatedAtLocal),
    };
  }

  LocalDefectMarker copyWith({
    String? defectId,
    String? floorPlanId,
    double? x,
    double? y,
    String? syncStatus,
    int? updatedAtLocal,
  }) => LocalDefectMarker(
    defectId: defectId ?? this.defectId,
    floorPlanId: floorPlanId ?? this.floorPlanId,
    x: x ?? this.x,
    y: y ?? this.y,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
  );
  LocalDefectMarker copyWithCompanion(LocalDefectMarkersCompanion data) {
    return LocalDefectMarker(
      defectId: data.defectId.present ? data.defectId.value : this.defectId,
      floorPlanId: data.floorPlanId.present
          ? data.floorPlanId.value
          : this.floorPlanId,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAtLocal: data.updatedAtLocal.present
          ? data.updatedAtLocal.value
          : this.updatedAtLocal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDefectMarker(')
          ..write('defectId: $defectId, ')
          ..write('floorPlanId: $floorPlanId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(defectId, floorPlanId, x, y, syncStatus, updatedAtLocal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDefectMarker &&
          other.defectId == this.defectId &&
          other.floorPlanId == this.floorPlanId &&
          other.x == this.x &&
          other.y == this.y &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtLocal == this.updatedAtLocal);
}

class LocalDefectMarkersCompanion extends UpdateCompanion<LocalDefectMarker> {
  final Value<String> defectId;
  final Value<String> floorPlanId;
  final Value<double> x;
  final Value<double> y;
  final Value<String> syncStatus;
  final Value<int> updatedAtLocal;
  final Value<int> rowid;
  const LocalDefectMarkersCompanion({
    this.defectId = const Value.absent(),
    this.floorPlanId = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDefectMarkersCompanion.insert({
    required String defectId,
    required String floorPlanId,
    required double x,
    required double y,
    this.syncStatus = const Value.absent(),
    required int updatedAtLocal,
    this.rowid = const Value.absent(),
  }) : defectId = Value(defectId),
       floorPlanId = Value(floorPlanId),
       x = Value(x),
       y = Value(y),
       updatedAtLocal = Value(updatedAtLocal);
  static Insertable<LocalDefectMarker> custom({
    Expression<String>? defectId,
    Expression<String>? floorPlanId,
    Expression<double>? x,
    Expression<double>? y,
    Expression<String>? syncStatus,
    Expression<int>? updatedAtLocal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (defectId != null) 'defect_id': defectId,
      if (floorPlanId != null) 'floor_plan_id': floorPlanId,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtLocal != null) 'updated_at_local': updatedAtLocal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDefectMarkersCompanion copyWith({
    Value<String>? defectId,
    Value<String>? floorPlanId,
    Value<double>? x,
    Value<double>? y,
    Value<String>? syncStatus,
    Value<int>? updatedAtLocal,
    Value<int>? rowid,
  }) {
    return LocalDefectMarkersCompanion(
      defectId: defectId ?? this.defectId,
      floorPlanId: floorPlanId ?? this.floorPlanId,
      x: x ?? this.x,
      y: y ?? this.y,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (defectId.present) {
      map['defect_id'] = Variable<String>(defectId.value);
    }
    if (floorPlanId.present) {
      map['floor_plan_id'] = Variable<String>(floorPlanId.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAtLocal.present) {
      map['updated_at_local'] = Variable<int>(updatedAtLocal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDefectMarkersCompanion(')
          ..write('defectId: $defectId, ')
          ..write('floorPlanId: $floorPlanId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDefectCommentsTable extends LocalDefectComments
    with TableInfo<$LocalDefectCommentsTable, LocalDefectComment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDefectCommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defectIdMeta = const VerificationMeta(
    'defectId',
  );
  @override
  late final GeneratedColumn<String> defectId = GeneratedColumn<String>(
    'defect_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mentionsJsonMeta = const VerificationMeta(
    'mentionsJson',
  );
  @override
  late final GeneratedColumn<String> mentionsJson = GeneratedColumn<String>(
    'mentions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _internalMeta = const VerificationMeta(
    'internal',
  );
  @override
  late final GeneratedColumn<bool> internal = GeneratedColumn<bool>(
    'internal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("internal" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtIsoMeta = const VerificationMeta(
    'createdAtIso',
  );
  @override
  late final GeneratedColumn<String> createdAtIso = GeneratedColumn<String>(
    'created_at_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _updatedAtLocalMeta = const VerificationMeta(
    'updatedAtLocal',
  );
  @override
  late final GeneratedColumn<int> updatedAtLocal = GeneratedColumn<int>(
    'updated_at_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    projectId,
    defectId,
    authorId,
    authorName,
    body,
    mentionsJson,
    internal,
    createdAtIso,
    syncStatus,
    updatedAtLocal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_defect_comments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDefectComment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('defect_id')) {
      context.handle(
        _defectIdMeta,
        defectId.isAcceptableOrUnknown(data['defect_id']!, _defectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_defectIdMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('mentions_json')) {
      context.handle(
        _mentionsJsonMeta,
        mentionsJson.isAcceptableOrUnknown(
          data['mentions_json']!,
          _mentionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('internal')) {
      context.handle(
        _internalMeta,
        internal.isAcceptableOrUnknown(data['internal']!, _internalMeta),
      );
    }
    if (data.containsKey('created_at_iso')) {
      context.handle(
        _createdAtIsoMeta,
        createdAtIso.isAcceptableOrUnknown(
          data['created_at_iso']!,
          _createdAtIsoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtIsoMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('updated_at_local')) {
      context.handle(
        _updatedAtLocalMeta,
        updatedAtLocal.isAcceptableOrUnknown(
          data['updated_at_local']!,
          _updatedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtLocalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDefectComment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDefectComment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      defectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defect_id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      ),
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      mentionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mentions_json'],
      )!,
      internal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}internal'],
      )!,
      createdAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_iso'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_local'],
      )!,
    );
  }

  @override
  $LocalDefectCommentsTable createAlias(String alias) {
    return $LocalDefectCommentsTable(attachedDatabase, alias);
  }
}

class LocalDefectComment extends DataClass
    implements Insertable<LocalDefectComment> {
  final String id;
  final String organizationId;
  final String projectId;
  final String defectId;
  final String? authorId;
  final String authorName;
  final String body;
  final String mentionsJson;
  final bool internal;
  final String createdAtIso;
  final String syncStatus;
  final int updatedAtLocal;
  const LocalDefectComment({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.defectId,
    this.authorId,
    required this.authorName,
    required this.body,
    required this.mentionsJson,
    required this.internal,
    required this.createdAtIso,
    required this.syncStatus,
    required this.updatedAtLocal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['project_id'] = Variable<String>(projectId);
    map['defect_id'] = Variable<String>(defectId);
    if (!nullToAbsent || authorId != null) {
      map['author_id'] = Variable<String>(authorId);
    }
    map['author_name'] = Variable<String>(authorName);
    map['body'] = Variable<String>(body);
    map['mentions_json'] = Variable<String>(mentionsJson);
    map['internal'] = Variable<bool>(internal);
    map['created_at_iso'] = Variable<String>(createdAtIso);
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at_local'] = Variable<int>(updatedAtLocal);
    return map;
  }

  LocalDefectCommentsCompanion toCompanion(bool nullToAbsent) {
    return LocalDefectCommentsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      projectId: Value(projectId),
      defectId: Value(defectId),
      authorId: authorId == null && nullToAbsent
          ? const Value.absent()
          : Value(authorId),
      authorName: Value(authorName),
      body: Value(body),
      mentionsJson: Value(mentionsJson),
      internal: Value(internal),
      createdAtIso: Value(createdAtIso),
      syncStatus: Value(syncStatus),
      updatedAtLocal: Value(updatedAtLocal),
    );
  }

  factory LocalDefectComment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDefectComment(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      defectId: serializer.fromJson<String>(json['defectId']),
      authorId: serializer.fromJson<String?>(json['authorId']),
      authorName: serializer.fromJson<String>(json['authorName']),
      body: serializer.fromJson<String>(json['body']),
      mentionsJson: serializer.fromJson<String>(json['mentionsJson']),
      internal: serializer.fromJson<bool>(json['internal']),
      createdAtIso: serializer.fromJson<String>(json['createdAtIso']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAtLocal: serializer.fromJson<int>(json['updatedAtLocal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'projectId': serializer.toJson<String>(projectId),
      'defectId': serializer.toJson<String>(defectId),
      'authorId': serializer.toJson<String?>(authorId),
      'authorName': serializer.toJson<String>(authorName),
      'body': serializer.toJson<String>(body),
      'mentionsJson': serializer.toJson<String>(mentionsJson),
      'internal': serializer.toJson<bool>(internal),
      'createdAtIso': serializer.toJson<String>(createdAtIso),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAtLocal': serializer.toJson<int>(updatedAtLocal),
    };
  }

  LocalDefectComment copyWith({
    String? id,
    String? organizationId,
    String? projectId,
    String? defectId,
    Value<String?> authorId = const Value.absent(),
    String? authorName,
    String? body,
    String? mentionsJson,
    bool? internal,
    String? createdAtIso,
    String? syncStatus,
    int? updatedAtLocal,
  }) => LocalDefectComment(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    projectId: projectId ?? this.projectId,
    defectId: defectId ?? this.defectId,
    authorId: authorId.present ? authorId.value : this.authorId,
    authorName: authorName ?? this.authorName,
    body: body ?? this.body,
    mentionsJson: mentionsJson ?? this.mentionsJson,
    internal: internal ?? this.internal,
    createdAtIso: createdAtIso ?? this.createdAtIso,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
  );
  LocalDefectComment copyWithCompanion(LocalDefectCommentsCompanion data) {
    return LocalDefectComment(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      defectId: data.defectId.present ? data.defectId.value : this.defectId,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      body: data.body.present ? data.body.value : this.body,
      mentionsJson: data.mentionsJson.present
          ? data.mentionsJson.value
          : this.mentionsJson,
      internal: data.internal.present ? data.internal.value : this.internal,
      createdAtIso: data.createdAtIso.present
          ? data.createdAtIso.value
          : this.createdAtIso,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAtLocal: data.updatedAtLocal.present
          ? data.updatedAtLocal.value
          : this.updatedAtLocal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDefectComment(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('defectId: $defectId, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('mentionsJson: $mentionsJson, ')
          ..write('internal: $internal, ')
          ..write('createdAtIso: $createdAtIso, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    projectId,
    defectId,
    authorId,
    authorName,
    body,
    mentionsJson,
    internal,
    createdAtIso,
    syncStatus,
    updatedAtLocal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDefectComment &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.projectId == this.projectId &&
          other.defectId == this.defectId &&
          other.authorId == this.authorId &&
          other.authorName == this.authorName &&
          other.body == this.body &&
          other.mentionsJson == this.mentionsJson &&
          other.internal == this.internal &&
          other.createdAtIso == this.createdAtIso &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtLocal == this.updatedAtLocal);
}

class LocalDefectCommentsCompanion extends UpdateCompanion<LocalDefectComment> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> projectId;
  final Value<String> defectId;
  final Value<String?> authorId;
  final Value<String> authorName;
  final Value<String> body;
  final Value<String> mentionsJson;
  final Value<bool> internal;
  final Value<String> createdAtIso;
  final Value<String> syncStatus;
  final Value<int> updatedAtLocal;
  final Value<int> rowid;
  const LocalDefectCommentsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.defectId = const Value.absent(),
    this.authorId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.body = const Value.absent(),
    this.mentionsJson = const Value.absent(),
    this.internal = const Value.absent(),
    this.createdAtIso = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDefectCommentsCompanion.insert({
    required String id,
    required String organizationId,
    required String projectId,
    required String defectId,
    this.authorId = const Value.absent(),
    required String authorName,
    required String body,
    this.mentionsJson = const Value.absent(),
    this.internal = const Value.absent(),
    required String createdAtIso,
    this.syncStatus = const Value.absent(),
    required int updatedAtLocal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       projectId = Value(projectId),
       defectId = Value(defectId),
       authorName = Value(authorName),
       body = Value(body),
       createdAtIso = Value(createdAtIso),
       updatedAtLocal = Value(updatedAtLocal);
  static Insertable<LocalDefectComment> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? projectId,
    Expression<String>? defectId,
    Expression<String>? authorId,
    Expression<String>? authorName,
    Expression<String>? body,
    Expression<String>? mentionsJson,
    Expression<bool>? internal,
    Expression<String>? createdAtIso,
    Expression<String>? syncStatus,
    Expression<int>? updatedAtLocal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (projectId != null) 'project_id': projectId,
      if (defectId != null) 'defect_id': defectId,
      if (authorId != null) 'author_id': authorId,
      if (authorName != null) 'author_name': authorName,
      if (body != null) 'body': body,
      if (mentionsJson != null) 'mentions_json': mentionsJson,
      if (internal != null) 'internal': internal,
      if (createdAtIso != null) 'created_at_iso': createdAtIso,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtLocal != null) 'updated_at_local': updatedAtLocal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDefectCommentsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? projectId,
    Value<String>? defectId,
    Value<String?>? authorId,
    Value<String>? authorName,
    Value<String>? body,
    Value<String>? mentionsJson,
    Value<bool>? internal,
    Value<String>? createdAtIso,
    Value<String>? syncStatus,
    Value<int>? updatedAtLocal,
    Value<int>? rowid,
  }) {
    return LocalDefectCommentsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      projectId: projectId ?? this.projectId,
      defectId: defectId ?? this.defectId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      body: body ?? this.body,
      mentionsJson: mentionsJson ?? this.mentionsJson,
      internal: internal ?? this.internal,
      createdAtIso: createdAtIso ?? this.createdAtIso,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (defectId.present) {
      map['defect_id'] = Variable<String>(defectId.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (mentionsJson.present) {
      map['mentions_json'] = Variable<String>(mentionsJson.value);
    }
    if (internal.present) {
      map['internal'] = Variable<bool>(internal.value);
    }
    if (createdAtIso.present) {
      map['created_at_iso'] = Variable<String>(createdAtIso.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAtLocal.present) {
      map['updated_at_local'] = Variable<int>(updatedAtLocal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDefectCommentsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('projectId: $projectId, ')
          ..write('defectId: $defectId, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('mentionsJson: $mentionsJson, ')
          ..write('internal: $internal, ')
          ..write('createdAtIso: $createdAtIso, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedNotificationsTable extends CachedNotifications
    with TableInfo<$CachedNotificationsTable, CachedNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
    'organization_id',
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resourceTypeMeta = const VerificationMeta(
    'resourceType',
  );
  @override
  late final GeneratedColumn<String> resourceType = GeneratedColumn<String>(
    'resource_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<String> resourceId = GeneratedColumn<String>(
    'resource_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<String> readAt = GeneratedColumn<String>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtIsoMeta = const VerificationMeta(
    'createdAtIso',
  );
  @override
  late final GeneratedColumn<String> createdAtIso = GeneratedColumn<String>(
    'created_at_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtLocalMeta = const VerificationMeta(
    'updatedAtLocal',
  );
  @override
  late final GeneratedColumn<int> updatedAtLocal = GeneratedColumn<int>(
    'updated_at_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    type,
    title,
    body,
    resourceType,
    resourceId,
    readAt,
    createdAtIso,
    updatedAtLocal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedNotification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('resource_type')) {
      context.handle(
        _resourceTypeMeta,
        resourceType.isAcceptableOrUnknown(
          data['resource_type']!,
          _resourceTypeMeta,
        ),
      );
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    if (data.containsKey('created_at_iso')) {
      context.handle(
        _createdAtIsoMeta,
        createdAtIso.isAcceptableOrUnknown(
          data['created_at_iso']!,
          _createdAtIsoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtIsoMeta);
    }
    if (data.containsKey('updated_at_local')) {
      context.handle(
        _updatedAtLocalMeta,
        updatedAtLocal.isAcceptableOrUnknown(
          data['updated_at_local']!,
          _updatedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtLocalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedNotification(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      resourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_type'],
      ),
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_id'],
      ),
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}read_at'],
      ),
      createdAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_iso'],
      )!,
      updatedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_local'],
      )!,
    );
  }

  @override
  $CachedNotificationsTable createAlias(String alias) {
    return $CachedNotificationsTable(attachedDatabase, alias);
  }
}

class CachedNotification extends DataClass
    implements Insertable<CachedNotification> {
  final String id;
  final String organizationId;
  final String type;
  final String title;
  final String body;
  final String? resourceType;
  final String? resourceId;
  final String? readAt;
  final String createdAtIso;
  final int updatedAtLocal;
  const CachedNotification({
    required this.id,
    required this.organizationId,
    required this.type,
    required this.title,
    required this.body,
    this.resourceType,
    this.resourceId,
    this.readAt,
    required this.createdAtIso,
    required this.updatedAtLocal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || resourceType != null) {
      map['resource_type'] = Variable<String>(resourceType);
    }
    if (!nullToAbsent || resourceId != null) {
      map['resource_id'] = Variable<String>(resourceId);
    }
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<String>(readAt);
    }
    map['created_at_iso'] = Variable<String>(createdAtIso);
    map['updated_at_local'] = Variable<int>(updatedAtLocal);
    return map;
  }

  CachedNotificationsCompanion toCompanion(bool nullToAbsent) {
    return CachedNotificationsCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      type: Value(type),
      title: Value(title),
      body: Value(body),
      resourceType: resourceType == null && nullToAbsent
          ? const Value.absent()
          : Value(resourceType),
      resourceId: resourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(resourceId),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
      createdAtIso: Value(createdAtIso),
      updatedAtLocal: Value(updatedAtLocal),
    );
  }

  factory CachedNotification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedNotification(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      resourceType: serializer.fromJson<String?>(json['resourceType']),
      resourceId: serializer.fromJson<String?>(json['resourceId']),
      readAt: serializer.fromJson<String?>(json['readAt']),
      createdAtIso: serializer.fromJson<String>(json['createdAtIso']),
      updatedAtLocal: serializer.fromJson<int>(json['updatedAtLocal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'resourceType': serializer.toJson<String?>(resourceType),
      'resourceId': serializer.toJson<String?>(resourceId),
      'readAt': serializer.toJson<String?>(readAt),
      'createdAtIso': serializer.toJson<String>(createdAtIso),
      'updatedAtLocal': serializer.toJson<int>(updatedAtLocal),
    };
  }

  CachedNotification copyWith({
    String? id,
    String? organizationId,
    String? type,
    String? title,
    String? body,
    Value<String?> resourceType = const Value.absent(),
    Value<String?> resourceId = const Value.absent(),
    Value<String?> readAt = const Value.absent(),
    String? createdAtIso,
    int? updatedAtLocal,
  }) => CachedNotification(
    id: id ?? this.id,
    organizationId: organizationId ?? this.organizationId,
    type: type ?? this.type,
    title: title ?? this.title,
    body: body ?? this.body,
    resourceType: resourceType.present ? resourceType.value : this.resourceType,
    resourceId: resourceId.present ? resourceId.value : this.resourceId,
    readAt: readAt.present ? readAt.value : this.readAt,
    createdAtIso: createdAtIso ?? this.createdAtIso,
    updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
  );
  CachedNotification copyWithCompanion(CachedNotificationsCompanion data) {
    return CachedNotification(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      resourceType: data.resourceType.present
          ? data.resourceType.value
          : this.resourceType,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      createdAtIso: data.createdAtIso.present
          ? data.createdAtIso.value
          : this.createdAtIso,
      updatedAtLocal: data.updatedAtLocal.present
          ? data.updatedAtLocal.value
          : this.updatedAtLocal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedNotification(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('resourceType: $resourceType, ')
          ..write('resourceId: $resourceId, ')
          ..write('readAt: $readAt, ')
          ..write('createdAtIso: $createdAtIso, ')
          ..write('updatedAtLocal: $updatedAtLocal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    type,
    title,
    body,
    resourceType,
    resourceId,
    readAt,
    createdAtIso,
    updatedAtLocal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedNotification &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.type == this.type &&
          other.title == this.title &&
          other.body == this.body &&
          other.resourceType == this.resourceType &&
          other.resourceId == this.resourceId &&
          other.readAt == this.readAt &&
          other.createdAtIso == this.createdAtIso &&
          other.updatedAtLocal == this.updatedAtLocal);
}

class CachedNotificationsCompanion extends UpdateCompanion<CachedNotification> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> type;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> resourceType;
  final Value<String?> resourceId;
  final Value<String?> readAt;
  final Value<String> createdAtIso;
  final Value<int> updatedAtLocal;
  final Value<int> rowid;
  const CachedNotificationsCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.resourceType = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.readAt = const Value.absent(),
    this.createdAtIso = const Value.absent(),
    this.updatedAtLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedNotificationsCompanion.insert({
    required String id,
    required String organizationId,
    required String type,
    required String title,
    required String body,
    this.resourceType = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.readAt = const Value.absent(),
    required String createdAtIso,
    required int updatedAtLocal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organizationId = Value(organizationId),
       type = Value(type),
       title = Value(title),
       body = Value(body),
       createdAtIso = Value(createdAtIso),
       updatedAtLocal = Value(updatedAtLocal);
  static Insertable<CachedNotification> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? resourceType,
    Expression<String>? resourceId,
    Expression<String>? readAt,
    Expression<String>? createdAtIso,
    Expression<int>? updatedAtLocal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (resourceType != null) 'resource_type': resourceType,
      if (resourceId != null) 'resource_id': resourceId,
      if (readAt != null) 'read_at': readAt,
      if (createdAtIso != null) 'created_at_iso': createdAtIso,
      if (updatedAtLocal != null) 'updated_at_local': updatedAtLocal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedNotificationsCompanion copyWith({
    Value<String>? id,
    Value<String>? organizationId,
    Value<String>? type,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? resourceType,
    Value<String?>? resourceId,
    Value<String?>? readAt,
    Value<String>? createdAtIso,
    Value<int>? updatedAtLocal,
    Value<int>? rowid,
  }) {
    return CachedNotificationsCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      resourceType: resourceType ?? this.resourceType,
      resourceId: resourceId ?? this.resourceId,
      readAt: readAt ?? this.readAt,
      createdAtIso: createdAtIso ?? this.createdAtIso,
      updatedAtLocal: updatedAtLocal ?? this.updatedAtLocal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (resourceType.present) {
      map['resource_type'] = Variable<String>(resourceType.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<String>(resourceId.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<String>(readAt.value);
    }
    if (createdAtIso.present) {
      map['created_at_iso'] = Variable<String>(createdAtIso.value);
    }
    if (updatedAtLocal.present) {
      map['updated_at_local'] = Variable<int>(updatedAtLocal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('resourceType: $resourceType, ')
          ..write('resourceId: $resourceId, ')
          ..write('readAt: $readAt, ')
          ..write('createdAtIso: $createdAtIso, ')
          ..write('updatedAtLocal: $updatedAtLocal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SyncOperationsTable syncOperations = $SyncOperationsTable(this);
  late final $FileBlobsTable fileBlobs = $FileBlobsTable(this);
  late final $SyncCursorsTable syncCursors = $SyncCursorsTable(this);
  late final $SyncLeasesTable syncLeases = $SyncLeasesTable(this);
  late final $CachedProjectsTable cachedProjects = $CachedProjectsTable(this);
  late final $CachedBuildingsTable cachedBuildings = $CachedBuildingsTable(
    this,
  );
  late final $CachedFloorsTable cachedFloors = $CachedFloorsTable(this);
  late final $CachedUnitsTable cachedUnits = $CachedUnitsTable(this);
  late final $CachedRoomsTable cachedRooms = $CachedRoomsTable(this);
  late final $CachedTemplateVersionsTable cachedTemplateVersions =
      $CachedTemplateVersionsTable(this);
  late final $LocalInspectionsTable localInspections = $LocalInspectionsTable(
    this,
  );
  late final $LocalChecklistResponsesTable localChecklistResponses =
      $LocalChecklistResponsesTable(this);
  late final $LocalDefectsTable localDefects = $LocalDefectsTable(this);
  late final $LocalEvidenceTable localEvidence = $LocalEvidenceTable(this);
  late final $CachedFloorPlansTable cachedFloorPlans = $CachedFloorPlansTable(
    this,
  );
  late final $LocalDefectMarkersTable localDefectMarkers =
      $LocalDefectMarkersTable(this);
  late final $LocalDefectCommentsTable localDefectComments =
      $LocalDefectCommentsTable(this);
  late final $CachedNotificationsTable cachedNotifications =
      $CachedNotificationsTable(this);
  late final Index idxSyncOpsStatusNext = Index(
    'idx_sync_ops_status_next',
    'CREATE INDEX idx_sync_ops_status_next ON sync_operations (status, next_attempt_at)',
  );
  late final Index idxSyncOpsEntity = Index(
    'idx_sync_ops_entity',
    'CREATE INDEX idx_sync_ops_entity ON sync_operations (entity_type, entity_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    syncOperations,
    fileBlobs,
    syncCursors,
    syncLeases,
    cachedProjects,
    cachedBuildings,
    cachedFloors,
    cachedUnits,
    cachedRooms,
    cachedTemplateVersions,
    localInspections,
    localChecklistResponses,
    localDefects,
    localEvidence,
    cachedFloorPlans,
    localDefectMarkers,
    localDefectComments,
    cachedNotifications,
    idxSyncOpsStatusNext,
    idxSyncOpsEntity,
  ];
}

typedef $$SyncOperationsTableCreateCompanionBuilder =
    SyncOperationsCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String opType,
      required String payload,
      Value<int?> baseVersion,
      Value<String?> dependsOn,
      required String status,
      Value<int> attempts,
      required int nextAttemptAt,
      Value<int?> leaseUntil,
      Value<String?> lastErrorCode,
      Value<String?> lastErrorMessage,
      Value<String?> serverSnapshotJson,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$SyncOperationsTableUpdateCompanionBuilder =
    SyncOperationsCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> opType,
      Value<String> payload,
      Value<int?> baseVersion,
      Value<String?> dependsOn,
      Value<String> status,
      Value<int> attempts,
      Value<int> nextAttemptAt,
      Value<int?> leaseUntil,
      Value<String?> lastErrorCode,
      Value<String?> lastErrorMessage,
      Value<String?> serverSnapshotJson,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$SyncOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableFilterComposer({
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

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dependsOn => $composableBuilder(
    column: $table.dependsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leaseUntil => $composableBuilder(
    column: $table.leaseUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverSnapshotJson => $composableBuilder(
    column: $table.serverSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableOrderingComposer({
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

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dependsOn => $composableBuilder(
    column: $table.dependsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leaseUntil => $composableBuilder(
    column: $table.leaseUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverSnapshotJson => $composableBuilder(
    column: $table.serverSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get opType =>
      $composableBuilder(column: $table.opType, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dependsOn =>
      $composableBuilder(column: $table.dependsOn, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leaseUntil => $composableBuilder(
    column: $table.leaseUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverSnapshotJson => $composableBuilder(
    column: $table.serverSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOperationsTable,
          SyncOperation,
          $$SyncOperationsTableFilterComposer,
          $$SyncOperationsTableOrderingComposer,
          $$SyncOperationsTableAnnotationComposer,
          $$SyncOperationsTableCreateCompanionBuilder,
          $$SyncOperationsTableUpdateCompanionBuilder,
          (
            SyncOperation,
            BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>,
          ),
          SyncOperation,
          PrefetchHooks Function()
        > {
  $$SyncOperationsTableTableManager(
    _$AppDatabase db,
    $SyncOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> opType = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int?> baseVersion = const Value.absent(),
                Value<String?> dependsOn = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> nextAttemptAt = const Value.absent(),
                Value<int?> leaseUntil = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<String?> serverSnapshotJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOperationsCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                opType: opType,
                payload: payload,
                baseVersion: baseVersion,
                dependsOn: dependsOn,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                leaseUntil: leaseUntil,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                serverSnapshotJson: serverSnapshotJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String opType,
                required String payload,
                Value<int?> baseVersion = const Value.absent(),
                Value<String?> dependsOn = const Value.absent(),
                required String status,
                Value<int> attempts = const Value.absent(),
                required int nextAttemptAt,
                Value<int?> leaseUntil = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<String?> serverSnapshotJson = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncOperationsCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                opType: opType,
                payload: payload,
                baseVersion: baseVersion,
                dependsOn: dependsOn,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                leaseUntil: leaseUntil,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                serverSnapshotJson: serverSnapshotJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOperationsTable,
      SyncOperation,
      $$SyncOperationsTableFilterComposer,
      $$SyncOperationsTableOrderingComposer,
      $$SyncOperationsTableAnnotationComposer,
      $$SyncOperationsTableCreateCompanionBuilder,
      $$SyncOperationsTableUpdateCompanionBuilder,
      (
        SyncOperation,
        BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>,
      ),
      SyncOperation,
      PrefetchHooks Function()
    >;
typedef $$FileBlobsTableCreateCompanionBuilder =
    FileBlobsCompanion Function({
      required String id,
      required String originalPath,
      Value<String?> uploadPath,
      required String sha256,
      Value<String?> uploadSha256,
      required int sizeBytes,
      required String mimeType,
      Value<bool> preserveOriginal,
      required String state,
      Value<int?> cleanupAfter,
      Value<int> rowid,
    });
typedef $$FileBlobsTableUpdateCompanionBuilder =
    FileBlobsCompanion Function({
      Value<String> id,
      Value<String> originalPath,
      Value<String?> uploadPath,
      Value<String> sha256,
      Value<String?> uploadSha256,
      Value<int> sizeBytes,
      Value<String> mimeType,
      Value<bool> preserveOriginal,
      Value<String> state,
      Value<int?> cleanupAfter,
      Value<int> rowid,
    });

class $$FileBlobsTableFilterComposer
    extends Composer<_$AppDatabase, $FileBlobsTable> {
  $$FileBlobsTableFilterComposer({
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

  ColumnFilters<String> get originalPath => $composableBuilder(
    column: $table.originalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadPath => $composableBuilder(
    column: $table.uploadPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadSha256 => $composableBuilder(
    column: $table.uploadSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get preserveOriginal => $composableBuilder(
    column: $table.preserveOriginal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cleanupAfter => $composableBuilder(
    column: $table.cleanupAfter,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FileBlobsTableOrderingComposer
    extends Composer<_$AppDatabase, $FileBlobsTable> {
  $$FileBlobsTableOrderingComposer({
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

  ColumnOrderings<String> get originalPath => $composableBuilder(
    column: $table.originalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadPath => $composableBuilder(
    column: $table.uploadPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadSha256 => $composableBuilder(
    column: $table.uploadSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get preserveOriginal => $composableBuilder(
    column: $table.preserveOriginal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cleanupAfter => $composableBuilder(
    column: $table.cleanupAfter,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FileBlobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FileBlobsTable> {
  $$FileBlobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get originalPath => $composableBuilder(
    column: $table.originalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadPath => $composableBuilder(
    column: $table.uploadPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get uploadSha256 => $composableBuilder(
    column: $table.uploadSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<bool> get preserveOriginal => $composableBuilder(
    column: $table.preserveOriginal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get cleanupAfter => $composableBuilder(
    column: $table.cleanupAfter,
    builder: (column) => column,
  );
}

class $$FileBlobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FileBlobsTable,
          FileBlob,
          $$FileBlobsTableFilterComposer,
          $$FileBlobsTableOrderingComposer,
          $$FileBlobsTableAnnotationComposer,
          $$FileBlobsTableCreateCompanionBuilder,
          $$FileBlobsTableUpdateCompanionBuilder,
          (FileBlob, BaseReferences<_$AppDatabase, $FileBlobsTable, FileBlob>),
          FileBlob,
          PrefetchHooks Function()
        > {
  $$FileBlobsTableTableManager(_$AppDatabase db, $FileBlobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FileBlobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FileBlobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FileBlobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> originalPath = const Value.absent(),
                Value<String?> uploadPath = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String?> uploadSha256 = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<bool> preserveOriginal = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> cleanupAfter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FileBlobsCompanion(
                id: id,
                originalPath: originalPath,
                uploadPath: uploadPath,
                sha256: sha256,
                uploadSha256: uploadSha256,
                sizeBytes: sizeBytes,
                mimeType: mimeType,
                preserveOriginal: preserveOriginal,
                state: state,
                cleanupAfter: cleanupAfter,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String originalPath,
                Value<String?> uploadPath = const Value.absent(),
                required String sha256,
                Value<String?> uploadSha256 = const Value.absent(),
                required int sizeBytes,
                required String mimeType,
                Value<bool> preserveOriginal = const Value.absent(),
                required String state,
                Value<int?> cleanupAfter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FileBlobsCompanion.insert(
                id: id,
                originalPath: originalPath,
                uploadPath: uploadPath,
                sha256: sha256,
                uploadSha256: uploadSha256,
                sizeBytes: sizeBytes,
                mimeType: mimeType,
                preserveOriginal: preserveOriginal,
                state: state,
                cleanupAfter: cleanupAfter,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FileBlobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FileBlobsTable,
      FileBlob,
      $$FileBlobsTableFilterComposer,
      $$FileBlobsTableOrderingComposer,
      $$FileBlobsTableAnnotationComposer,
      $$FileBlobsTableCreateCompanionBuilder,
      $$FileBlobsTableUpdateCompanionBuilder,
      (FileBlob, BaseReferences<_$AppDatabase, $FileBlobsTable, FileBlob>),
      FileBlob,
      PrefetchHooks Function()
    >;
typedef $$SyncCursorsTableCreateCompanionBuilder =
    SyncCursorsCompanion Function({
      required String scope,
      required String cursor,
      required int lastPulledAt,
      Value<int> rowid,
    });
typedef $$SyncCursorsTableUpdateCompanionBuilder =
    SyncCursorsCompanion Function({
      Value<String> scope,
      Value<String> cursor,
      Value<int> lastPulledAt,
      Value<int> rowid,
    });

class $$SyncCursorsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPulledAt => $composableBuilder(
    column: $table.lastPulledAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCursorsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPulledAt => $composableBuilder(
    column: $table.lastPulledAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCursorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<int> get lastPulledAt => $composableBuilder(
    column: $table.lastPulledAt,
    builder: (column) => column,
  );
}

class $$SyncCursorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCursorsTable,
          SyncCursor,
          $$SyncCursorsTableFilterComposer,
          $$SyncCursorsTableOrderingComposer,
          $$SyncCursorsTableAnnotationComposer,
          $$SyncCursorsTableCreateCompanionBuilder,
          $$SyncCursorsTableUpdateCompanionBuilder,
          (
            SyncCursor,
            BaseReferences<_$AppDatabase, $SyncCursorsTable, SyncCursor>,
          ),
          SyncCursor,
          PrefetchHooks Function()
        > {
  $$SyncCursorsTableTableManager(_$AppDatabase db, $SyncCursorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCursorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scope = const Value.absent(),
                Value<String> cursor = const Value.absent(),
                Value<int> lastPulledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion(
                scope: scope,
                cursor: cursor,
                lastPulledAt: lastPulledAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scope,
                required String cursor,
                required int lastPulledAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion.insert(
                scope: scope,
                cursor: cursor,
                lastPulledAt: lastPulledAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCursorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCursorsTable,
      SyncCursor,
      $$SyncCursorsTableFilterComposer,
      $$SyncCursorsTableOrderingComposer,
      $$SyncCursorsTableAnnotationComposer,
      $$SyncCursorsTableCreateCompanionBuilder,
      $$SyncCursorsTableUpdateCompanionBuilder,
      (
        SyncCursor,
        BaseReferences<_$AppDatabase, $SyncCursorsTable, SyncCursor>,
      ),
      SyncCursor,
      PrefetchHooks Function()
    >;
typedef $$SyncLeasesTableCreateCompanionBuilder =
    SyncLeasesCompanion Function({
      required String lockName,
      required String ownerId,
      required int expiresAt,
      Value<int> rowid,
    });
typedef $$SyncLeasesTableUpdateCompanionBuilder =
    SyncLeasesCompanion Function({
      Value<String> lockName,
      Value<String> ownerId,
      Value<int> expiresAt,
      Value<int> rowid,
    });

class $$SyncLeasesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLeasesTable> {
  $$SyncLeasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lockName => $composableBuilder(
    column: $table.lockName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLeasesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLeasesTable> {
  $$SyncLeasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lockName => $composableBuilder(
    column: $table.lockName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLeasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLeasesTable> {
  $$SyncLeasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lockName =>
      $composableBuilder(column: $table.lockName, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$SyncLeasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLeasesTable,
          SyncLease,
          $$SyncLeasesTableFilterComposer,
          $$SyncLeasesTableOrderingComposer,
          $$SyncLeasesTableAnnotationComposer,
          $$SyncLeasesTableCreateCompanionBuilder,
          $$SyncLeasesTableUpdateCompanionBuilder,
          (
            SyncLease,
            BaseReferences<_$AppDatabase, $SyncLeasesTable, SyncLease>,
          ),
          SyncLease,
          PrefetchHooks Function()
        > {
  $$SyncLeasesTableTableManager(_$AppDatabase db, $SyncLeasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLeasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLeasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLeasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lockName = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncLeasesCompanion(
                lockName: lockName,
                ownerId: ownerId,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lockName,
                required String ownerId,
                required int expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncLeasesCompanion.insert(
                lockName: lockName,
                ownerId: ownerId,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLeasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLeasesTable,
      SyncLease,
      $$SyncLeasesTableFilterComposer,
      $$SyncLeasesTableOrderingComposer,
      $$SyncLeasesTableAnnotationComposer,
      $$SyncLeasesTableCreateCompanionBuilder,
      $$SyncLeasesTableUpdateCompanionBuilder,
      (SyncLease, BaseReferences<_$AppDatabase, $SyncLeasesTable, SyncLease>),
      SyncLease,
      PrefetchHooks Function()
    >;
typedef $$CachedProjectsTableCreateCompanionBuilder =
    CachedProjectsCompanion Function({
      required String id,
      required String organizationId,
      required String code,
      required String name,
      Value<String?> address,
      Value<String> status,
      Value<String> settingsJson,
      Value<int> serverVersion,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$CachedProjectsTableUpdateCompanionBuilder =
    CachedProjectsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> code,
      Value<String> name,
      Value<String?> address,
      Value<String> status,
      Value<String> settingsJson,
      Value<int> serverVersion,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$CachedProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedProjectsTable> {
  $$CachedProjectsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedProjectsTable> {
  $$CachedProjectsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedProjectsTable> {
  $$CachedProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CachedProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedProjectsTable,
          CachedProject,
          $$CachedProjectsTableFilterComposer,
          $$CachedProjectsTableOrderingComposer,
          $$CachedProjectsTableAnnotationComposer,
          $$CachedProjectsTableCreateCompanionBuilder,
          $$CachedProjectsTableUpdateCompanionBuilder,
          (
            CachedProject,
            BaseReferences<_$AppDatabase, $CachedProjectsTable, CachedProject>,
          ),
          CachedProject,
          PrefetchHooks Function()
        > {
  $$CachedProjectsTableTableManager(
    _$AppDatabase db,
    $CachedProjectsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProjectsCompanion(
                id: id,
                organizationId: organizationId,
                code: code,
                name: name,
                address: address,
                status: status,
                settingsJson: settingsJson,
                serverVersion: serverVersion,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String code,
                required String name,
                Value<String?> address = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProjectsCompanion.insert(
                id: id,
                organizationId: organizationId,
                code: code,
                name: name,
                address: address,
                status: status,
                settingsJson: settingsJson,
                serverVersion: serverVersion,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedProjectsTable,
      CachedProject,
      $$CachedProjectsTableFilterComposer,
      $$CachedProjectsTableOrderingComposer,
      $$CachedProjectsTableAnnotationComposer,
      $$CachedProjectsTableCreateCompanionBuilder,
      $$CachedProjectsTableUpdateCompanionBuilder,
      (
        CachedProject,
        BaseReferences<_$AppDatabase, $CachedProjectsTable, CachedProject>,
      ),
      CachedProject,
      PrefetchHooks Function()
    >;
typedef $$CachedBuildingsTableCreateCompanionBuilder =
    CachedBuildingsCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      required String name,
      Value<int> sortOrder,
      Value<int> serverVersion,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$CachedBuildingsTableUpdateCompanionBuilder =
    CachedBuildingsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String> name,
      Value<int> sortOrder,
      Value<int> serverVersion,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$CachedBuildingsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedBuildingsTable> {
  $$CachedBuildingsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedBuildingsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedBuildingsTable> {
  $$CachedBuildingsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedBuildingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedBuildingsTable> {
  $$CachedBuildingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CachedBuildingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedBuildingsTable,
          CachedBuilding,
          $$CachedBuildingsTableFilterComposer,
          $$CachedBuildingsTableOrderingComposer,
          $$CachedBuildingsTableAnnotationComposer,
          $$CachedBuildingsTableCreateCompanionBuilder,
          $$CachedBuildingsTableUpdateCompanionBuilder,
          (
            CachedBuilding,
            BaseReferences<
              _$AppDatabase,
              $CachedBuildingsTable,
              CachedBuilding
            >,
          ),
          CachedBuilding,
          PrefetchHooks Function()
        > {
  $$CachedBuildingsTableTableManager(
    _$AppDatabase db,
    $CachedBuildingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedBuildingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedBuildingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedBuildingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBuildingsCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                name: name,
                sortOrder: sortOrder,
                serverVersion: serverVersion,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBuildingsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                name: name,
                sortOrder: sortOrder,
                serverVersion: serverVersion,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedBuildingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedBuildingsTable,
      CachedBuilding,
      $$CachedBuildingsTableFilterComposer,
      $$CachedBuildingsTableOrderingComposer,
      $$CachedBuildingsTableAnnotationComposer,
      $$CachedBuildingsTableCreateCompanionBuilder,
      $$CachedBuildingsTableUpdateCompanionBuilder,
      (
        CachedBuilding,
        BaseReferences<_$AppDatabase, $CachedBuildingsTable, CachedBuilding>,
      ),
      CachedBuilding,
      PrefetchHooks Function()
    >;
typedef $$CachedFloorsTableCreateCompanionBuilder =
    CachedFloorsCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      required String buildingId,
      required String label,
      Value<int> levelIndex,
      Value<int> serverVersion,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$CachedFloorsTableUpdateCompanionBuilder =
    CachedFloorsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String> buildingId,
      Value<String> label,
      Value<int> levelIndex,
      Value<int> serverVersion,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$CachedFloorsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedFloorsTable> {
  $$CachedFloorsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get levelIndex => $composableBuilder(
    column: $table.levelIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedFloorsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedFloorsTable> {
  $$CachedFloorsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get levelIndex => $composableBuilder(
    column: $table.levelIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedFloorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedFloorsTable> {
  $$CachedFloorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get levelIndex => $composableBuilder(
    column: $table.levelIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CachedFloorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedFloorsTable,
          CachedFloor,
          $$CachedFloorsTableFilterComposer,
          $$CachedFloorsTableOrderingComposer,
          $$CachedFloorsTableAnnotationComposer,
          $$CachedFloorsTableCreateCompanionBuilder,
          $$CachedFloorsTableUpdateCompanionBuilder,
          (
            CachedFloor,
            BaseReferences<_$AppDatabase, $CachedFloorsTable, CachedFloor>,
          ),
          CachedFloor,
          PrefetchHooks Function()
        > {
  $$CachedFloorsTableTableManager(_$AppDatabase db, $CachedFloorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedFloorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedFloorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedFloorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> buildingId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> levelIndex = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFloorsCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                buildingId: buildingId,
                label: label,
                levelIndex: levelIndex,
                serverVersion: serverVersion,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                required String buildingId,
                required String label,
                Value<int> levelIndex = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFloorsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                buildingId: buildingId,
                label: label,
                levelIndex: levelIndex,
                serverVersion: serverVersion,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedFloorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedFloorsTable,
      CachedFloor,
      $$CachedFloorsTableFilterComposer,
      $$CachedFloorsTableOrderingComposer,
      $$CachedFloorsTableAnnotationComposer,
      $$CachedFloorsTableCreateCompanionBuilder,
      $$CachedFloorsTableUpdateCompanionBuilder,
      (
        CachedFloor,
        BaseReferences<_$AppDatabase, $CachedFloorsTable, CachedFloor>,
      ),
      CachedFloor,
      PrefetchHooks Function()
    >;
typedef $$CachedUnitsTableCreateCompanionBuilder =
    CachedUnitsCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      Value<String?> buildingId,
      Value<String?> floorId,
      Value<String?> unitTypeId,
      required String code,
      Value<String?> buildingName,
      Value<String?> floorLabel,
      Value<String> status,
      Value<String?> handoverStatus,
      Value<int> serverVersion,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$CachedUnitsTableUpdateCompanionBuilder =
    CachedUnitsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String?> buildingId,
      Value<String?> floorId,
      Value<String?> unitTypeId,
      Value<String> code,
      Value<String?> buildingName,
      Value<String?> floorLabel,
      Value<String> status,
      Value<String?> handoverStatus,
      Value<int> serverVersion,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$CachedUnitsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedUnitsTable> {
  $$CachedUnitsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get floorId => $composableBuilder(
    column: $table.floorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitTypeId => $composableBuilder(
    column: $table.unitTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get floorLabel => $composableBuilder(
    column: $table.floorLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get handoverStatus => $composableBuilder(
    column: $table.handoverStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedUnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedUnitsTable> {
  $$CachedUnitsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get floorId => $composableBuilder(
    column: $table.floorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitTypeId => $composableBuilder(
    column: $table.unitTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get floorLabel => $composableBuilder(
    column: $table.floorLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get handoverStatus => $composableBuilder(
    column: $table.handoverStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedUnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedUnitsTable> {
  $$CachedUnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get floorId =>
      $composableBuilder(column: $table.floorId, builder: (column) => column);

  GeneratedColumn<String> get unitTypeId => $composableBuilder(
    column: $table.unitTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get floorLabel => $composableBuilder(
    column: $table.floorLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get handoverStatus => $composableBuilder(
    column: $table.handoverStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CachedUnitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedUnitsTable,
          CachedUnit,
          $$CachedUnitsTableFilterComposer,
          $$CachedUnitsTableOrderingComposer,
          $$CachedUnitsTableAnnotationComposer,
          $$CachedUnitsTableCreateCompanionBuilder,
          $$CachedUnitsTableUpdateCompanionBuilder,
          (
            CachedUnit,
            BaseReferences<_$AppDatabase, $CachedUnitsTable, CachedUnit>,
          ),
          CachedUnit,
          PrefetchHooks Function()
        > {
  $$CachedUnitsTableTableManager(_$AppDatabase db, $CachedUnitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedUnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedUnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedUnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String?> buildingId = const Value.absent(),
                Value<String?> floorId = const Value.absent(),
                Value<String?> unitTypeId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String?> buildingName = const Value.absent(),
                Value<String?> floorLabel = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> handoverStatus = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedUnitsCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                buildingId: buildingId,
                floorId: floorId,
                unitTypeId: unitTypeId,
                code: code,
                buildingName: buildingName,
                floorLabel: floorLabel,
                status: status,
                handoverStatus: handoverStatus,
                serverVersion: serverVersion,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                Value<String?> buildingId = const Value.absent(),
                Value<String?> floorId = const Value.absent(),
                Value<String?> unitTypeId = const Value.absent(),
                required String code,
                Value<String?> buildingName = const Value.absent(),
                Value<String?> floorLabel = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> handoverStatus = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedUnitsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                buildingId: buildingId,
                floorId: floorId,
                unitTypeId: unitTypeId,
                code: code,
                buildingName: buildingName,
                floorLabel: floorLabel,
                status: status,
                handoverStatus: handoverStatus,
                serverVersion: serverVersion,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedUnitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedUnitsTable,
      CachedUnit,
      $$CachedUnitsTableFilterComposer,
      $$CachedUnitsTableOrderingComposer,
      $$CachedUnitsTableAnnotationComposer,
      $$CachedUnitsTableCreateCompanionBuilder,
      $$CachedUnitsTableUpdateCompanionBuilder,
      (
        CachedUnit,
        BaseReferences<_$AppDatabase, $CachedUnitsTable, CachedUnit>,
      ),
      CachedUnit,
      PrefetchHooks Function()
    >;
typedef $$CachedRoomsTableCreateCompanionBuilder =
    CachedRoomsCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      required String unitId,
      required String name,
      Value<int> sortOrder,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$CachedRoomsTableUpdateCompanionBuilder =
    CachedRoomsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String> unitId,
      Value<String> name,
      Value<int> sortOrder,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$CachedRoomsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedRoomsTable> {
  $$CachedRoomsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedRoomsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedRoomsTable> {
  $$CachedRoomsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedRoomsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedRoomsTable> {
  $$CachedRoomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CachedRoomsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedRoomsTable,
          CachedRoom,
          $$CachedRoomsTableFilterComposer,
          $$CachedRoomsTableOrderingComposer,
          $$CachedRoomsTableAnnotationComposer,
          $$CachedRoomsTableCreateCompanionBuilder,
          $$CachedRoomsTableUpdateCompanionBuilder,
          (
            CachedRoom,
            BaseReferences<_$AppDatabase, $CachedRoomsTable, CachedRoom>,
          ),
          CachedRoom,
          PrefetchHooks Function()
        > {
  $$CachedRoomsTableTableManager(_$AppDatabase db, $CachedRoomsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedRoomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedRoomsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedRoomsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRoomsCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitId: unitId,
                name: name,
                sortOrder: sortOrder,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                required String unitId,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRoomsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitId: unitId,
                name: name,
                sortOrder: sortOrder,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedRoomsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedRoomsTable,
      CachedRoom,
      $$CachedRoomsTableFilterComposer,
      $$CachedRoomsTableOrderingComposer,
      $$CachedRoomsTableAnnotationComposer,
      $$CachedRoomsTableCreateCompanionBuilder,
      $$CachedRoomsTableUpdateCompanionBuilder,
      (
        CachedRoom,
        BaseReferences<_$AppDatabase, $CachedRoomsTable, CachedRoom>,
      ),
      CachedRoom,
      PrefetchHooks Function()
    >;
typedef $$CachedTemplateVersionsTableCreateCompanionBuilder =
    CachedTemplateVersionsCompanion Function({
      required String id,
      required String organizationId,
      required String templateId,
      required String name,
      Value<int> versionNumber,
      required String treeJson,
      required int cachedAt,
      Value<int> rowid,
    });
typedef $$CachedTemplateVersionsTableUpdateCompanionBuilder =
    CachedTemplateVersionsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> templateId,
      Value<String> name,
      Value<int> versionNumber,
      Value<String> treeJson,
      Value<int> cachedAt,
      Value<int> rowid,
    });

class $$CachedTemplateVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedTemplateVersionsTable> {
  $$CachedTemplateVersionsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get treeJson => $composableBuilder(
    column: $table.treeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTemplateVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedTemplateVersionsTable> {
  $$CachedTemplateVersionsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get treeJson => $composableBuilder(
    column: $table.treeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTemplateVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedTemplateVersionsTable> {
  $$CachedTemplateVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get treeJson =>
      $composableBuilder(column: $table.treeJson, builder: (column) => column);

  GeneratedColumn<int> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedTemplateVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedTemplateVersionsTable,
          CachedTemplateVersion,
          $$CachedTemplateVersionsTableFilterComposer,
          $$CachedTemplateVersionsTableOrderingComposer,
          $$CachedTemplateVersionsTableAnnotationComposer,
          $$CachedTemplateVersionsTableCreateCompanionBuilder,
          $$CachedTemplateVersionsTableUpdateCompanionBuilder,
          (
            CachedTemplateVersion,
            BaseReferences<
              _$AppDatabase,
              $CachedTemplateVersionsTable,
              CachedTemplateVersion
            >,
          ),
          CachedTemplateVersion,
          PrefetchHooks Function()
        > {
  $$CachedTemplateVersionsTableTableManager(
    _$AppDatabase db,
    $CachedTemplateVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTemplateVersionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedTemplateVersionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedTemplateVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> versionNumber = const Value.absent(),
                Value<String> treeJson = const Value.absent(),
                Value<int> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTemplateVersionsCompanion(
                id: id,
                organizationId: organizationId,
                templateId: templateId,
                name: name,
                versionNumber: versionNumber,
                treeJson: treeJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String templateId,
                required String name,
                Value<int> versionNumber = const Value.absent(),
                required String treeJson,
                required int cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedTemplateVersionsCompanion.insert(
                id: id,
                organizationId: organizationId,
                templateId: templateId,
                name: name,
                versionNumber: versionNumber,
                treeJson: treeJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTemplateVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedTemplateVersionsTable,
      CachedTemplateVersion,
      $$CachedTemplateVersionsTableFilterComposer,
      $$CachedTemplateVersionsTableOrderingComposer,
      $$CachedTemplateVersionsTableAnnotationComposer,
      $$CachedTemplateVersionsTableCreateCompanionBuilder,
      $$CachedTemplateVersionsTableUpdateCompanionBuilder,
      (
        CachedTemplateVersion,
        BaseReferences<
          _$AppDatabase,
          $CachedTemplateVersionsTable,
          CachedTemplateVersion
        >,
      ),
      CachedTemplateVersion,
      PrefetchHooks Function()
    >;
typedef $$LocalInspectionsTableCreateCompanionBuilder =
    LocalInspectionsCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      required String unitId,
      Value<String?> unitCode,
      Value<String?> buildingName,
      Value<String?> floorLabel,
      required String templateVersionId,
      Value<String?> inspectorId,
      Value<String> inspectionType,
      Value<String?> parentInspectionId,
      required String status,
      Value<String?> scheduledFor,
      Value<String?> startedAt,
      Value<String?> submittedAt,
      Value<String?> returnedReason,
      Value<int?> serverVersion,
      Value<String> syncStatus,
      required int updatedAtLocal,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$LocalInspectionsTableUpdateCompanionBuilder =
    LocalInspectionsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String> unitId,
      Value<String?> unitCode,
      Value<String?> buildingName,
      Value<String?> floorLabel,
      Value<String> templateVersionId,
      Value<String?> inspectorId,
      Value<String> inspectionType,
      Value<String?> parentInspectionId,
      Value<String> status,
      Value<String?> scheduledFor,
      Value<String?> startedAt,
      Value<String?> submittedAt,
      Value<String?> returnedReason,
      Value<int?> serverVersion,
      Value<String> syncStatus,
      Value<int> updatedAtLocal,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$LocalInspectionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalInspectionsTable> {
  $$LocalInspectionsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitCode => $composableBuilder(
    column: $table.unitCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get floorLabel => $composableBuilder(
    column: $table.floorLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateVersionId => $composableBuilder(
    column: $table.templateVersionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inspectorId => $composableBuilder(
    column: $table.inspectorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inspectionType => $composableBuilder(
    column: $table.inspectionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentInspectionId => $composableBuilder(
    column: $table.parentInspectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get returnedReason => $composableBuilder(
    column: $table.returnedReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalInspectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalInspectionsTable> {
  $$LocalInspectionsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitCode => $composableBuilder(
    column: $table.unitCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get floorLabel => $composableBuilder(
    column: $table.floorLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateVersionId => $composableBuilder(
    column: $table.templateVersionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inspectorId => $composableBuilder(
    column: $table.inspectorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inspectionType => $composableBuilder(
    column: $table.inspectionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentInspectionId => $composableBuilder(
    column: $table.parentInspectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get returnedReason => $composableBuilder(
    column: $table.returnedReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalInspectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalInspectionsTable> {
  $$LocalInspectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get unitCode =>
      $composableBuilder(column: $table.unitCode, builder: (column) => column);

  GeneratedColumn<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get floorLabel => $composableBuilder(
    column: $table.floorLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateVersionId => $composableBuilder(
    column: $table.templateVersionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inspectorId => $composableBuilder(
    column: $table.inspectorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inspectionType => $composableBuilder(
    column: $table.inspectionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentInspectionId => $composableBuilder(
    column: $table.parentInspectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get returnedReason => $composableBuilder(
    column: $table.returnedReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalInspectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalInspectionsTable,
          LocalInspection,
          $$LocalInspectionsTableFilterComposer,
          $$LocalInspectionsTableOrderingComposer,
          $$LocalInspectionsTableAnnotationComposer,
          $$LocalInspectionsTableCreateCompanionBuilder,
          $$LocalInspectionsTableUpdateCompanionBuilder,
          (
            LocalInspection,
            BaseReferences<
              _$AppDatabase,
              $LocalInspectionsTable,
              LocalInspection
            >,
          ),
          LocalInspection,
          PrefetchHooks Function()
        > {
  $$LocalInspectionsTableTableManager(
    _$AppDatabase db,
    $LocalInspectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalInspectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalInspectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalInspectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String?> unitCode = const Value.absent(),
                Value<String?> buildingName = const Value.absent(),
                Value<String?> floorLabel = const Value.absent(),
                Value<String> templateVersionId = const Value.absent(),
                Value<String?> inspectorId = const Value.absent(),
                Value<String> inspectionType = const Value.absent(),
                Value<String?> parentInspectionId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> scheduledFor = const Value.absent(),
                Value<String?> startedAt = const Value.absent(),
                Value<String?> submittedAt = const Value.absent(),
                Value<String?> returnedReason = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> updatedAtLocal = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalInspectionsCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitId: unitId,
                unitCode: unitCode,
                buildingName: buildingName,
                floorLabel: floorLabel,
                templateVersionId: templateVersionId,
                inspectorId: inspectorId,
                inspectionType: inspectionType,
                parentInspectionId: parentInspectionId,
                status: status,
                scheduledFor: scheduledFor,
                startedAt: startedAt,
                submittedAt: submittedAt,
                returnedReason: returnedReason,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                required String unitId,
                Value<String?> unitCode = const Value.absent(),
                Value<String?> buildingName = const Value.absent(),
                Value<String?> floorLabel = const Value.absent(),
                required String templateVersionId,
                Value<String?> inspectorId = const Value.absent(),
                Value<String> inspectionType = const Value.absent(),
                Value<String?> parentInspectionId = const Value.absent(),
                required String status,
                Value<String?> scheduledFor = const Value.absent(),
                Value<String?> startedAt = const Value.absent(),
                Value<String?> submittedAt = const Value.absent(),
                Value<String?> returnedReason = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                required int updatedAtLocal,
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalInspectionsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitId: unitId,
                unitCode: unitCode,
                buildingName: buildingName,
                floorLabel: floorLabel,
                templateVersionId: templateVersionId,
                inspectorId: inspectorId,
                inspectionType: inspectionType,
                parentInspectionId: parentInspectionId,
                status: status,
                scheduledFor: scheduledFor,
                startedAt: startedAt,
                submittedAt: submittedAt,
                returnedReason: returnedReason,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalInspectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalInspectionsTable,
      LocalInspection,
      $$LocalInspectionsTableFilterComposer,
      $$LocalInspectionsTableOrderingComposer,
      $$LocalInspectionsTableAnnotationComposer,
      $$LocalInspectionsTableCreateCompanionBuilder,
      $$LocalInspectionsTableUpdateCompanionBuilder,
      (
        LocalInspection,
        BaseReferences<_$AppDatabase, $LocalInspectionsTable, LocalInspection>,
      ),
      LocalInspection,
      PrefetchHooks Function()
    >;
typedef $$LocalChecklistResponsesTableCreateCompanionBuilder =
    LocalChecklistResponsesCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      required String inspectionId,
      required String checklistItemId,
      required String valueJson,
      Value<String?> note,
      Value<String?> answeredAtClient,
      Value<String> syncStatus,
      required int updatedAtLocal,
      Value<int> rowid,
    });
typedef $$LocalChecklistResponsesTableUpdateCompanionBuilder =
    LocalChecklistResponsesCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String> inspectionId,
      Value<String> checklistItemId,
      Value<String> valueJson,
      Value<String?> note,
      Value<String?> answeredAtClient,
      Value<String> syncStatus,
      Value<int> updatedAtLocal,
      Value<int> rowid,
    });

class $$LocalChecklistResponsesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalChecklistResponsesTable> {
  $$LocalChecklistResponsesTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answeredAtClient => $composableBuilder(
    column: $table.answeredAtClient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalChecklistResponsesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalChecklistResponsesTable> {
  $$LocalChecklistResponsesTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answeredAtClient => $composableBuilder(
    column: $table.answeredAtClient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalChecklistResponsesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalChecklistResponsesTable> {
  $$LocalChecklistResponsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get answeredAtClient => $composableBuilder(
    column: $table.answeredAtClient,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => column,
  );
}

class $$LocalChecklistResponsesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalChecklistResponsesTable,
          LocalChecklistResponse,
          $$LocalChecklistResponsesTableFilterComposer,
          $$LocalChecklistResponsesTableOrderingComposer,
          $$LocalChecklistResponsesTableAnnotationComposer,
          $$LocalChecklistResponsesTableCreateCompanionBuilder,
          $$LocalChecklistResponsesTableUpdateCompanionBuilder,
          (
            LocalChecklistResponse,
            BaseReferences<
              _$AppDatabase,
              $LocalChecklistResponsesTable,
              LocalChecklistResponse
            >,
          ),
          LocalChecklistResponse,
          PrefetchHooks Function()
        > {
  $$LocalChecklistResponsesTableTableManager(
    _$AppDatabase db,
    $LocalChecklistResponsesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalChecklistResponsesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalChecklistResponsesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalChecklistResponsesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> inspectionId = const Value.absent(),
                Value<String> checklistItemId = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> answeredAtClient = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> updatedAtLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalChecklistResponsesCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                inspectionId: inspectionId,
                checklistItemId: checklistItemId,
                valueJson: valueJson,
                note: note,
                answeredAtClient: answeredAtClient,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                required String inspectionId,
                required String checklistItemId,
                required String valueJson,
                Value<String?> note = const Value.absent(),
                Value<String?> answeredAtClient = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                required int updatedAtLocal,
                Value<int> rowid = const Value.absent(),
              }) => LocalChecklistResponsesCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                inspectionId: inspectionId,
                checklistItemId: checklistItemId,
                valueJson: valueJson,
                note: note,
                answeredAtClient: answeredAtClient,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalChecklistResponsesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalChecklistResponsesTable,
      LocalChecklistResponse,
      $$LocalChecklistResponsesTableFilterComposer,
      $$LocalChecklistResponsesTableOrderingComposer,
      $$LocalChecklistResponsesTableAnnotationComposer,
      $$LocalChecklistResponsesTableCreateCompanionBuilder,
      $$LocalChecklistResponsesTableUpdateCompanionBuilder,
      (
        LocalChecklistResponse,
        BaseReferences<
          _$AppDatabase,
          $LocalChecklistResponsesTable,
          LocalChecklistResponse
        >,
      ),
      LocalChecklistResponse,
      PrefetchHooks Function()
    >;
typedef $$LocalDefectsTableCreateCompanionBuilder =
    LocalDefectsCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      required String unitId,
      Value<String?> unitCode,
      Value<String?> inspectionId,
      Value<String?> roomId,
      Value<String?> roomName,
      Value<String?> checklistItemId,
      Value<String?> code,
      required String title,
      Value<String?> description,
      required String category,
      required String severity,
      required String status,
      Value<bool> ownerVisible,
      Value<String?> assigneeCompanyId,
      Value<String?> assigneeCompanyName,
      Value<String?> technicianUserId,
      Value<String?> deadlineAt,
      Value<int> escalationLevel,
      Value<int> attemptCount,
      Value<String?> reportedAtClient,
      Value<int?> serverVersion,
      Value<String> syncStatus,
      required int updatedAtLocal,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$LocalDefectsTableUpdateCompanionBuilder =
    LocalDefectsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String> unitId,
      Value<String?> unitCode,
      Value<String?> inspectionId,
      Value<String?> roomId,
      Value<String?> roomName,
      Value<String?> checklistItemId,
      Value<String?> code,
      Value<String> title,
      Value<String?> description,
      Value<String> category,
      Value<String> severity,
      Value<String> status,
      Value<bool> ownerVisible,
      Value<String?> assigneeCompanyId,
      Value<String?> assigneeCompanyName,
      Value<String?> technicianUserId,
      Value<String?> deadlineAt,
      Value<int> escalationLevel,
      Value<int> attemptCount,
      Value<String?> reportedAtClient,
      Value<int?> serverVersion,
      Value<String> syncStatus,
      Value<int> updatedAtLocal,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$LocalDefectsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDefectsTable> {
  $$LocalDefectsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitCode => $composableBuilder(
    column: $table.unitCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roomName => $composableBuilder(
    column: $table.roomName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ownerVisible => $composableBuilder(
    column: $table.ownerVisible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeCompanyId => $composableBuilder(
    column: $table.assigneeCompanyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeCompanyName => $composableBuilder(
    column: $table.assigneeCompanyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get technicianUserId => $composableBuilder(
    column: $table.technicianUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deadlineAt => $composableBuilder(
    column: $table.deadlineAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get escalationLevel => $composableBuilder(
    column: $table.escalationLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedAtClient => $composableBuilder(
    column: $table.reportedAtClient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDefectsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDefectsTable> {
  $$LocalDefectsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitCode => $composableBuilder(
    column: $table.unitCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roomName => $composableBuilder(
    column: $table.roomName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ownerVisible => $composableBuilder(
    column: $table.ownerVisible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeCompanyId => $composableBuilder(
    column: $table.assigneeCompanyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeCompanyName => $composableBuilder(
    column: $table.assigneeCompanyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get technicianUserId => $composableBuilder(
    column: $table.technicianUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deadlineAt => $composableBuilder(
    column: $table.deadlineAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get escalationLevel => $composableBuilder(
    column: $table.escalationLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedAtClient => $composableBuilder(
    column: $table.reportedAtClient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDefectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDefectsTable> {
  $$LocalDefectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get unitCode =>
      $composableBuilder(column: $table.unitCode, builder: (column) => column);

  GeneratedColumn<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get roomId =>
      $composableBuilder(column: $table.roomId, builder: (column) => column);

  GeneratedColumn<String> get roomName =>
      $composableBuilder(column: $table.roomName, builder: (column) => column);

  GeneratedColumn<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get ownerVisible => $composableBuilder(
    column: $table.ownerVisible,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assigneeCompanyId => $composableBuilder(
    column: $table.assigneeCompanyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assigneeCompanyName => $composableBuilder(
    column: $table.assigneeCompanyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get technicianUserId => $composableBuilder(
    column: $table.technicianUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deadlineAt => $composableBuilder(
    column: $table.deadlineAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get escalationLevel => $composableBuilder(
    column: $table.escalationLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reportedAtClient => $composableBuilder(
    column: $table.reportedAtClient,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalDefectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDefectsTable,
          LocalDefect,
          $$LocalDefectsTableFilterComposer,
          $$LocalDefectsTableOrderingComposer,
          $$LocalDefectsTableAnnotationComposer,
          $$LocalDefectsTableCreateCompanionBuilder,
          $$LocalDefectsTableUpdateCompanionBuilder,
          (
            LocalDefect,
            BaseReferences<_$AppDatabase, $LocalDefectsTable, LocalDefect>,
          ),
          LocalDefect,
          PrefetchHooks Function()
        > {
  $$LocalDefectsTableTableManager(_$AppDatabase db, $LocalDefectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDefectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDefectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalDefectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String?> unitCode = const Value.absent(),
                Value<String?> inspectionId = const Value.absent(),
                Value<String?> roomId = const Value.absent(),
                Value<String?> roomName = const Value.absent(),
                Value<String?> checklistItemId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> ownerVisible = const Value.absent(),
                Value<String?> assigneeCompanyId = const Value.absent(),
                Value<String?> assigneeCompanyName = const Value.absent(),
                Value<String?> technicianUserId = const Value.absent(),
                Value<String?> deadlineAt = const Value.absent(),
                Value<int> escalationLevel = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<String?> reportedAtClient = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> updatedAtLocal = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDefectsCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitId: unitId,
                unitCode: unitCode,
                inspectionId: inspectionId,
                roomId: roomId,
                roomName: roomName,
                checklistItemId: checklistItemId,
                code: code,
                title: title,
                description: description,
                category: category,
                severity: severity,
                status: status,
                ownerVisible: ownerVisible,
                assigneeCompanyId: assigneeCompanyId,
                assigneeCompanyName: assigneeCompanyName,
                technicianUserId: technicianUserId,
                deadlineAt: deadlineAt,
                escalationLevel: escalationLevel,
                attemptCount: attemptCount,
                reportedAtClient: reportedAtClient,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                required String unitId,
                Value<String?> unitCode = const Value.absent(),
                Value<String?> inspectionId = const Value.absent(),
                Value<String?> roomId = const Value.absent(),
                Value<String?> roomName = const Value.absent(),
                Value<String?> checklistItemId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                required String category,
                required String severity,
                required String status,
                Value<bool> ownerVisible = const Value.absent(),
                Value<String?> assigneeCompanyId = const Value.absent(),
                Value<String?> assigneeCompanyName = const Value.absent(),
                Value<String?> technicianUserId = const Value.absent(),
                Value<String?> deadlineAt = const Value.absent(),
                Value<int> escalationLevel = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<String?> reportedAtClient = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                required int updatedAtLocal,
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDefectsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitId: unitId,
                unitCode: unitCode,
                inspectionId: inspectionId,
                roomId: roomId,
                roomName: roomName,
                checklistItemId: checklistItemId,
                code: code,
                title: title,
                description: description,
                category: category,
                severity: severity,
                status: status,
                ownerVisible: ownerVisible,
                assigneeCompanyId: assigneeCompanyId,
                assigneeCompanyName: assigneeCompanyName,
                technicianUserId: technicianUserId,
                deadlineAt: deadlineAt,
                escalationLevel: escalationLevel,
                attemptCount: attemptCount,
                reportedAtClient: reportedAtClient,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDefectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDefectsTable,
      LocalDefect,
      $$LocalDefectsTableFilterComposer,
      $$LocalDefectsTableOrderingComposer,
      $$LocalDefectsTableAnnotationComposer,
      $$LocalDefectsTableCreateCompanionBuilder,
      $$LocalDefectsTableUpdateCompanionBuilder,
      (
        LocalDefect,
        BaseReferences<_$AppDatabase, $LocalDefectsTable, LocalDefect>,
      ),
      LocalDefect,
      PrefetchHooks Function()
    >;
typedef $$LocalEvidenceTableCreateCompanionBuilder =
    LocalEvidenceCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      Value<String?> defectId,
      Value<String?> inspectionId,
      Value<String?> checklistItemId,
      required String kind,
      Value<String?> localPath,
      Value<String?> thumbUrl,
      Value<String?> displayUrl,
      Value<String?> sha256,
      Value<String?> deviceCapturedAt,
      Value<String?> serverReceivedAt,
      Value<double?> gpsLat,
      Value<double?> gpsLng,
      Value<double?> gpsAccuracyMeters,
      Value<String?> deviceModel,
      Value<String?> annotationsJson,
      Value<int> annotationsVersion,
      Value<String?> voidedAt,
      Value<String?> voidReason,
      Value<String> syncStatus,
      required int updatedAtLocal,
      Value<int> rowid,
    });
typedef $$LocalEvidenceTableUpdateCompanionBuilder =
    LocalEvidenceCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String?> defectId,
      Value<String?> inspectionId,
      Value<String?> checklistItemId,
      Value<String> kind,
      Value<String?> localPath,
      Value<String?> thumbUrl,
      Value<String?> displayUrl,
      Value<String?> sha256,
      Value<String?> deviceCapturedAt,
      Value<String?> serverReceivedAt,
      Value<double?> gpsLat,
      Value<double?> gpsLng,
      Value<double?> gpsAccuracyMeters,
      Value<String?> deviceModel,
      Value<String?> annotationsJson,
      Value<int> annotationsVersion,
      Value<String?> voidedAt,
      Value<String?> voidReason,
      Value<String> syncStatus,
      Value<int> updatedAtLocal,
      Value<int> rowid,
    });

class $$LocalEvidenceTableFilterComposer
    extends Composer<_$AppDatabase, $LocalEvidenceTable> {
  $$LocalEvidenceTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defectId => $composableBuilder(
    column: $table.defectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayUrl => $composableBuilder(
    column: $table.displayUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceCapturedAt => $composableBuilder(
    column: $table.deviceCapturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsLat => $composableBuilder(
    column: $table.gpsLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsLng => $composableBuilder(
    column: $table.gpsLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsAccuracyMeters => $composableBuilder(
    column: $table.gpsAccuracyMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get annotationsVersion => $composableBuilder(
    column: $table.annotationsVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalEvidenceTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalEvidenceTable> {
  $$LocalEvidenceTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defectId => $composableBuilder(
    column: $table.defectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayUrl => $composableBuilder(
    column: $table.displayUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceCapturedAt => $composableBuilder(
    column: $table.deviceCapturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsLat => $composableBuilder(
    column: $table.gpsLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsLng => $composableBuilder(
    column: $table.gpsLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsAccuracyMeters => $composableBuilder(
    column: $table.gpsAccuracyMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get annotationsVersion => $composableBuilder(
    column: $table.annotationsVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalEvidenceTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalEvidenceTable> {
  $$LocalEvidenceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get defectId =>
      $composableBuilder(column: $table.defectId, builder: (column) => column);

  GeneratedColumn<String> get inspectionId => $composableBuilder(
    column: $table.inspectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checklistItemId => $composableBuilder(
    column: $table.checklistItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get thumbUrl =>
      $composableBuilder(column: $table.thumbUrl, builder: (column) => column);

  GeneratedColumn<String> get displayUrl => $composableBuilder(
    column: $table.displayUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get deviceCapturedAt => $composableBuilder(
    column: $table.deviceCapturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get gpsLat =>
      $composableBuilder(column: $table.gpsLat, builder: (column) => column);

  GeneratedColumn<double> get gpsLng =>
      $composableBuilder(column: $table.gpsLng, builder: (column) => column);

  GeneratedColumn<double> get gpsAccuracyMeters => $composableBuilder(
    column: $table.gpsAccuracyMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get annotationsVersion => $composableBuilder(
    column: $table.annotationsVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => column,
  );
}

class $$LocalEvidenceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalEvidenceTable,
          LocalEvidenceData,
          $$LocalEvidenceTableFilterComposer,
          $$LocalEvidenceTableOrderingComposer,
          $$LocalEvidenceTableAnnotationComposer,
          $$LocalEvidenceTableCreateCompanionBuilder,
          $$LocalEvidenceTableUpdateCompanionBuilder,
          (
            LocalEvidenceData,
            BaseReferences<
              _$AppDatabase,
              $LocalEvidenceTable,
              LocalEvidenceData
            >,
          ),
          LocalEvidenceData,
          PrefetchHooks Function()
        > {
  $$LocalEvidenceTableTableManager(_$AppDatabase db, $LocalEvidenceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalEvidenceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalEvidenceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalEvidenceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String?> defectId = const Value.absent(),
                Value<String?> inspectionId = const Value.absent(),
                Value<String?> checklistItemId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<String?> thumbUrl = const Value.absent(),
                Value<String?> displayUrl = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<String?> deviceCapturedAt = const Value.absent(),
                Value<String?> serverReceivedAt = const Value.absent(),
                Value<double?> gpsLat = const Value.absent(),
                Value<double?> gpsLng = const Value.absent(),
                Value<double?> gpsAccuracyMeters = const Value.absent(),
                Value<String?> deviceModel = const Value.absent(),
                Value<String?> annotationsJson = const Value.absent(),
                Value<int> annotationsVersion = const Value.absent(),
                Value<String?> voidedAt = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> updatedAtLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalEvidenceCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                defectId: defectId,
                inspectionId: inspectionId,
                checklistItemId: checklistItemId,
                kind: kind,
                localPath: localPath,
                thumbUrl: thumbUrl,
                displayUrl: displayUrl,
                sha256: sha256,
                deviceCapturedAt: deviceCapturedAt,
                serverReceivedAt: serverReceivedAt,
                gpsLat: gpsLat,
                gpsLng: gpsLng,
                gpsAccuracyMeters: gpsAccuracyMeters,
                deviceModel: deviceModel,
                annotationsJson: annotationsJson,
                annotationsVersion: annotationsVersion,
                voidedAt: voidedAt,
                voidReason: voidReason,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                Value<String?> defectId = const Value.absent(),
                Value<String?> inspectionId = const Value.absent(),
                Value<String?> checklistItemId = const Value.absent(),
                required String kind,
                Value<String?> localPath = const Value.absent(),
                Value<String?> thumbUrl = const Value.absent(),
                Value<String?> displayUrl = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<String?> deviceCapturedAt = const Value.absent(),
                Value<String?> serverReceivedAt = const Value.absent(),
                Value<double?> gpsLat = const Value.absent(),
                Value<double?> gpsLng = const Value.absent(),
                Value<double?> gpsAccuracyMeters = const Value.absent(),
                Value<String?> deviceModel = const Value.absent(),
                Value<String?> annotationsJson = const Value.absent(),
                Value<int> annotationsVersion = const Value.absent(),
                Value<String?> voidedAt = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                required int updatedAtLocal,
                Value<int> rowid = const Value.absent(),
              }) => LocalEvidenceCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                defectId: defectId,
                inspectionId: inspectionId,
                checklistItemId: checklistItemId,
                kind: kind,
                localPath: localPath,
                thumbUrl: thumbUrl,
                displayUrl: displayUrl,
                sha256: sha256,
                deviceCapturedAt: deviceCapturedAt,
                serverReceivedAt: serverReceivedAt,
                gpsLat: gpsLat,
                gpsLng: gpsLng,
                gpsAccuracyMeters: gpsAccuracyMeters,
                deviceModel: deviceModel,
                annotationsJson: annotationsJson,
                annotationsVersion: annotationsVersion,
                voidedAt: voidedAt,
                voidReason: voidReason,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalEvidenceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalEvidenceTable,
      LocalEvidenceData,
      $$LocalEvidenceTableFilterComposer,
      $$LocalEvidenceTableOrderingComposer,
      $$LocalEvidenceTableAnnotationComposer,
      $$LocalEvidenceTableCreateCompanionBuilder,
      $$LocalEvidenceTableUpdateCompanionBuilder,
      (
        LocalEvidenceData,
        BaseReferences<_$AppDatabase, $LocalEvidenceTable, LocalEvidenceData>,
      ),
      LocalEvidenceData,
      PrefetchHooks Function()
    >;
typedef $$CachedFloorPlansTableCreateCompanionBuilder =
    CachedFloorPlansCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      Value<String?> unitTypeId,
      Value<String?> floorId,
      required String name,
      Value<String?> thumbUrl,
      Value<String?> displayUrl,
      Value<String?> localPath,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$CachedFloorPlansTableUpdateCompanionBuilder =
    CachedFloorPlansCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String?> unitTypeId,
      Value<String?> floorId,
      Value<String> name,
      Value<String?> thumbUrl,
      Value<String?> displayUrl,
      Value<String?> localPath,
      Value<int?> updatedAtServer,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

class $$CachedFloorPlansTableFilterComposer
    extends Composer<_$AppDatabase, $CachedFloorPlansTable> {
  $$CachedFloorPlansTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitTypeId => $composableBuilder(
    column: $table.unitTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get floorId => $composableBuilder(
    column: $table.floorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayUrl => $composableBuilder(
    column: $table.displayUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedFloorPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedFloorPlansTable> {
  $$CachedFloorPlansTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitTypeId => $composableBuilder(
    column: $table.unitTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get floorId => $composableBuilder(
    column: $table.floorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayUrl => $composableBuilder(
    column: $table.displayUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedFloorPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedFloorPlansTable> {
  $$CachedFloorPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get unitTypeId => $composableBuilder(
    column: $table.unitTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get floorId =>
      $composableBuilder(column: $table.floorId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get thumbUrl =>
      $composableBuilder(column: $table.thumbUrl, builder: (column) => column);

  GeneratedColumn<String> get displayUrl => $composableBuilder(
    column: $table.displayUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<int> get updatedAtServer => $composableBuilder(
    column: $table.updatedAtServer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CachedFloorPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedFloorPlansTable,
          CachedFloorPlan,
          $$CachedFloorPlansTableFilterComposer,
          $$CachedFloorPlansTableOrderingComposer,
          $$CachedFloorPlansTableAnnotationComposer,
          $$CachedFloorPlansTableCreateCompanionBuilder,
          $$CachedFloorPlansTableUpdateCompanionBuilder,
          (
            CachedFloorPlan,
            BaseReferences<
              _$AppDatabase,
              $CachedFloorPlansTable,
              CachedFloorPlan
            >,
          ),
          CachedFloorPlan,
          PrefetchHooks Function()
        > {
  $$CachedFloorPlansTableTableManager(
    _$AppDatabase db,
    $CachedFloorPlansTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedFloorPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedFloorPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedFloorPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String?> unitTypeId = const Value.absent(),
                Value<String?> floorId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> thumbUrl = const Value.absent(),
                Value<String?> displayUrl = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFloorPlansCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitTypeId: unitTypeId,
                floorId: floorId,
                name: name,
                thumbUrl: thumbUrl,
                displayUrl: displayUrl,
                localPath: localPath,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                Value<String?> unitTypeId = const Value.absent(),
                Value<String?> floorId = const Value.absent(),
                required String name,
                Value<String?> thumbUrl = const Value.absent(),
                Value<String?> displayUrl = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<int?> updatedAtServer = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFloorPlansCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitTypeId: unitTypeId,
                floorId: floorId,
                name: name,
                thumbUrl: thumbUrl,
                displayUrl: displayUrl,
                localPath: localPath,
                updatedAtServer: updatedAtServer,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedFloorPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedFloorPlansTable,
      CachedFloorPlan,
      $$CachedFloorPlansTableFilterComposer,
      $$CachedFloorPlansTableOrderingComposer,
      $$CachedFloorPlansTableAnnotationComposer,
      $$CachedFloorPlansTableCreateCompanionBuilder,
      $$CachedFloorPlansTableUpdateCompanionBuilder,
      (
        CachedFloorPlan,
        BaseReferences<_$AppDatabase, $CachedFloorPlansTable, CachedFloorPlan>,
      ),
      CachedFloorPlan,
      PrefetchHooks Function()
    >;
typedef $$LocalDefectMarkersTableCreateCompanionBuilder =
    LocalDefectMarkersCompanion Function({
      required String defectId,
      required String floorPlanId,
      required double x,
      required double y,
      Value<String> syncStatus,
      required int updatedAtLocal,
      Value<int> rowid,
    });
typedef $$LocalDefectMarkersTableUpdateCompanionBuilder =
    LocalDefectMarkersCompanion Function({
      Value<String> defectId,
      Value<String> floorPlanId,
      Value<double> x,
      Value<double> y,
      Value<String> syncStatus,
      Value<int> updatedAtLocal,
      Value<int> rowid,
    });

class $$LocalDefectMarkersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDefectMarkersTable> {
  $$LocalDefectMarkersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get defectId => $composableBuilder(
    column: $table.defectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get floorPlanId => $composableBuilder(
    column: $table.floorPlanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDefectMarkersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDefectMarkersTable> {
  $$LocalDefectMarkersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get defectId => $composableBuilder(
    column: $table.defectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get floorPlanId => $composableBuilder(
    column: $table.floorPlanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDefectMarkersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDefectMarkersTable> {
  $$LocalDefectMarkersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get defectId =>
      $composableBuilder(column: $table.defectId, builder: (column) => column);

  GeneratedColumn<String> get floorPlanId => $composableBuilder(
    column: $table.floorPlanId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => column,
  );
}

class $$LocalDefectMarkersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDefectMarkersTable,
          LocalDefectMarker,
          $$LocalDefectMarkersTableFilterComposer,
          $$LocalDefectMarkersTableOrderingComposer,
          $$LocalDefectMarkersTableAnnotationComposer,
          $$LocalDefectMarkersTableCreateCompanionBuilder,
          $$LocalDefectMarkersTableUpdateCompanionBuilder,
          (
            LocalDefectMarker,
            BaseReferences<
              _$AppDatabase,
              $LocalDefectMarkersTable,
              LocalDefectMarker
            >,
          ),
          LocalDefectMarker,
          PrefetchHooks Function()
        > {
  $$LocalDefectMarkersTableTableManager(
    _$AppDatabase db,
    $LocalDefectMarkersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDefectMarkersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDefectMarkersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalDefectMarkersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> defectId = const Value.absent(),
                Value<String> floorPlanId = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> updatedAtLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDefectMarkersCompanion(
                defectId: defectId,
                floorPlanId: floorPlanId,
                x: x,
                y: y,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String defectId,
                required String floorPlanId,
                required double x,
                required double y,
                Value<String> syncStatus = const Value.absent(),
                required int updatedAtLocal,
                Value<int> rowid = const Value.absent(),
              }) => LocalDefectMarkersCompanion.insert(
                defectId: defectId,
                floorPlanId: floorPlanId,
                x: x,
                y: y,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDefectMarkersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDefectMarkersTable,
      LocalDefectMarker,
      $$LocalDefectMarkersTableFilterComposer,
      $$LocalDefectMarkersTableOrderingComposer,
      $$LocalDefectMarkersTableAnnotationComposer,
      $$LocalDefectMarkersTableCreateCompanionBuilder,
      $$LocalDefectMarkersTableUpdateCompanionBuilder,
      (
        LocalDefectMarker,
        BaseReferences<
          _$AppDatabase,
          $LocalDefectMarkersTable,
          LocalDefectMarker
        >,
      ),
      LocalDefectMarker,
      PrefetchHooks Function()
    >;
typedef $$LocalDefectCommentsTableCreateCompanionBuilder =
    LocalDefectCommentsCompanion Function({
      required String id,
      required String organizationId,
      required String projectId,
      required String defectId,
      Value<String?> authorId,
      required String authorName,
      required String body,
      Value<String> mentionsJson,
      Value<bool> internal,
      required String createdAtIso,
      Value<String> syncStatus,
      required int updatedAtLocal,
      Value<int> rowid,
    });
typedef $$LocalDefectCommentsTableUpdateCompanionBuilder =
    LocalDefectCommentsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> projectId,
      Value<String> defectId,
      Value<String?> authorId,
      Value<String> authorName,
      Value<String> body,
      Value<String> mentionsJson,
      Value<bool> internal,
      Value<String> createdAtIso,
      Value<String> syncStatus,
      Value<int> updatedAtLocal,
      Value<int> rowid,
    });

class $$LocalDefectCommentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDefectCommentsTable> {
  $$LocalDefectCommentsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defectId => $composableBuilder(
    column: $table.defectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mentionsJson => $composableBuilder(
    column: $table.mentionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get internal => $composableBuilder(
    column: $table.internal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtIso => $composableBuilder(
    column: $table.createdAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDefectCommentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDefectCommentsTable> {
  $$LocalDefectCommentsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defectId => $composableBuilder(
    column: $table.defectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mentionsJson => $composableBuilder(
    column: $table.mentionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get internal => $composableBuilder(
    column: $table.internal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtIso => $composableBuilder(
    column: $table.createdAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDefectCommentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDefectCommentsTable> {
  $$LocalDefectCommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get defectId =>
      $composableBuilder(column: $table.defectId, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get mentionsJson => $composableBuilder(
    column: $table.mentionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get internal =>
      $composableBuilder(column: $table.internal, builder: (column) => column);

  GeneratedColumn<String> get createdAtIso => $composableBuilder(
    column: $table.createdAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => column,
  );
}

class $$LocalDefectCommentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDefectCommentsTable,
          LocalDefectComment,
          $$LocalDefectCommentsTableFilterComposer,
          $$LocalDefectCommentsTableOrderingComposer,
          $$LocalDefectCommentsTableAnnotationComposer,
          $$LocalDefectCommentsTableCreateCompanionBuilder,
          $$LocalDefectCommentsTableUpdateCompanionBuilder,
          (
            LocalDefectComment,
            BaseReferences<
              _$AppDatabase,
              $LocalDefectCommentsTable,
              LocalDefectComment
            >,
          ),
          LocalDefectComment,
          PrefetchHooks Function()
        > {
  $$LocalDefectCommentsTableTableManager(
    _$AppDatabase db,
    $LocalDefectCommentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDefectCommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDefectCommentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalDefectCommentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> defectId = const Value.absent(),
                Value<String?> authorId = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> mentionsJson = const Value.absent(),
                Value<bool> internal = const Value.absent(),
                Value<String> createdAtIso = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> updatedAtLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDefectCommentsCompanion(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                defectId: defectId,
                authorId: authorId,
                authorName: authorName,
                body: body,
                mentionsJson: mentionsJson,
                internal: internal,
                createdAtIso: createdAtIso,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String projectId,
                required String defectId,
                Value<String?> authorId = const Value.absent(),
                required String authorName,
                required String body,
                Value<String> mentionsJson = const Value.absent(),
                Value<bool> internal = const Value.absent(),
                required String createdAtIso,
                Value<String> syncStatus = const Value.absent(),
                required int updatedAtLocal,
                Value<int> rowid = const Value.absent(),
              }) => LocalDefectCommentsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                defectId: defectId,
                authorId: authorId,
                authorName: authorName,
                body: body,
                mentionsJson: mentionsJson,
                internal: internal,
                createdAtIso: createdAtIso,
                syncStatus: syncStatus,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDefectCommentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDefectCommentsTable,
      LocalDefectComment,
      $$LocalDefectCommentsTableFilterComposer,
      $$LocalDefectCommentsTableOrderingComposer,
      $$LocalDefectCommentsTableAnnotationComposer,
      $$LocalDefectCommentsTableCreateCompanionBuilder,
      $$LocalDefectCommentsTableUpdateCompanionBuilder,
      (
        LocalDefectComment,
        BaseReferences<
          _$AppDatabase,
          $LocalDefectCommentsTable,
          LocalDefectComment
        >,
      ),
      LocalDefectComment,
      PrefetchHooks Function()
    >;
typedef $$CachedNotificationsTableCreateCompanionBuilder =
    CachedNotificationsCompanion Function({
      required String id,
      required String organizationId,
      required String type,
      required String title,
      required String body,
      Value<String?> resourceType,
      Value<String?> resourceId,
      Value<String?> readAt,
      required String createdAtIso,
      required int updatedAtLocal,
      Value<int> rowid,
    });
typedef $$CachedNotificationsTableUpdateCompanionBuilder =
    CachedNotificationsCompanion Function({
      Value<String> id,
      Value<String> organizationId,
      Value<String> type,
      Value<String> title,
      Value<String> body,
      Value<String?> resourceType,
      Value<String?> resourceId,
      Value<String?> readAt,
      Value<String> createdAtIso,
      Value<int> updatedAtLocal,
      Value<int> rowid,
    });

class $$CachedNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedNotificationsTable> {
  $$CachedNotificationsTableFilterComposer({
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

  ColumnFilters<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtIso => $composableBuilder(
    column: $table.createdAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedNotificationsTable> {
  $$CachedNotificationsTableOrderingComposer({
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

  ColumnOrderings<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtIso => $composableBuilder(
    column: $table.createdAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedNotificationsTable> {
  $$CachedNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<String> get createdAtIso => $composableBuilder(
    column: $table.createdAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtLocal => $composableBuilder(
    column: $table.updatedAtLocal,
    builder: (column) => column,
  );
}

class $$CachedNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedNotificationsTable,
          CachedNotification,
          $$CachedNotificationsTableFilterComposer,
          $$CachedNotificationsTableOrderingComposer,
          $$CachedNotificationsTableAnnotationComposer,
          $$CachedNotificationsTableCreateCompanionBuilder,
          $$CachedNotificationsTableUpdateCompanionBuilder,
          (
            CachedNotification,
            BaseReferences<
              _$AppDatabase,
              $CachedNotificationsTable,
              CachedNotification
            >,
          ),
          CachedNotification,
          PrefetchHooks Function()
        > {
  $$CachedNotificationsTableTableManager(
    _$AppDatabase db,
    $CachedNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedNotificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedNotificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organizationId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> resourceType = const Value.absent(),
                Value<String?> resourceId = const Value.absent(),
                Value<String?> readAt = const Value.absent(),
                Value<String> createdAtIso = const Value.absent(),
                Value<int> updatedAtLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedNotificationsCompanion(
                id: id,
                organizationId: organizationId,
                type: type,
                title: title,
                body: body,
                resourceType: resourceType,
                resourceId: resourceId,
                readAt: readAt,
                createdAtIso: createdAtIso,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organizationId,
                required String type,
                required String title,
                required String body,
                Value<String?> resourceType = const Value.absent(),
                Value<String?> resourceId = const Value.absent(),
                Value<String?> readAt = const Value.absent(),
                required String createdAtIso,
                required int updatedAtLocal,
                Value<int> rowid = const Value.absent(),
              }) => CachedNotificationsCompanion.insert(
                id: id,
                organizationId: organizationId,
                type: type,
                title: title,
                body: body,
                resourceType: resourceType,
                resourceId: resourceId,
                readAt: readAt,
                createdAtIso: createdAtIso,
                updatedAtLocal: updatedAtLocal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedNotificationsTable,
      CachedNotification,
      $$CachedNotificationsTableFilterComposer,
      $$CachedNotificationsTableOrderingComposer,
      $$CachedNotificationsTableAnnotationComposer,
      $$CachedNotificationsTableCreateCompanionBuilder,
      $$CachedNotificationsTableUpdateCompanionBuilder,
      (
        CachedNotification,
        BaseReferences<
          _$AppDatabase,
          $CachedNotificationsTable,
          CachedNotification
        >,
      ),
      CachedNotification,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SyncOperationsTableTableManager get syncOperations =>
      $$SyncOperationsTableTableManager(_db, _db.syncOperations);
  $$FileBlobsTableTableManager get fileBlobs =>
      $$FileBlobsTableTableManager(_db, _db.fileBlobs);
  $$SyncCursorsTableTableManager get syncCursors =>
      $$SyncCursorsTableTableManager(_db, _db.syncCursors);
  $$SyncLeasesTableTableManager get syncLeases =>
      $$SyncLeasesTableTableManager(_db, _db.syncLeases);
  $$CachedProjectsTableTableManager get cachedProjects =>
      $$CachedProjectsTableTableManager(_db, _db.cachedProjects);
  $$CachedBuildingsTableTableManager get cachedBuildings =>
      $$CachedBuildingsTableTableManager(_db, _db.cachedBuildings);
  $$CachedFloorsTableTableManager get cachedFloors =>
      $$CachedFloorsTableTableManager(_db, _db.cachedFloors);
  $$CachedUnitsTableTableManager get cachedUnits =>
      $$CachedUnitsTableTableManager(_db, _db.cachedUnits);
  $$CachedRoomsTableTableManager get cachedRooms =>
      $$CachedRoomsTableTableManager(_db, _db.cachedRooms);
  $$CachedTemplateVersionsTableTableManager get cachedTemplateVersions =>
      $$CachedTemplateVersionsTableTableManager(
        _db,
        _db.cachedTemplateVersions,
      );
  $$LocalInspectionsTableTableManager get localInspections =>
      $$LocalInspectionsTableTableManager(_db, _db.localInspections);
  $$LocalChecklistResponsesTableTableManager get localChecklistResponses =>
      $$LocalChecklistResponsesTableTableManager(
        _db,
        _db.localChecklistResponses,
      );
  $$LocalDefectsTableTableManager get localDefects =>
      $$LocalDefectsTableTableManager(_db, _db.localDefects);
  $$LocalEvidenceTableTableManager get localEvidence =>
      $$LocalEvidenceTableTableManager(_db, _db.localEvidence);
  $$CachedFloorPlansTableTableManager get cachedFloorPlans =>
      $$CachedFloorPlansTableTableManager(_db, _db.cachedFloorPlans);
  $$LocalDefectMarkersTableTableManager get localDefectMarkers =>
      $$LocalDefectMarkersTableTableManager(_db, _db.localDefectMarkers);
  $$LocalDefectCommentsTableTableManager get localDefectComments =>
      $$LocalDefectCommentsTableTableManager(_db, _db.localDefectComments);
  $$CachedNotificationsTableTableManager get cachedNotifications =>
      $$CachedNotificationsTableTableManager(_db, _db.cachedNotifications);
}
