// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_database.dart';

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

class GlossarySearchEntries extends Table
    with
        TableInfo<GlossarySearchEntries, GlossarySearchEntry>,
        VirtualTableInfo<GlossarySearchEntries, GlossarySearchEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  GlossarySearchEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _termIdMeta = const VerificationMeta('termId');
  late final GeneratedColumn<String> termId = GeneratedColumn<String>(
    'term_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _aliasesMeta = const VerificationMeta(
    'aliases',
  );
  late final GeneratedColumn<String> aliases = GeneratedColumn<String>(
    'aliases',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bankId,
    termId,
    term,
    aliases,
    definition,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'glossary_search_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<GlossarySearchEntry> instance, {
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
    if (data.containsKey('term_id')) {
      context.handle(
        _termIdMeta,
        termId.isAcceptableOrUnknown(data['term_id']!, _termIdMeta),
      );
    } else if (isInserting) {
      context.missing(_termIdMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('aliases')) {
      context.handle(
        _aliasesMeta,
        aliases.isAcceptableOrUnknown(data['aliases']!, _aliasesMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasesMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
      );
    } else if (isInserting) {
      context.missing(_definitionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  GlossarySearchEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlossarySearchEntry(
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      termId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      aliases: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aliases'],
      )!,
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
    );
  }

  @override
  GlossarySearchEntries createAlias(String alias) {
    return GlossarySearchEntries(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(bank_id UNINDEXED, term_id UNINDEXED, term, aliases, definition, tokenize = \'unicode61 remove_diacritics 2\')';
}

class GlossarySearchEntry extends DataClass
    implements Insertable<GlossarySearchEntry> {
  final String bankId;
  final String termId;
  final String term;
  final String aliases;
  final String definition;
  const GlossarySearchEntry({
    required this.bankId,
    required this.termId,
    required this.term,
    required this.aliases,
    required this.definition,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bank_id'] = Variable<String>(bankId);
    map['term_id'] = Variable<String>(termId);
    map['term'] = Variable<String>(term);
    map['aliases'] = Variable<String>(aliases);
    map['definition'] = Variable<String>(definition);
    return map;
  }

  GlossarySearchEntriesCompanion toCompanion(bool nullToAbsent) {
    return GlossarySearchEntriesCompanion(
      bankId: Value(bankId),
      termId: Value(termId),
      term: Value(term),
      aliases: Value(aliases),
      definition: Value(definition),
    );
  }

  factory GlossarySearchEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlossarySearchEntry(
      bankId: serializer.fromJson<String>(json['bank_id']),
      termId: serializer.fromJson<String>(json['term_id']),
      term: serializer.fromJson<String>(json['term']),
      aliases: serializer.fromJson<String>(json['aliases']),
      definition: serializer.fromJson<String>(json['definition']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bank_id': serializer.toJson<String>(bankId),
      'term_id': serializer.toJson<String>(termId),
      'term': serializer.toJson<String>(term),
      'aliases': serializer.toJson<String>(aliases),
      'definition': serializer.toJson<String>(definition),
    };
  }

  GlossarySearchEntry copyWith({
    String? bankId,
    String? termId,
    String? term,
    String? aliases,
    String? definition,
  }) => GlossarySearchEntry(
    bankId: bankId ?? this.bankId,
    termId: termId ?? this.termId,
    term: term ?? this.term,
    aliases: aliases ?? this.aliases,
    definition: definition ?? this.definition,
  );
  GlossarySearchEntry copyWithCompanion(GlossarySearchEntriesCompanion data) {
    return GlossarySearchEntry(
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      termId: data.termId.present ? data.termId.value : this.termId,
      term: data.term.present ? data.term.value : this.term,
      aliases: data.aliases.present ? data.aliases.value : this.aliases,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlossarySearchEntry(')
          ..write('bankId: $bankId, ')
          ..write('termId: $termId, ')
          ..write('term: $term, ')
          ..write('aliases: $aliases, ')
          ..write('definition: $definition')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bankId, termId, term, aliases, definition);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlossarySearchEntry &&
          other.bankId == this.bankId &&
          other.termId == this.termId &&
          other.term == this.term &&
          other.aliases == this.aliases &&
          other.definition == this.definition);
}

class GlossarySearchEntriesCompanion
    extends UpdateCompanion<GlossarySearchEntry> {
  final Value<String> bankId;
  final Value<String> termId;
  final Value<String> term;
  final Value<String> aliases;
  final Value<String> definition;
  final Value<int> rowid;
  const GlossarySearchEntriesCompanion({
    this.bankId = const Value.absent(),
    this.termId = const Value.absent(),
    this.term = const Value.absent(),
    this.aliases = const Value.absent(),
    this.definition = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GlossarySearchEntriesCompanion.insert({
    required String bankId,
    required String termId,
    required String term,
    required String aliases,
    required String definition,
    this.rowid = const Value.absent(),
  }) : bankId = Value(bankId),
       termId = Value(termId),
       term = Value(term),
       aliases = Value(aliases),
       definition = Value(definition);
  static Insertable<GlossarySearchEntry> custom({
    Expression<String>? bankId,
    Expression<String>? termId,
    Expression<String>? term,
    Expression<String>? aliases,
    Expression<String>? definition,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bankId != null) 'bank_id': bankId,
      if (termId != null) 'term_id': termId,
      if (term != null) 'term': term,
      if (aliases != null) 'aliases': aliases,
      if (definition != null) 'definition': definition,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GlossarySearchEntriesCompanion copyWith({
    Value<String>? bankId,
    Value<String>? termId,
    Value<String>? term,
    Value<String>? aliases,
    Value<String>? definition,
    Value<int>? rowid,
  }) {
    return GlossarySearchEntriesCompanion(
      bankId: bankId ?? this.bankId,
      termId: termId ?? this.termId,
      term: term ?? this.term,
      aliases: aliases ?? this.aliases,
      definition: definition ?? this.definition,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (termId.present) {
      map['term_id'] = Variable<String>(termId.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (aliases.present) {
      map['aliases'] = Variable<String>(aliases.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlossarySearchEntriesCompanion(')
          ..write('bankId: $bankId, ')
          ..write('termId: $termId, ')
          ..write('term: $term, ')
          ..write('aliases: $aliases, ')
          ..write('definition: $definition, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class GlossarySearchBankStates extends Table
    with TableInfo<GlossarySearchBankStates, GlossarySearchBankState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  GlossarySearchBankStates(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'glossary_search_bank_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<GlossarySearchBankState> instance, {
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
  GlossarySearchBankState map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlossarySearchBankState(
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
  GlossarySearchBankStates createAlias(String alias) {
    return GlossarySearchBankStates(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class GlossarySearchBankState extends DataClass
    implements Insertable<GlossarySearchBankState> {
  final String bankId;
  final String fingerprint;
  const GlossarySearchBankState({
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

  GlossarySearchBankStatesCompanion toCompanion(bool nullToAbsent) {
    return GlossarySearchBankStatesCompanion(
      bankId: Value(bankId),
      fingerprint: Value(fingerprint),
    );
  }

  factory GlossarySearchBankState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlossarySearchBankState(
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

  GlossarySearchBankState copyWith({String? bankId, String? fingerprint}) =>
      GlossarySearchBankState(
        bankId: bankId ?? this.bankId,
        fingerprint: fingerprint ?? this.fingerprint,
      );
  GlossarySearchBankState copyWithCompanion(
    GlossarySearchBankStatesCompanion data,
  ) {
    return GlossarySearchBankState(
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlossarySearchBankState(')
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
      (other is GlossarySearchBankState &&
          other.bankId == this.bankId &&
          other.fingerprint == this.fingerprint);
}

class GlossarySearchBankStatesCompanion
    extends UpdateCompanion<GlossarySearchBankState> {
  final Value<String> bankId;
  final Value<String> fingerprint;
  final Value<int> rowid;
  const GlossarySearchBankStatesCompanion({
    this.bankId = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GlossarySearchBankStatesCompanion.insert({
    required String bankId,
    required String fingerprint,
    this.rowid = const Value.absent(),
  }) : bankId = Value(bankId),
       fingerprint = Value(fingerprint);
  static Insertable<GlossarySearchBankState> custom({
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

  GlossarySearchBankStatesCompanion copyWith({
    Value<String>? bankId,
    Value<String>? fingerprint,
    Value<int>? rowid,
  }) {
    return GlossarySearchBankStatesCompanion(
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
    return (StringBuffer('GlossarySearchBankStatesCompanion(')
          ..write('bankId: $bankId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SearchDatabase extends GeneratedDatabase {
  _$SearchDatabase(QueryExecutor e) : super(e);
  $SearchDatabaseManager get managers => $SearchDatabaseManager(this);
  late final QuestionSearchEntries questionSearchEntries =
      QuestionSearchEntries(this);
  late final QuestionSearchBankStates questionSearchBankStates =
      QuestionSearchBankStates(this);
  late final GlossarySearchEntries glossarySearchEntries =
      GlossarySearchEntries(this);
  late final GlossarySearchBankStates glossarySearchBankStates =
      GlossarySearchBankStates(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    questionSearchEntries,
    questionSearchBankStates,
    glossarySearchEntries,
    glossarySearchBankStates,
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
    extends Composer<_$SearchDatabase, QuestionSearchEntries> {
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
    extends Composer<_$SearchDatabase, QuestionSearchEntries> {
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
    extends Composer<_$SearchDatabase, QuestionSearchEntries> {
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
          _$SearchDatabase,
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
              _$SearchDatabase,
              QuestionSearchEntries,
              QuestionSearchEntry
            >,
          ),
          QuestionSearchEntry,
          PrefetchHooks Function()
        > {
  $QuestionSearchEntriesTableManager(
    _$SearchDatabase db,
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
                    _$SearchDatabase,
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
      _$SearchDatabase,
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
          _$SearchDatabase,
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
    extends Composer<_$SearchDatabase, QuestionSearchBankStates> {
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
    extends Composer<_$SearchDatabase, QuestionSearchBankStates> {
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
    extends Composer<_$SearchDatabase, QuestionSearchBankStates> {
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
          _$SearchDatabase,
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
              _$SearchDatabase,
              QuestionSearchBankStates,
              QuestionSearchBankState
            >,
          ),
          QuestionSearchBankState,
          PrefetchHooks Function()
        > {
  $QuestionSearchBankStatesTableManager(
    _$SearchDatabase db,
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
                    _$SearchDatabase,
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
      _$SearchDatabase,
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
          _$SearchDatabase,
          QuestionSearchBankStates,
          QuestionSearchBankState
        >,
      ),
      QuestionSearchBankState,
      PrefetchHooks Function()
    >;
typedef $GlossarySearchEntriesCreateCompanionBuilder =
    GlossarySearchEntriesCompanion Function({
      required String bankId,
      required String termId,
      required String term,
      required String aliases,
      required String definition,
      Value<int> rowid,
    });
typedef $GlossarySearchEntriesUpdateCompanionBuilder =
    GlossarySearchEntriesCompanion Function({
      Value<String> bankId,
      Value<String> termId,
      Value<String> term,
      Value<String> aliases,
      Value<String> definition,
      Value<int> rowid,
    });

class $GlossarySearchEntriesFilterComposer
    extends Composer<_$SearchDatabase, GlossarySearchEntries> {
  $GlossarySearchEntriesFilterComposer({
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

  ColumnFilters<String> get termId => $composableBuilder(
    column: $table.termId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aliases => $composableBuilder(
    column: $table.aliases,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnFilters(column),
  );
}

class $GlossarySearchEntriesOrderingComposer
    extends Composer<_$SearchDatabase, GlossarySearchEntries> {
  $GlossarySearchEntriesOrderingComposer({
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

  ColumnOrderings<String> get termId => $composableBuilder(
    column: $table.termId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliases => $composableBuilder(
    column: $table.aliases,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnOrderings(column),
  );
}

class $GlossarySearchEntriesAnnotationComposer
    extends Composer<_$SearchDatabase, GlossarySearchEntries> {
  $GlossarySearchEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get termId =>
      $composableBuilder(column: $table.termId, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get aliases =>
      $composableBuilder(column: $table.aliases, builder: (column) => column);

  GeneratedColumn<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => column,
  );
}

class $GlossarySearchEntriesTableManager
    extends
        RootTableManager<
          _$SearchDatabase,
          GlossarySearchEntries,
          GlossarySearchEntry,
          $GlossarySearchEntriesFilterComposer,
          $GlossarySearchEntriesOrderingComposer,
          $GlossarySearchEntriesAnnotationComposer,
          $GlossarySearchEntriesCreateCompanionBuilder,
          $GlossarySearchEntriesUpdateCompanionBuilder,
          (
            GlossarySearchEntry,
            BaseReferences<
              _$SearchDatabase,
              GlossarySearchEntries,
              GlossarySearchEntry
            >,
          ),
          GlossarySearchEntry,
          PrefetchHooks Function()
        > {
  $GlossarySearchEntriesTableManager(
    _$SearchDatabase db,
    GlossarySearchEntries table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $GlossarySearchEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $GlossarySearchEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $GlossarySearchEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bankId = const Value.absent(),
                Value<String> termId = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<String> aliases = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GlossarySearchEntriesCompanion(
                bankId: bankId,
                termId: termId,
                term: term,
                aliases: aliases,
                definition: definition,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankId,
                required String termId,
                required String term,
                required String aliases,
                required String definition,
                Value<int> rowid = const Value.absent(),
              }) => GlossarySearchEntriesCompanion.insert(
                bankId: bankId,
                termId: termId,
                term: term,
                aliases: aliases,
                definition: definition,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<GlossarySearchEntries, GlossarySearchEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$SearchDatabase,
                    GlossarySearchEntries,
                    GlossarySearchEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $GlossarySearchEntriesProcessedTableManager =
    ProcessedTableManager<
      _$SearchDatabase,
      GlossarySearchEntries,
      GlossarySearchEntry,
      $GlossarySearchEntriesFilterComposer,
      $GlossarySearchEntriesOrderingComposer,
      $GlossarySearchEntriesAnnotationComposer,
      $GlossarySearchEntriesCreateCompanionBuilder,
      $GlossarySearchEntriesUpdateCompanionBuilder,
      (
        GlossarySearchEntry,
        BaseReferences<
          _$SearchDatabase,
          GlossarySearchEntries,
          GlossarySearchEntry
        >,
      ),
      GlossarySearchEntry,
      PrefetchHooks Function()
    >;
typedef $GlossarySearchBankStatesCreateCompanionBuilder =
    GlossarySearchBankStatesCompanion Function({
      required String bankId,
      required String fingerprint,
      Value<int> rowid,
    });
typedef $GlossarySearchBankStatesUpdateCompanionBuilder =
    GlossarySearchBankStatesCompanion Function({
      Value<String> bankId,
      Value<String> fingerprint,
      Value<int> rowid,
    });

class $GlossarySearchBankStatesFilterComposer
    extends Composer<_$SearchDatabase, GlossarySearchBankStates> {
  $GlossarySearchBankStatesFilterComposer({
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

class $GlossarySearchBankStatesOrderingComposer
    extends Composer<_$SearchDatabase, GlossarySearchBankStates> {
  $GlossarySearchBankStatesOrderingComposer({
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

class $GlossarySearchBankStatesAnnotationComposer
    extends Composer<_$SearchDatabase, GlossarySearchBankStates> {
  $GlossarySearchBankStatesAnnotationComposer({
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

class $GlossarySearchBankStatesTableManager
    extends
        RootTableManager<
          _$SearchDatabase,
          GlossarySearchBankStates,
          GlossarySearchBankState,
          $GlossarySearchBankStatesFilterComposer,
          $GlossarySearchBankStatesOrderingComposer,
          $GlossarySearchBankStatesAnnotationComposer,
          $GlossarySearchBankStatesCreateCompanionBuilder,
          $GlossarySearchBankStatesUpdateCompanionBuilder,
          (
            GlossarySearchBankState,
            BaseReferences<
              _$SearchDatabase,
              GlossarySearchBankStates,
              GlossarySearchBankState
            >,
          ),
          GlossarySearchBankState,
          PrefetchHooks Function()
        > {
  $GlossarySearchBankStatesTableManager(
    _$SearchDatabase db,
    GlossarySearchBankStates table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $GlossarySearchBankStatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $GlossarySearchBankStatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $GlossarySearchBankStatesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bankId = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GlossarySearchBankStatesCompanion(
                bankId: bankId,
                fingerprint: fingerprint,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankId,
                required String fingerprint,
                Value<int> rowid = const Value.absent(),
              }) => GlossarySearchBankStatesCompanion.insert(
                bankId: bankId,
                fingerprint: fingerprint,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    GlossarySearchBankStates,
                    GlossarySearchBankState
                  >(table),
                  BaseReferences<
                    _$SearchDatabase,
                    GlossarySearchBankStates,
                    GlossarySearchBankState
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $GlossarySearchBankStatesProcessedTableManager =
    ProcessedTableManager<
      _$SearchDatabase,
      GlossarySearchBankStates,
      GlossarySearchBankState,
      $GlossarySearchBankStatesFilterComposer,
      $GlossarySearchBankStatesOrderingComposer,
      $GlossarySearchBankStatesAnnotationComposer,
      $GlossarySearchBankStatesCreateCompanionBuilder,
      $GlossarySearchBankStatesUpdateCompanionBuilder,
      (
        GlossarySearchBankState,
        BaseReferences<
          _$SearchDatabase,
          GlossarySearchBankStates,
          GlossarySearchBankState
        >,
      ),
      GlossarySearchBankState,
      PrefetchHooks Function()
    >;

class $SearchDatabaseManager {
  final _$SearchDatabase _db;
  $SearchDatabaseManager(this._db);
  $QuestionSearchEntriesTableManager get questionSearchEntries =>
      $QuestionSearchEntriesTableManager(_db, _db.questionSearchEntries);
  $QuestionSearchBankStatesTableManager get questionSearchBankStates =>
      $QuestionSearchBankStatesTableManager(_db, _db.questionSearchBankStates);
  $GlossarySearchEntriesTableManager get glossarySearchEntries =>
      $GlossarySearchEntriesTableManager(_db, _db.glossarySearchEntries);
  $GlossarySearchBankStatesTableManager get glossarySearchBankStates =>
      $GlossarySearchBankStatesTableManager(_db, _db.glossarySearchBankStates);
}
