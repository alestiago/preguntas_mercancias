// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question_search_database.dart';

// ignore_for_file: type=lint
class QuestionSearchEntries extends Table
    with
        TableInfo<QuestionSearchEntries, QuestionSearchEntry>,
        VirtualTableInfo<QuestionSearchEntries, QuestionSearchEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QuestionSearchEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _answersMeta = const VerificationMeta(
    'answers',
  );
  late final GeneratedColumn<String> answers = GeneratedColumn<String>(
    'answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bankId,
    code,
    section,
    prompt,
    answers,
    reference,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_search_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionSearchEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bank_id')) {
      context.handle(
        _bankIdMeta,
        bankId.isAcceptableOrUnknown(data['bank_id']!, _bankIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bankIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('answers')) {
      context.handle(
        _answersMeta,
        answers.isAcceptableOrUnknown(data['answers']!, _answersMeta),
      );
    } else if (isInserting) {
      context.missing(_answersMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    } else if (isInserting) {
      context.missing(_referenceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  QuestionSearchEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionSearchEntry(
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      answers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      )!,
    );
  }

  @override
  QuestionSearchEntries createAlias(String alias) {
    return QuestionSearchEntries(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(bank_id UNINDEXED, code, section UNINDEXED, prompt, answers, reference, tokenize = \'unicode61 remove_diacritics 2\')';
}

class QuestionSearchEntry extends DataClass
    implements Insertable<QuestionSearchEntry> {
  final String bankId;
  final String code;
  final String section;
  final String prompt;
  final String answers;
  final String reference;
  const QuestionSearchEntry({
    required this.bankId,
    required this.code,
    required this.section,
    required this.prompt,
    required this.answers,
    required this.reference,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bank_id'] = Variable<String>(bankId);
    map['code'] = Variable<String>(code);
    map['section'] = Variable<String>(section);
    map['prompt'] = Variable<String>(prompt);
    map['answers'] = Variable<String>(answers);
    map['reference'] = Variable<String>(reference);
    return map;
  }

  QuestionSearchEntriesCompanion toCompanion(bool nullToAbsent) {
    return QuestionSearchEntriesCompanion(
      bankId: Value(bankId),
      code: Value(code),
      section: Value(section),
      prompt: Value(prompt),
      answers: Value(answers),
      reference: Value(reference),
    );
  }

  factory QuestionSearchEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionSearchEntry(
      bankId: serializer.fromJson<String>(json['bank_id']),
      code: serializer.fromJson<String>(json['code']),
      section: serializer.fromJson<String>(json['section']),
      prompt: serializer.fromJson<String>(json['prompt']),
      answers: serializer.fromJson<String>(json['answers']),
      reference: serializer.fromJson<String>(json['reference']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bank_id': serializer.toJson<String>(bankId),
      'code': serializer.toJson<String>(code),
      'section': serializer.toJson<String>(section),
      'prompt': serializer.toJson<String>(prompt),
      'answers': serializer.toJson<String>(answers),
      'reference': serializer.toJson<String>(reference),
    };
  }

  QuestionSearchEntry copyWith({
    String? bankId,
    String? code,
    String? section,
    String? prompt,
    String? answers,
    String? reference,
  }) => QuestionSearchEntry(
    bankId: bankId ?? this.bankId,
    code: code ?? this.code,
    section: section ?? this.section,
    prompt: prompt ?? this.prompt,
    answers: answers ?? this.answers,
    reference: reference ?? this.reference,
  );
  QuestionSearchEntry copyWithCompanion(QuestionSearchEntriesCompanion data) {
    return QuestionSearchEntry(
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      code: data.code.present ? data.code.value : this.code,
      section: data.section.present ? data.section.value : this.section,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      answers: data.answers.present ? data.answers.value : this.answers,
      reference: data.reference.present ? data.reference.value : this.reference,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSearchEntry(')
          ..write('bankId: $bankId, ')
          ..write('code: $code, ')
          ..write('section: $section, ')
          ..write('prompt: $prompt, ')
          ..write('answers: $answers, ')
          ..write('reference: $reference')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(bankId, code, section, prompt, answers, reference);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionSearchEntry &&
          other.bankId == this.bankId &&
          other.code == this.code &&
          other.section == this.section &&
          other.prompt == this.prompt &&
          other.answers == this.answers &&
          other.reference == this.reference);
}

class QuestionSearchEntriesCompanion
    extends UpdateCompanion<QuestionSearchEntry> {
  final Value<String> bankId;
  final Value<String> code;
  final Value<String> section;
  final Value<String> prompt;
  final Value<String> answers;
  final Value<String> reference;
  final Value<int> rowid;
  const QuestionSearchEntriesCompanion({
    this.bankId = const Value.absent(),
    this.code = const Value.absent(),
    this.section = const Value.absent(),
    this.prompt = const Value.absent(),
    this.answers = const Value.absent(),
    this.reference = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionSearchEntriesCompanion.insert({
    required String bankId,
    required String code,
    required String section,
    required String prompt,
    required String answers,
    required String reference,
    this.rowid = const Value.absent(),
  }) : bankId = Value(bankId),
       code = Value(code),
       section = Value(section),
       prompt = Value(prompt),
       answers = Value(answers),
       reference = Value(reference);
  static Insertable<QuestionSearchEntry> custom({
    Expression<String>? bankId,
    Expression<String>? code,
    Expression<String>? section,
    Expression<String>? prompt,
    Expression<String>? answers,
    Expression<String>? reference,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bankId != null) 'bank_id': bankId,
      if (code != null) 'code': code,
      if (section != null) 'section': section,
      if (prompt != null) 'prompt': prompt,
      if (answers != null) 'answers': answers,
      if (reference != null) 'reference': reference,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionSearchEntriesCompanion copyWith({
    Value<String>? bankId,
    Value<String>? code,
    Value<String>? section,
    Value<String>? prompt,
    Value<String>? answers,
    Value<String>? reference,
    Value<int>? rowid,
  }) {
    return QuestionSearchEntriesCompanion(
      bankId: bankId ?? this.bankId,
      code: code ?? this.code,
      section: section ?? this.section,
      prompt: prompt ?? this.prompt,
      answers: answers ?? this.answers,
      reference: reference ?? this.reference,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (answers.present) {
      map['answers'] = Variable<String>(answers.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSearchEntriesCompanion(')
          ..write('bankId: $bankId, ')
          ..write('code: $code, ')
          ..write('section: $section, ')
          ..write('prompt: $prompt, ')
          ..write('answers: $answers, ')
          ..write('reference: $reference, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class QuestionSearchBankStates extends Table
    with TableInfo<QuestionSearchBankStates, QuestionSearchBankState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QuestionSearchBankStates(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [bankId, fingerprint];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_search_bank_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionSearchBankState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bank_id')) {
      context.handle(
        _bankIdMeta,
        bankId.isAcceptableOrUnknown(data['bank_id']!, _bankIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bankIdMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bankId};
  @override
  QuestionSearchBankState map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionSearchBankState(
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
    );
  }

  @override
  QuestionSearchBankStates createAlias(String alias) {
    return QuestionSearchBankStates(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class QuestionSearchBankState extends DataClass
    implements Insertable<QuestionSearchBankState> {
  final String bankId;
  final String fingerprint;
  const QuestionSearchBankState({
    required this.bankId,
    required this.fingerprint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bank_id'] = Variable<String>(bankId);
    map['fingerprint'] = Variable<String>(fingerprint);
    return map;
  }

  QuestionSearchBankStatesCompanion toCompanion(bool nullToAbsent) {
    return QuestionSearchBankStatesCompanion(
      bankId: Value(bankId),
      fingerprint: Value(fingerprint),
    );
  }

  factory QuestionSearchBankState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionSearchBankState(
      bankId: serializer.fromJson<String>(json['bank_id']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bank_id': serializer.toJson<String>(bankId),
      'fingerprint': serializer.toJson<String>(fingerprint),
    };
  }

  QuestionSearchBankState copyWith({String? bankId, String? fingerprint}) =>
      QuestionSearchBankState(
        bankId: bankId ?? this.bankId,
        fingerprint: fingerprint ?? this.fingerprint,
      );
  QuestionSearchBankState copyWithCompanion(
    QuestionSearchBankStatesCompanion data,
  ) {
    return QuestionSearchBankState(
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSearchBankState(')
          ..write('bankId: $bankId, ')
          ..write('fingerprint: $fingerprint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bankId, fingerprint);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionSearchBankState &&
          other.bankId == this.bankId &&
          other.fingerprint == this.fingerprint);
}

class QuestionSearchBankStatesCompanion
    extends UpdateCompanion<QuestionSearchBankState> {
  final Value<String> bankId;
  final Value<String> fingerprint;
  final Value<int> rowid;
  const QuestionSearchBankStatesCompanion({
    this.bankId = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionSearchBankStatesCompanion.insert({
    required String bankId,
    required String fingerprint,
    this.rowid = const Value.absent(),
  }) : bankId = Value(bankId),
       fingerprint = Value(fingerprint);
  static Insertable<QuestionSearchBankState> custom({
    Expression<String>? bankId,
    Expression<String>? fingerprint,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bankId != null) 'bank_id': bankId,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionSearchBankStatesCompanion copyWith({
    Value<String>? bankId,
    Value<String>? fingerprint,
    Value<int>? rowid,
  }) {
    return QuestionSearchBankStatesCompanion(
      bankId: bankId ?? this.bankId,
      fingerprint: fingerprint ?? this.fingerprint,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSearchBankStatesCompanion(')
          ..write('bankId: $bankId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuestionSearchDatabase extends GeneratedDatabase {
  _$QuestionSearchDatabase(QueryExecutor e) : super(e);
  $QuestionSearchDatabaseManager get managers =>
      $QuestionSearchDatabaseManager(this);
  late final QuestionSearchEntries questionSearchEntries =
      QuestionSearchEntries(this);
  late final QuestionSearchBankStates questionSearchBankStates =
      QuestionSearchBankStates(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    questionSearchEntries,
    questionSearchBankStates,
  ];
}

typedef $QuestionSearchEntriesCreateCompanionBuilder =
    QuestionSearchEntriesCompanion Function({
      required String bankId,
      required String code,
      required String section,
      required String prompt,
      required String answers,
      required String reference,
      Value<int> rowid,
    });
typedef $QuestionSearchEntriesUpdateCompanionBuilder =
    QuestionSearchEntriesCompanion Function({
      Value<String> bankId,
      Value<String> code,
      Value<String> section,
      Value<String> prompt,
      Value<String> answers,
      Value<String> reference,
      Value<int> rowid,
    });

class $QuestionSearchEntriesFilterComposer
    extends Composer<_$QuestionSearchDatabase, QuestionSearchEntries> {
  $QuestionSearchEntriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );
}

class $QuestionSearchEntriesOrderingComposer
    extends Composer<_$QuestionSearchDatabase, QuestionSearchEntries> {
  $QuestionSearchEntriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );
}

class $QuestionSearchEntriesAnnotationComposer
    extends Composer<_$QuestionSearchDatabase, QuestionSearchEntries> {
  $QuestionSearchEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get answers =>
      $composableBuilder(column: $table.answers, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);
}

class $QuestionSearchEntriesTableManager
    extends
        RootTableManager<
          _$QuestionSearchDatabase,
          QuestionSearchEntries,
          QuestionSearchEntry,
          $QuestionSearchEntriesFilterComposer,
          $QuestionSearchEntriesOrderingComposer,
          $QuestionSearchEntriesAnnotationComposer,
          $QuestionSearchEntriesCreateCompanionBuilder,
          $QuestionSearchEntriesUpdateCompanionBuilder,
          (
            QuestionSearchEntry,
            BaseReferences<
              _$QuestionSearchDatabase,
              QuestionSearchEntries,
              QuestionSearchEntry
            >,
          ),
          QuestionSearchEntry,
          PrefetchHooks Function()
        > {
  $QuestionSearchEntriesTableManager(
    _$QuestionSearchDatabase db,
    QuestionSearchEntries table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QuestionSearchEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QuestionSearchEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QuestionSearchEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bankId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<String> answers = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionSearchEntriesCompanion(
                bankId: bankId,
                code: code,
                section: section,
                prompt: prompt,
                answers: answers,
                reference: reference,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankId,
                required String code,
                required String section,
                required String prompt,
                required String answers,
                required String reference,
                Value<int> rowid = const Value.absent(),
              }) => QuestionSearchEntriesCompanion.insert(
                bankId: bankId,
                code: code,
                section: section,
                prompt: prompt,
                answers: answers,
                reference: reference,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<QuestionSearchEntries, QuestionSearchEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$QuestionSearchDatabase,
                    QuestionSearchEntries,
                    QuestionSearchEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $QuestionSearchEntriesProcessedTableManager =
    ProcessedTableManager<
      _$QuestionSearchDatabase,
      QuestionSearchEntries,
      QuestionSearchEntry,
      $QuestionSearchEntriesFilterComposer,
      $QuestionSearchEntriesOrderingComposer,
      $QuestionSearchEntriesAnnotationComposer,
      $QuestionSearchEntriesCreateCompanionBuilder,
      $QuestionSearchEntriesUpdateCompanionBuilder,
      (
        QuestionSearchEntry,
        BaseReferences<
          _$QuestionSearchDatabase,
          QuestionSearchEntries,
          QuestionSearchEntry
        >,
      ),
      QuestionSearchEntry,
      PrefetchHooks Function()
    >;
typedef $QuestionSearchBankStatesCreateCompanionBuilder =
    QuestionSearchBankStatesCompanion Function({
      required String bankId,
      required String fingerprint,
      Value<int> rowid,
    });
typedef $QuestionSearchBankStatesUpdateCompanionBuilder =
    QuestionSearchBankStatesCompanion Function({
      Value<String> bankId,
      Value<String> fingerprint,
      Value<int> rowid,
    });

class $QuestionSearchBankStatesFilterComposer
    extends Composer<_$QuestionSearchDatabase, QuestionSearchBankStates> {
  $QuestionSearchBankStatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );
}

class $QuestionSearchBankStatesOrderingComposer
    extends Composer<_$QuestionSearchDatabase, QuestionSearchBankStates> {
  $QuestionSearchBankStatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $QuestionSearchBankStatesAnnotationComposer
    extends Composer<_$QuestionSearchDatabase, QuestionSearchBankStates> {
  $QuestionSearchBankStatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );
}

class $QuestionSearchBankStatesTableManager
    extends
        RootTableManager<
          _$QuestionSearchDatabase,
          QuestionSearchBankStates,
          QuestionSearchBankState,
          $QuestionSearchBankStatesFilterComposer,
          $QuestionSearchBankStatesOrderingComposer,
          $QuestionSearchBankStatesAnnotationComposer,
          $QuestionSearchBankStatesCreateCompanionBuilder,
          $QuestionSearchBankStatesUpdateCompanionBuilder,
          (
            QuestionSearchBankState,
            BaseReferences<
              _$QuestionSearchDatabase,
              QuestionSearchBankStates,
              QuestionSearchBankState
            >,
          ),
          QuestionSearchBankState,
          PrefetchHooks Function()
        > {
  $QuestionSearchBankStatesTableManager(
    _$QuestionSearchDatabase db,
    QuestionSearchBankStates table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QuestionSearchBankStatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QuestionSearchBankStatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QuestionSearchBankStatesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bankId = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionSearchBankStatesCompanion(
                bankId: bankId,
                fingerprint: fingerprint,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankId,
                required String fingerprint,
                Value<int> rowid = const Value.absent(),
              }) => QuestionSearchBankStatesCompanion.insert(
                bankId: bankId,
                fingerprint: fingerprint,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    QuestionSearchBankStates,
                    QuestionSearchBankState
                  >(table),
                  BaseReferences<
                    _$QuestionSearchDatabase,
                    QuestionSearchBankStates,
                    QuestionSearchBankState
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $QuestionSearchBankStatesProcessedTableManager =
    ProcessedTableManager<
      _$QuestionSearchDatabase,
      QuestionSearchBankStates,
      QuestionSearchBankState,
      $QuestionSearchBankStatesFilterComposer,
      $QuestionSearchBankStatesOrderingComposer,
      $QuestionSearchBankStatesAnnotationComposer,
      $QuestionSearchBankStatesCreateCompanionBuilder,
      $QuestionSearchBankStatesUpdateCompanionBuilder,
      (
        QuestionSearchBankState,
        BaseReferences<
          _$QuestionSearchDatabase,
          QuestionSearchBankStates,
          QuestionSearchBankState
        >,
      ),
      QuestionSearchBankState,
      PrefetchHooks Function()
    >;

class $QuestionSearchDatabaseManager {
  final _$QuestionSearchDatabase _db;
  $QuestionSearchDatabaseManager(this._db);
  $QuestionSearchEntriesTableManager get questionSearchEntries =>
      $QuestionSearchEntriesTableManager(_db, _db.questionSearchEntries);
  $QuestionSearchBankStatesTableManager get questionSearchBankStates =>
      $QuestionSearchBankStatesTableManager(_db, _db.questionSearchBankStates);
}
