// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DraftScenesTable extends DraftScenes
    with TableInfo<$DraftScenesTable, DraftScene> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftScenesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scenarioIdMeta = const VerificationMeta(
    'scenarioId',
  );
  @override
  late final GeneratedColumn<String> scenarioId = GeneratedColumn<String>(
    'scenario_id',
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
  List<GeneratedColumn> get $columns => [id, scenarioId, title, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_scenes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftScene> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scenario_id')) {
      context.handle(
        _scenarioIdMeta,
        scenarioId.isAcceptableOrUnknown(data['scenario_id']!, _scenarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scenarioIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
  DraftScene map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftScene(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scenarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scenario_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DraftScenesTable createAlias(String alias) {
    return $DraftScenesTable(attachedDatabase, alias);
  }
}

class DraftScene extends DataClass implements Insertable<DraftScene> {
  final String id;
  final String scenarioId;
  final String title;
  final DateTime updatedAt;
  const DraftScene({
    required this.id,
    required this.scenarioId,
    required this.title,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scenario_id'] = Variable<String>(scenarioId);
    map['title'] = Variable<String>(title);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DraftScenesCompanion toCompanion(bool nullToAbsent) {
    return DraftScenesCompanion(
      id: Value(id),
      scenarioId: Value(scenarioId),
      title: Value(title),
      updatedAt: Value(updatedAt),
    );
  }

  factory DraftScene.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftScene(
      id: serializer.fromJson<String>(json['id']),
      scenarioId: serializer.fromJson<String>(json['scenarioId']),
      title: serializer.fromJson<String>(json['title']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scenarioId': serializer.toJson<String>(scenarioId),
      'title': serializer.toJson<String>(title),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DraftScene copyWith({
    String? id,
    String? scenarioId,
    String? title,
    DateTime? updatedAt,
  }) => DraftScene(
    id: id ?? this.id,
    scenarioId: scenarioId ?? this.scenarioId,
    title: title ?? this.title,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DraftScene copyWithCompanion(DraftScenesCompanion data) {
    return DraftScene(
      id: data.id.present ? data.id.value : this.id,
      scenarioId: data.scenarioId.present
          ? data.scenarioId.value
          : this.scenarioId,
      title: data.title.present ? data.title.value : this.title,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftScene(')
          ..write('id: $id, ')
          ..write('scenarioId: $scenarioId, ')
          ..write('title: $title, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, scenarioId, title, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftScene &&
          other.id == this.id &&
          other.scenarioId == this.scenarioId &&
          other.title == this.title &&
          other.updatedAt == this.updatedAt);
}

class DraftScenesCompanion extends UpdateCompanion<DraftScene> {
  final Value<String> id;
  final Value<String> scenarioId;
  final Value<String> title;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DraftScenesCompanion({
    this.id = const Value.absent(),
    this.scenarioId = const Value.absent(),
    this.title = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftScenesCompanion.insert({
    required String id,
    required String scenarioId,
    required String title,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scenarioId = Value(scenarioId),
       title = Value(title);
  static Insertable<DraftScene> custom({
    Expression<String>? id,
    Expression<String>? scenarioId,
    Expression<String>? title,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scenarioId != null) 'scenario_id': scenarioId,
      if (title != null) 'title': title,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftScenesCompanion copyWith({
    Value<String>? id,
    Value<String>? scenarioId,
    Value<String>? title,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DraftScenesCompanion(
      id: id ?? this.id,
      scenarioId: scenarioId ?? this.scenarioId,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scenarioId.present) {
      map['scenario_id'] = Variable<String>(scenarioId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftScenesCompanion(')
          ..write('id: $id, ')
          ..write('scenarioId: $scenarioId, ')
          ..write('title: $title, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftMessagesTable extends DraftMessages
    with TableInfo<$DraftMessagesTable, DraftMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sceneIdMeta = const VerificationMeta(
    'sceneId',
  );
  @override
  late final GeneratedColumn<String> sceneId = GeneratedColumn<String>(
    'scene_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speakerMeta = const VerificationMeta(
    'speaker',
  );
  @override
  late final GeneratedColumn<String> speaker = GeneratedColumn<String>(
    'speaker',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _blockTypeMeta = const VerificationMeta(
    'blockType',
  );
  @override
  late final GeneratedColumn<String> blockType = GeneratedColumn<String>(
    'block_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sceneId,
    speaker,
    role,
    blockType,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scene_id')) {
      context.handle(
        _sceneIdMeta,
        sceneId.isAcceptableOrUnknown(data['scene_id']!, _sceneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sceneIdMeta);
    }
    if (data.containsKey('speaker')) {
      context.handle(
        _speakerMeta,
        speaker.isAcceptableOrUnknown(data['speaker']!, _speakerMeta),
      );
    } else if (isInserting) {
      context.missing(_speakerMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('block_type')) {
      context.handle(
        _blockTypeMeta,
        blockType.isAcceptableOrUnknown(data['block_type']!, _blockTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_blockTypeMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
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
  DraftMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sceneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scene_id'],
      )!,
      speaker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}speaker'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      blockType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block_type'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DraftMessagesTable createAlias(String alias) {
    return $DraftMessagesTable(attachedDatabase, alias);
  }
}

class DraftMessage extends DataClass implements Insertable<DraftMessage> {
  final String id;
  final String sceneId;
  final String speaker;
  final String role;
  final String blockType;
  final String content;
  final DateTime createdAt;
  const DraftMessage({
    required this.id,
    required this.sceneId,
    required this.speaker,
    required this.role,
    required this.blockType,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scene_id'] = Variable<String>(sceneId);
    map['speaker'] = Variable<String>(speaker);
    map['role'] = Variable<String>(role);
    map['block_type'] = Variable<String>(blockType);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DraftMessagesCompanion toCompanion(bool nullToAbsent) {
    return DraftMessagesCompanion(
      id: Value(id),
      sceneId: Value(sceneId),
      speaker: Value(speaker),
      role: Value(role),
      blockType: Value(blockType),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory DraftMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftMessage(
      id: serializer.fromJson<String>(json['id']),
      sceneId: serializer.fromJson<String>(json['sceneId']),
      speaker: serializer.fromJson<String>(json['speaker']),
      role: serializer.fromJson<String>(json['role']),
      blockType: serializer.fromJson<String>(json['blockType']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sceneId': serializer.toJson<String>(sceneId),
      'speaker': serializer.toJson<String>(speaker),
      'role': serializer.toJson<String>(role),
      'blockType': serializer.toJson<String>(blockType),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DraftMessage copyWith({
    String? id,
    String? sceneId,
    String? speaker,
    String? role,
    String? blockType,
    String? content,
    DateTime? createdAt,
  }) => DraftMessage(
    id: id ?? this.id,
    sceneId: sceneId ?? this.sceneId,
    speaker: speaker ?? this.speaker,
    role: role ?? this.role,
    blockType: blockType ?? this.blockType,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  DraftMessage copyWithCompanion(DraftMessagesCompanion data) {
    return DraftMessage(
      id: data.id.present ? data.id.value : this.id,
      sceneId: data.sceneId.present ? data.sceneId.value : this.sceneId,
      speaker: data.speaker.present ? data.speaker.value : this.speaker,
      role: data.role.present ? data.role.value : this.role,
      blockType: data.blockType.present ? data.blockType.value : this.blockType,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftMessage(')
          ..write('id: $id, ')
          ..write('sceneId: $sceneId, ')
          ..write('speaker: $speaker, ')
          ..write('role: $role, ')
          ..write('blockType: $blockType, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sceneId, speaker, role, blockType, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftMessage &&
          other.id == this.id &&
          other.sceneId == this.sceneId &&
          other.speaker == this.speaker &&
          other.role == this.role &&
          other.blockType == this.blockType &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class DraftMessagesCompanion extends UpdateCompanion<DraftMessage> {
  final Value<String> id;
  final Value<String> sceneId;
  final Value<String> speaker;
  final Value<String> role;
  final Value<String> blockType;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DraftMessagesCompanion({
    this.id = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.speaker = const Value.absent(),
    this.role = const Value.absent(),
    this.blockType = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftMessagesCompanion.insert({
    required String id,
    required String sceneId,
    required String speaker,
    required String role,
    required String blockType,
    required String content,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sceneId = Value(sceneId),
       speaker = Value(speaker),
       role = Value(role),
       blockType = Value(blockType),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<DraftMessage> custom({
    Expression<String>? id,
    Expression<String>? sceneId,
    Expression<String>? speaker,
    Expression<String>? role,
    Expression<String>? blockType,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sceneId != null) 'scene_id': sceneId,
      if (speaker != null) 'speaker': speaker,
      if (role != null) 'role': role,
      if (blockType != null) 'block_type': blockType,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? sceneId,
    Value<String>? speaker,
    Value<String>? role,
    Value<String>? blockType,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DraftMessagesCompanion(
      id: id ?? this.id,
      sceneId: sceneId ?? this.sceneId,
      speaker: speaker ?? this.speaker,
      role: role ?? this.role,
      blockType: blockType ?? this.blockType,
      content: content ?? this.content,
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
    if (sceneId.present) {
      map['scene_id'] = Variable<String>(sceneId.value);
    }
    if (speaker.present) {
      map['speaker'] = Variable<String>(speaker.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (blockType.present) {
      map['block_type'] = Variable<String>(blockType.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftMessagesCompanion(')
          ..write('id: $id, ')
          ..write('sceneId: $sceneId, ')
          ..write('speaker: $speaker, ')
          ..write('role: $role, ')
          ..write('blockType: $blockType, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DraftScenesTable draftScenes = $DraftScenesTable(this);
  late final $DraftMessagesTable draftMessages = $DraftMessagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    draftScenes,
    draftMessages,
  ];
}

typedef $$DraftScenesTableCreateCompanionBuilder =
    DraftScenesCompanion Function({
      required String id,
      required String scenarioId,
      required String title,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$DraftScenesTableUpdateCompanionBuilder =
    DraftScenesCompanion Function({
      Value<String> id,
      Value<String> scenarioId,
      Value<String> title,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DraftScenesTableFilterComposer
    extends Composer<_$AppDatabase, $DraftScenesTable> {
  $$DraftScenesTableFilterComposer({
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

  ColumnFilters<String> get scenarioId => $composableBuilder(
    column: $table.scenarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftScenesTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftScenesTable> {
  $$DraftScenesTableOrderingComposer({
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

  ColumnOrderings<String> get scenarioId => $composableBuilder(
    column: $table.scenarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftScenesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftScenesTable> {
  $$DraftScenesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scenarioId => $composableBuilder(
    column: $table.scenarioId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DraftScenesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftScenesTable,
          DraftScene,
          $$DraftScenesTableFilterComposer,
          $$DraftScenesTableOrderingComposer,
          $$DraftScenesTableAnnotationComposer,
          $$DraftScenesTableCreateCompanionBuilder,
          $$DraftScenesTableUpdateCompanionBuilder,
          (
            DraftScene,
            BaseReferences<_$AppDatabase, $DraftScenesTable, DraftScene>,
          ),
          DraftScene,
          PrefetchHooks Function()
        > {
  $$DraftScenesTableTableManager(_$AppDatabase db, $DraftScenesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftScenesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftScenesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftScenesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scenarioId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftScenesCompanion(
                id: id,
                scenarioId: scenarioId,
                title: title,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scenarioId,
                required String title,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftScenesCompanion.insert(
                id: id,
                scenarioId: scenarioId,
                title: title,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftScenesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftScenesTable,
      DraftScene,
      $$DraftScenesTableFilterComposer,
      $$DraftScenesTableOrderingComposer,
      $$DraftScenesTableAnnotationComposer,
      $$DraftScenesTableCreateCompanionBuilder,
      $$DraftScenesTableUpdateCompanionBuilder,
      (
        DraftScene,
        BaseReferences<_$AppDatabase, $DraftScenesTable, DraftScene>,
      ),
      DraftScene,
      PrefetchHooks Function()
    >;
typedef $$DraftMessagesTableCreateCompanionBuilder =
    DraftMessagesCompanion Function({
      required String id,
      required String sceneId,
      required String speaker,
      required String role,
      required String blockType,
      required String content,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DraftMessagesTableUpdateCompanionBuilder =
    DraftMessagesCompanion Function({
      Value<String> id,
      Value<String> sceneId,
      Value<String> speaker,
      Value<String> role,
      Value<String> blockType,
      Value<String> content,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DraftMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $DraftMessagesTable> {
  $$DraftMessagesTableFilterComposer({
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

  ColumnFilters<String> get sceneId => $composableBuilder(
    column: $table.sceneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockType => $composableBuilder(
    column: $table.blockType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftMessagesTable> {
  $$DraftMessagesTableOrderingComposer({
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

  ColumnOrderings<String> get sceneId => $composableBuilder(
    column: $table.sceneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockType => $composableBuilder(
    column: $table.blockType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftMessagesTable> {
  $$DraftMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sceneId =>
      $composableBuilder(column: $table.sceneId, builder: (column) => column);

  GeneratedColumn<String> get speaker =>
      $composableBuilder(column: $table.speaker, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get blockType =>
      $composableBuilder(column: $table.blockType, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DraftMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftMessagesTable,
          DraftMessage,
          $$DraftMessagesTableFilterComposer,
          $$DraftMessagesTableOrderingComposer,
          $$DraftMessagesTableAnnotationComposer,
          $$DraftMessagesTableCreateCompanionBuilder,
          $$DraftMessagesTableUpdateCompanionBuilder,
          (
            DraftMessage,
            BaseReferences<_$AppDatabase, $DraftMessagesTable, DraftMessage>,
          ),
          DraftMessage,
          PrefetchHooks Function()
        > {
  $$DraftMessagesTableTableManager(_$AppDatabase db, $DraftMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sceneId = const Value.absent(),
                Value<String> speaker = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> blockType = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftMessagesCompanion(
                id: id,
                sceneId: sceneId,
                speaker: speaker,
                role: role,
                blockType: blockType,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sceneId,
                required String speaker,
                required String role,
                required String blockType,
                required String content,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftMessagesCompanion.insert(
                id: id,
                sceneId: sceneId,
                speaker: speaker,
                role: role,
                blockType: blockType,
                content: content,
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

typedef $$DraftMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftMessagesTable,
      DraftMessage,
      $$DraftMessagesTableFilterComposer,
      $$DraftMessagesTableOrderingComposer,
      $$DraftMessagesTableAnnotationComposer,
      $$DraftMessagesTableCreateCompanionBuilder,
      $$DraftMessagesTableUpdateCompanionBuilder,
      (
        DraftMessage,
        BaseReferences<_$AppDatabase, $DraftMessagesTable, DraftMessage>,
      ),
      DraftMessage,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DraftScenesTableTableManager get draftScenes =>
      $$DraftScenesTableTableManager(_db, _db.draftScenes);
  $$DraftMessagesTableTableManager get draftMessages =>
      $$DraftMessagesTableTableManager(_db, _db.draftMessages);
}
