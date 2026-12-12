// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_database.dart';

// ignore_for_file: type=lint
class $QuestionProgressRecordsTable extends QuestionProgressRecords
    with TableInfo<$QuestionProgressRecordsTable, QuestionProgressRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionProgressRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  @override
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCodeMeta = const VerificationMeta(
    'questionCode',
  );
  @override
  late final GeneratedColumn<String> questionCode = GeneratedColumn<String>(
    'question_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSelectedOptionMeta =
      const VerificationMeta('lastSelectedOption');
  @override
  late final GeneratedColumn<String> lastSelectedOption =
      GeneratedColumn<String>(
        'last_selected_option',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 1,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _correctOptionMeta = const VerificationMeta(
    'correctOption',
  );
  @override
  late final GeneratedColumn<String> correctOption = GeneratedColumn<String>(
    'correct_option',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastAnswerWasCorrectMeta =
      const VerificationMeta('lastAnswerWasCorrect');
  @override
  late final GeneratedColumn<bool> lastAnswerWasCorrect = GeneratedColumn<bool>(
    'last_answer_was_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("last_answer_was_correct" IN (0, 1))',
    ),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAttemptsMeta = const VerificationMeta(
    'correctAttempts',
  );
  @override
  late final GeneratedColumn<int> correctAttempts = GeneratedColumn<int>(
    'correct_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectAttemptsMeta = const VerificationMeta(
    'incorrectAttempts',
  );
  @override
  late final GeneratedColumn<int> incorrectAttempts = GeneratedColumn<int>(
    'incorrect_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstAnsweredAtMeta = const VerificationMeta(
    'firstAnsweredAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstAnsweredAt =
      GeneratedColumn<DateTime>(
        'first_answered_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastAnsweredAtMeta = const VerificationMeta(
    'lastAnsweredAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAnsweredAt =
      GeneratedColumn<DateTime>(
        'last_answered_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    bankId,
    questionCode,
    section,
    lastSelectedOption,
    correctOption,
    lastAnswerWasCorrect,
    attempts,
    correctAttempts,
    incorrectAttempts,
    firstAnsweredAt,
    lastAnsweredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_progress_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionProgressRecord> instance, {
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
    if (data.containsKey('question_code')) {
      context.handle(
        _questionCodeMeta,
        questionCode.isAcceptableOrUnknown(
          data['question_code']!,
          _questionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCodeMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('last_selected_option')) {
      context.handle(
        _lastSelectedOptionMeta,
        lastSelectedOption.isAcceptableOrUnknown(
          data['last_selected_option']!,
          _lastSelectedOptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSelectedOptionMeta);
    }
    if (data.containsKey('correct_option')) {
      context.handle(
        _correctOptionMeta,
        correctOption.isAcceptableOrUnknown(
          data['correct_option']!,
          _correctOptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctOptionMeta);
    }
    if (data.containsKey('last_answer_was_correct')) {
      context.handle(
        _lastAnswerWasCorrectMeta,
        lastAnswerWasCorrect.isAcceptableOrUnknown(
          data['last_answer_was_correct']!,
          _lastAnswerWasCorrectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAnswerWasCorrectMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptsMeta);
    }
    if (data.containsKey('correct_attempts')) {
      context.handle(
        _correctAttemptsMeta,
        correctAttempts.isAcceptableOrUnknown(
          data['correct_attempts']!,
          _correctAttemptsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAttemptsMeta);
    }
    if (data.containsKey('incorrect_attempts')) {
      context.handle(
        _incorrectAttemptsMeta,
        incorrectAttempts.isAcceptableOrUnknown(
          data['incorrect_attempts']!,
          _incorrectAttemptsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incorrectAttemptsMeta);
    }
    if (data.containsKey('first_answered_at')) {
      context.handle(
        _firstAnsweredAtMeta,
        firstAnsweredAt.isAcceptableOrUnknown(
          data['first_answered_at']!,
          _firstAnsweredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstAnsweredAtMeta);
    }
    if (data.containsKey('last_answered_at')) {
      context.handle(
        _lastAnsweredAtMeta,
        lastAnsweredAt.isAcceptableOrUnknown(
          data['last_answered_at']!,
          _lastAnsweredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAnsweredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bankId, questionCode};
  @override
  QuestionProgressRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionProgressRecord(
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      questionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_code'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      lastSelectedOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_selected_option'],
      )!,
      correctOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_option'],
      )!,
      lastAnswerWasCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}last_answer_was_correct'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      correctAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_attempts'],
      )!,
      incorrectAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_attempts'],
      )!,
      firstAnsweredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_answered_at'],
      )!,
      lastAnsweredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_answered_at'],
      )!,
    );
  }

  @override
  $QuestionProgressRecordsTable createAlias(String alias) {
    return $QuestionProgressRecordsTable(attachedDatabase, alias);
  }
}

class QuestionProgressRecord extends DataClass
    implements Insertable<QuestionProgressRecord> {
  final String bankId;
  final String questionCode;
  final String section;
  final String lastSelectedOption;
  final String correctOption;
  final bool lastAnswerWasCorrect;
  final int attempts;
  final int correctAttempts;
  final int incorrectAttempts;
  final DateTime firstAnsweredAt;
  final DateTime lastAnsweredAt;
  const QuestionProgressRecord({
    required this.bankId,
    required this.questionCode,
    required this.section,
    required this.lastSelectedOption,
    required this.correctOption,
    required this.lastAnswerWasCorrect,
    required this.attempts,
    required this.correctAttempts,
    required this.incorrectAttempts,
    required this.firstAnsweredAt,
    required this.lastAnsweredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bank_id'] = Variable<String>(bankId);
    map['question_code'] = Variable<String>(questionCode);
    map['section'] = Variable<String>(section);
    map['last_selected_option'] = Variable<String>(lastSelectedOption);
    map['correct_option'] = Variable<String>(correctOption);
    map['last_answer_was_correct'] = Variable<bool>(lastAnswerWasCorrect);
    map['attempts'] = Variable<int>(attempts);
    map['correct_attempts'] = Variable<int>(correctAttempts);
    map['incorrect_attempts'] = Variable<int>(incorrectAttempts);
    map['first_answered_at'] = Variable<DateTime>(firstAnsweredAt);
    map['last_answered_at'] = Variable<DateTime>(lastAnsweredAt);
    return map;
  }

  QuestionProgressRecordsCompanion toCompanion(bool nullToAbsent) {
    return QuestionProgressRecordsCompanion(
      bankId: Value(bankId),
      questionCode: Value(questionCode),
      section: Value(section),
      lastSelectedOption: Value(lastSelectedOption),
      correctOption: Value(correctOption),
      lastAnswerWasCorrect: Value(lastAnswerWasCorrect),
      attempts: Value(attempts),
      correctAttempts: Value(correctAttempts),
      incorrectAttempts: Value(incorrectAttempts),
      firstAnsweredAt: Value(firstAnsweredAt),
      lastAnsweredAt: Value(lastAnsweredAt),
    );
  }

  factory QuestionProgressRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionProgressRecord(
      bankId: serializer.fromJson<String>(json['bankId']),
      questionCode: serializer.fromJson<String>(json['questionCode']),
      section: serializer.fromJson<String>(json['section']),
      lastSelectedOption: serializer.fromJson<String>(
        json['lastSelectedOption'],
      ),
      correctOption: serializer.fromJson<String>(json['correctOption']),
      lastAnswerWasCorrect: serializer.fromJson<bool>(
        json['lastAnswerWasCorrect'],
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      correctAttempts: serializer.fromJson<int>(json['correctAttempts']),
      incorrectAttempts: serializer.fromJson<int>(json['incorrectAttempts']),
      firstAnsweredAt: serializer.fromJson<DateTime>(json['firstAnsweredAt']),
      lastAnsweredAt: serializer.fromJson<DateTime>(json['lastAnsweredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bankId': serializer.toJson<String>(bankId),
      'questionCode': serializer.toJson<String>(questionCode),
      'section': serializer.toJson<String>(section),
      'lastSelectedOption': serializer.toJson<String>(lastSelectedOption),
      'correctOption': serializer.toJson<String>(correctOption),
      'lastAnswerWasCorrect': serializer.toJson<bool>(lastAnswerWasCorrect),
      'attempts': serializer.toJson<int>(attempts),
      'correctAttempts': serializer.toJson<int>(correctAttempts),
      'incorrectAttempts': serializer.toJson<int>(incorrectAttempts),
      'firstAnsweredAt': serializer.toJson<DateTime>(firstAnsweredAt),
      'lastAnsweredAt': serializer.toJson<DateTime>(lastAnsweredAt),
    };
  }

  QuestionProgressRecord copyWith({
    String? bankId,
    String? questionCode,
    String? section,
    String? lastSelectedOption,
    String? correctOption,
    bool? lastAnswerWasCorrect,
    int? attempts,
    int? correctAttempts,
    int? incorrectAttempts,
    DateTime? firstAnsweredAt,
    DateTime? lastAnsweredAt,
  }) => QuestionProgressRecord(
    bankId: bankId ?? this.bankId,
    questionCode: questionCode ?? this.questionCode,
    section: section ?? this.section,
    lastSelectedOption: lastSelectedOption ?? this.lastSelectedOption,
    correctOption: correctOption ?? this.correctOption,
    lastAnswerWasCorrect: lastAnswerWasCorrect ?? this.lastAnswerWasCorrect,
    attempts: attempts ?? this.attempts,
    correctAttempts: correctAttempts ?? this.correctAttempts,
    incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
    firstAnsweredAt: firstAnsweredAt ?? this.firstAnsweredAt,
    lastAnsweredAt: lastAnsweredAt ?? this.lastAnsweredAt,
  );
  QuestionProgressRecord copyWithCompanion(
    QuestionProgressRecordsCompanion data,
  ) {
    return QuestionProgressRecord(
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      questionCode: data.questionCode.present
          ? data.questionCode.value
          : this.questionCode,
      section: data.section.present ? data.section.value : this.section,
      lastSelectedOption: data.lastSelectedOption.present
          ? data.lastSelectedOption.value
          : this.lastSelectedOption,
      correctOption: data.correctOption.present
          ? data.correctOption.value
          : this.correctOption,
      lastAnswerWasCorrect: data.lastAnswerWasCorrect.present
          ? data.lastAnswerWasCorrect.value
          : this.lastAnswerWasCorrect,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      correctAttempts: data.correctAttempts.present
          ? data.correctAttempts.value
          : this.correctAttempts,
      incorrectAttempts: data.incorrectAttempts.present
          ? data.incorrectAttempts.value
          : this.incorrectAttempts,
      firstAnsweredAt: data.firstAnsweredAt.present
          ? data.firstAnsweredAt.value
          : this.firstAnsweredAt,
      lastAnsweredAt: data.lastAnsweredAt.present
          ? data.lastAnsweredAt.value
          : this.lastAnsweredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionProgressRecord(')
          ..write('bankId: $bankId, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('lastSelectedOption: $lastSelectedOption, ')
          ..write('correctOption: $correctOption, ')
          ..write('lastAnswerWasCorrect: $lastAnswerWasCorrect, ')
          ..write('attempts: $attempts, ')
          ..write('correctAttempts: $correctAttempts, ')
          ..write('incorrectAttempts: $incorrectAttempts, ')
          ..write('firstAnsweredAt: $firstAnsweredAt, ')
          ..write('lastAnsweredAt: $lastAnsweredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bankId,
    questionCode,
    section,
    lastSelectedOption,
    correctOption,
    lastAnswerWasCorrect,
    attempts,
    correctAttempts,
    incorrectAttempts,
    firstAnsweredAt,
    lastAnsweredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionProgressRecord &&
          other.bankId == this.bankId &&
          other.questionCode == this.questionCode &&
          other.section == this.section &&
          other.lastSelectedOption == this.lastSelectedOption &&
          other.correctOption == this.correctOption &&
          other.lastAnswerWasCorrect == this.lastAnswerWasCorrect &&
          other.attempts == this.attempts &&
          other.correctAttempts == this.correctAttempts &&
          other.incorrectAttempts == this.incorrectAttempts &&
          other.firstAnsweredAt == this.firstAnsweredAt &&
          other.lastAnsweredAt == this.lastAnsweredAt);
}

class QuestionProgressRecordsCompanion
    extends UpdateCompanion<QuestionProgressRecord> {
  final Value<String> bankId;
  final Value<String> questionCode;
  final Value<String> section;
  final Value<String> lastSelectedOption;
  final Value<String> correctOption;
  final Value<bool> lastAnswerWasCorrect;
  final Value<int> attempts;
  final Value<int> correctAttempts;
  final Value<int> incorrectAttempts;
  final Value<DateTime> firstAnsweredAt;
  final Value<DateTime> lastAnsweredAt;
  final Value<int> rowid;
  const QuestionProgressRecordsCompanion({
    this.bankId = const Value.absent(),
    this.questionCode = const Value.absent(),
    this.section = const Value.absent(),
    this.lastSelectedOption = const Value.absent(),
    this.correctOption = const Value.absent(),
    this.lastAnswerWasCorrect = const Value.absent(),
    this.attempts = const Value.absent(),
    this.correctAttempts = const Value.absent(),
    this.incorrectAttempts = const Value.absent(),
    this.firstAnsweredAt = const Value.absent(),
    this.lastAnsweredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionProgressRecordsCompanion.insert({
    required String bankId,
    required String questionCode,
    required String section,
    required String lastSelectedOption,
    required String correctOption,
    required bool lastAnswerWasCorrect,
    required int attempts,
    required int correctAttempts,
    required int incorrectAttempts,
    required DateTime firstAnsweredAt,
    required DateTime lastAnsweredAt,
    this.rowid = const Value.absent(),
  }) : bankId = Value(bankId),
       questionCode = Value(questionCode),
       section = Value(section),
       lastSelectedOption = Value(lastSelectedOption),
       correctOption = Value(correctOption),
       lastAnswerWasCorrect = Value(lastAnswerWasCorrect),
       attempts = Value(attempts),
       correctAttempts = Value(correctAttempts),
       incorrectAttempts = Value(incorrectAttempts),
       firstAnsweredAt = Value(firstAnsweredAt),
       lastAnsweredAt = Value(lastAnsweredAt);
  static Insertable<QuestionProgressRecord> custom({
    Expression<String>? bankId,
    Expression<String>? questionCode,
    Expression<String>? section,
    Expression<String>? lastSelectedOption,
    Expression<String>? correctOption,
    Expression<bool>? lastAnswerWasCorrect,
    Expression<int>? attempts,
    Expression<int>? correctAttempts,
    Expression<int>? incorrectAttempts,
    Expression<DateTime>? firstAnsweredAt,
    Expression<DateTime>? lastAnsweredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bankId != null) 'bank_id': bankId,
      if (questionCode != null) 'question_code': questionCode,
      if (section != null) 'section': section,
      if (lastSelectedOption != null)
        'last_selected_option': lastSelectedOption,
      if (correctOption != null) 'correct_option': correctOption,
      if (lastAnswerWasCorrect != null)
        'last_answer_was_correct': lastAnswerWasCorrect,
      if (attempts != null) 'attempts': attempts,
      if (correctAttempts != null) 'correct_attempts': correctAttempts,
      if (incorrectAttempts != null) 'incorrect_attempts': incorrectAttempts,
      if (firstAnsweredAt != null) 'first_answered_at': firstAnsweredAt,
      if (lastAnsweredAt != null) 'last_answered_at': lastAnsweredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionProgressRecordsCompanion copyWith({
    Value<String>? bankId,
    Value<String>? questionCode,
    Value<String>? section,
    Value<String>? lastSelectedOption,
    Value<String>? correctOption,
    Value<bool>? lastAnswerWasCorrect,
    Value<int>? attempts,
    Value<int>? correctAttempts,
    Value<int>? incorrectAttempts,
    Value<DateTime>? firstAnsweredAt,
    Value<DateTime>? lastAnsweredAt,
    Value<int>? rowid,
  }) {
    return QuestionProgressRecordsCompanion(
      bankId: bankId ?? this.bankId,
      questionCode: questionCode ?? this.questionCode,
      section: section ?? this.section,
      lastSelectedOption: lastSelectedOption ?? this.lastSelectedOption,
      correctOption: correctOption ?? this.correctOption,
      lastAnswerWasCorrect: lastAnswerWasCorrect ?? this.lastAnswerWasCorrect,
      attempts: attempts ?? this.attempts,
      correctAttempts: correctAttempts ?? this.correctAttempts,
      incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
      firstAnsweredAt: firstAnsweredAt ?? this.firstAnsweredAt,
      lastAnsweredAt: lastAnsweredAt ?? this.lastAnsweredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (questionCode.present) {
      map['question_code'] = Variable<String>(questionCode.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (lastSelectedOption.present) {
      map['last_selected_option'] = Variable<String>(lastSelectedOption.value);
    }
    if (correctOption.present) {
      map['correct_option'] = Variable<String>(correctOption.value);
    }
    if (lastAnswerWasCorrect.present) {
      map['last_answer_was_correct'] = Variable<bool>(
        lastAnswerWasCorrect.value,
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (correctAttempts.present) {
      map['correct_attempts'] = Variable<int>(correctAttempts.value);
    }
    if (incorrectAttempts.present) {
      map['incorrect_attempts'] = Variable<int>(incorrectAttempts.value);
    }
    if (firstAnsweredAt.present) {
      map['first_answered_at'] = Variable<DateTime>(firstAnsweredAt.value);
    }
    if (lastAnsweredAt.present) {
      map['last_answered_at'] = Variable<DateTime>(lastAnsweredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionProgressRecordsCompanion(')
          ..write('bankId: $bankId, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('lastSelectedOption: $lastSelectedOption, ')
          ..write('correctOption: $correctOption, ')
          ..write('lastAnswerWasCorrect: $lastAnswerWasCorrect, ')
          ..write('attempts: $attempts, ')
          ..write('correctAttempts: $correctAttempts, ')
          ..write('incorrectAttempts: $incorrectAttempts, ')
          ..write('firstAnsweredAt: $firstAnsweredAt, ')
          ..write('lastAnsweredAt: $lastAnsweredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionAttemptRecordsTable extends QuestionAttemptRecords
    with TableInfo<$QuestionAttemptRecordsTable, QuestionAttemptRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionAttemptRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  @override
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCodeMeta = const VerificationMeta(
    'questionCode',
  );
  @override
  late final GeneratedColumn<String> questionCode = GeneratedColumn<String>(
    'question_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedOptionMeta = const VerificationMeta(
    'selectedOption',
  );
  @override
  late final GeneratedColumn<String> selectedOption = GeneratedColumn<String>(
    'selected_option',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctOptionMeta = const VerificationMeta(
    'correctOption',
  );
  @override
  late final GeneratedColumn<String> correctOption = GeneratedColumn<String>(
    'correct_option',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examSessionIdMeta = const VerificationMeta(
    'examSessionId',
  );
  @override
  late final GeneratedColumn<int> examSessionId = GeneratedColumn<int>(
    'exam_session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bankId,
    questionCode,
    section,
    selectedOption,
    correctOption,
    isCorrect,
    answeredAt,
    examSessionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_attempt_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionAttemptRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank_id')) {
      context.handle(
        _bankIdMeta,
        bankId.isAcceptableOrUnknown(data['bank_id']!, _bankIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bankIdMeta);
    }
    if (data.containsKey('question_code')) {
      context.handle(
        _questionCodeMeta,
        questionCode.isAcceptableOrUnknown(
          data['question_code']!,
          _questionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCodeMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('selected_option')) {
      context.handle(
        _selectedOptionMeta,
        selectedOption.isAcceptableOrUnknown(
          data['selected_option']!,
          _selectedOptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedOptionMeta);
    }
    if (data.containsKey('correct_option')) {
      context.handle(
        _correctOptionMeta,
        correctOption.isAcceptableOrUnknown(
          data['correct_option']!,
          _correctOptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctOptionMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    if (data.containsKey('exam_session_id')) {
      context.handle(
        _examSessionIdMeta,
        examSessionId.isAcceptableOrUnknown(
          data['exam_session_id']!,
          _examSessionIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionAttemptRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionAttemptRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      questionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_code'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      selectedOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_option'],
      )!,
      correctOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_option'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
      examSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_session_id'],
      ),
    );
  }

  @override
  $QuestionAttemptRecordsTable createAlias(String alias) {
    return $QuestionAttemptRecordsTable(attachedDatabase, alias);
  }
}

class QuestionAttemptRecord extends DataClass
    implements Insertable<QuestionAttemptRecord> {
  final int id;
  final String bankId;
  final String questionCode;
  final String section;
  final String selectedOption;
  final String correctOption;
  final bool isCorrect;
  final DateTime answeredAt;

  /// The simulacro this answer was given in, or null outside one. It may name
  /// no [ExamResultRecords] row: abandoned simulacros are not saved.
  final int? examSessionId;
  const QuestionAttemptRecord({
    required this.id,
    required this.bankId,
    required this.questionCode,
    required this.section,
    required this.selectedOption,
    required this.correctOption,
    required this.isCorrect,
    required this.answeredAt,
    this.examSessionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank_id'] = Variable<String>(bankId);
    map['question_code'] = Variable<String>(questionCode);
    map['section'] = Variable<String>(section);
    map['selected_option'] = Variable<String>(selectedOption);
    map['correct_option'] = Variable<String>(correctOption);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['answered_at'] = Variable<DateTime>(answeredAt);
    if (!nullToAbsent || examSessionId != null) {
      map['exam_session_id'] = Variable<int>(examSessionId);
    }
    return map;
  }

  QuestionAttemptRecordsCompanion toCompanion(bool nullToAbsent) {
    return QuestionAttemptRecordsCompanion(
      id: Value(id),
      bankId: Value(bankId),
      questionCode: Value(questionCode),
      section: Value(section),
      selectedOption: Value(selectedOption),
      correctOption: Value(correctOption),
      isCorrect: Value(isCorrect),
      answeredAt: Value(answeredAt),
      examSessionId: examSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(examSessionId),
    );
  }

  factory QuestionAttemptRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionAttemptRecord(
      id: serializer.fromJson<int>(json['id']),
      bankId: serializer.fromJson<String>(json['bankId']),
      questionCode: serializer.fromJson<String>(json['questionCode']),
      section: serializer.fromJson<String>(json['section']),
      selectedOption: serializer.fromJson<String>(json['selectedOption']),
      correctOption: serializer.fromJson<String>(json['correctOption']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
      examSessionId: serializer.fromJson<int?>(json['examSessionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bankId': serializer.toJson<String>(bankId),
      'questionCode': serializer.toJson<String>(questionCode),
      'section': serializer.toJson<String>(section),
      'selectedOption': serializer.toJson<String>(selectedOption),
      'correctOption': serializer.toJson<String>(correctOption),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
      'examSessionId': serializer.toJson<int?>(examSessionId),
    };
  }

  QuestionAttemptRecord copyWith({
    int? id,
    String? bankId,
    String? questionCode,
    String? section,
    String? selectedOption,
    String? correctOption,
    bool? isCorrect,
    DateTime? answeredAt,
    Value<int?> examSessionId = const Value.absent(),
  }) => QuestionAttemptRecord(
    id: id ?? this.id,
    bankId: bankId ?? this.bankId,
    questionCode: questionCode ?? this.questionCode,
    section: section ?? this.section,
    selectedOption: selectedOption ?? this.selectedOption,
    correctOption: correctOption ?? this.correctOption,
    isCorrect: isCorrect ?? this.isCorrect,
    answeredAt: answeredAt ?? this.answeredAt,
    examSessionId: examSessionId.present
        ? examSessionId.value
        : this.examSessionId,
  );
  QuestionAttemptRecord copyWithCompanion(
    QuestionAttemptRecordsCompanion data,
  ) {
    return QuestionAttemptRecord(
      id: data.id.present ? data.id.value : this.id,
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      questionCode: data.questionCode.present
          ? data.questionCode.value
          : this.questionCode,
      section: data.section.present ? data.section.value : this.section,
      selectedOption: data.selectedOption.present
          ? data.selectedOption.value
          : this.selectedOption,
      correctOption: data.correctOption.present
          ? data.correctOption.value
          : this.correctOption,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
      examSessionId: data.examSessionId.present
          ? data.examSessionId.value
          : this.examSessionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAttemptRecord(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('selectedOption: $selectedOption, ')
          ..write('correctOption: $correctOption, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('examSessionId: $examSessionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bankId,
    questionCode,
    section,
    selectedOption,
    correctOption,
    isCorrect,
    answeredAt,
    examSessionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionAttemptRecord &&
          other.id == this.id &&
          other.bankId == this.bankId &&
          other.questionCode == this.questionCode &&
          other.section == this.section &&
          other.selectedOption == this.selectedOption &&
          other.correctOption == this.correctOption &&
          other.isCorrect == this.isCorrect &&
          other.answeredAt == this.answeredAt &&
          other.examSessionId == this.examSessionId);
}

class QuestionAttemptRecordsCompanion
    extends UpdateCompanion<QuestionAttemptRecord> {
  final Value<int> id;
  final Value<String> bankId;
  final Value<String> questionCode;
  final Value<String> section;
  final Value<String> selectedOption;
  final Value<String> correctOption;
  final Value<bool> isCorrect;
  final Value<DateTime> answeredAt;
  final Value<int?> examSessionId;
  const QuestionAttemptRecordsCompanion({
    this.id = const Value.absent(),
    this.bankId = const Value.absent(),
    this.questionCode = const Value.absent(),
    this.section = const Value.absent(),
    this.selectedOption = const Value.absent(),
    this.correctOption = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.examSessionId = const Value.absent(),
  });
  QuestionAttemptRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String bankId,
    required String questionCode,
    required String section,
    required String selectedOption,
    required String correctOption,
    required bool isCorrect,
    required DateTime answeredAt,
    this.examSessionId = const Value.absent(),
  }) : bankId = Value(bankId),
       questionCode = Value(questionCode),
       section = Value(section),
       selectedOption = Value(selectedOption),
       correctOption = Value(correctOption),
       isCorrect = Value(isCorrect),
       answeredAt = Value(answeredAt);
  static Insertable<QuestionAttemptRecord> custom({
    Expression<int>? id,
    Expression<String>? bankId,
    Expression<String>? questionCode,
    Expression<String>? section,
    Expression<String>? selectedOption,
    Expression<String>? correctOption,
    Expression<bool>? isCorrect,
    Expression<DateTime>? answeredAt,
    Expression<int>? examSessionId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bankId != null) 'bank_id': bankId,
      if (questionCode != null) 'question_code': questionCode,
      if (section != null) 'section': section,
      if (selectedOption != null) 'selected_option': selectedOption,
      if (correctOption != null) 'correct_option': correctOption,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (examSessionId != null) 'exam_session_id': examSessionId,
    });
  }

  QuestionAttemptRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? bankId,
    Value<String>? questionCode,
    Value<String>? section,
    Value<String>? selectedOption,
    Value<String>? correctOption,
    Value<bool>? isCorrect,
    Value<DateTime>? answeredAt,
    Value<int?>? examSessionId,
  }) {
    return QuestionAttemptRecordsCompanion(
      id: id ?? this.id,
      bankId: bankId ?? this.bankId,
      questionCode: questionCode ?? this.questionCode,
      section: section ?? this.section,
      selectedOption: selectedOption ?? this.selectedOption,
      correctOption: correctOption ?? this.correctOption,
      isCorrect: isCorrect ?? this.isCorrect,
      answeredAt: answeredAt ?? this.answeredAt,
      examSessionId: examSessionId ?? this.examSessionId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (questionCode.present) {
      map['question_code'] = Variable<String>(questionCode.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (selectedOption.present) {
      map['selected_option'] = Variable<String>(selectedOption.value);
    }
    if (correctOption.present) {
      map['correct_option'] = Variable<String>(correctOption.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (examSessionId.present) {
      map['exam_session_id'] = Variable<int>(examSessionId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAttemptRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('selectedOption: $selectedOption, ')
          ..write('correctOption: $correctOption, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('examSessionId: $examSessionId')
          ..write(')'))
        .toString();
  }
}

class $ExamResultRecordsTable extends ExamResultRecords
    with TableInfo<$ExamResultRecordsTable, ExamResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamResultRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  @override
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMillisecondsMeta =
      const VerificationMeta('elapsedMilliseconds');
  @override
  late final GeneratedColumn<int> elapsedMilliseconds = GeneratedColumn<int>(
    'elapsed_milliseconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectCountMeta = const VerificationMeta(
    'incorrectCount',
  );
  @override
  late final GeneratedColumn<int> incorrectCount = GeneratedColumn<int>(
    'incorrect_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unansweredCountMeta = const VerificationMeta(
    'unansweredCount',
  );
  @override
  late final GeneratedColumn<int> unansweredCount = GeneratedColumn<int>(
    'unanswered_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreRatioMeta = const VerificationMeta(
    'scoreRatio',
  );
  @override
  late final GeneratedColumn<double> scoreRatio = GeneratedColumn<double>(
    'score_ratio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passedMeta = const VerificationMeta('passed');
  @override
  late final GeneratedColumn<bool> passed = GeneratedColumn<bool>(
    'passed',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("passed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _presetNameMeta = const VerificationMeta(
    'presetName',
  );
  @override
  late final GeneratedColumn<String> presetName = GeneratedColumn<String>(
    'preset_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requestedQuestionCountMeta =
      const VerificationMeta('requestedQuestionCount');
  @override
  late final GeneratedColumn<int> requestedQuestionCount = GeneratedColumn<int>(
    'requested_question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feedbackMeta = const VerificationMeta(
    'feedback',
  );
  @override
  late final GeneratedColumn<String> feedback = GeneratedColumn<String>(
    'feedback',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctPointsMeta = const VerificationMeta(
    'correctPoints',
  );
  @override
  late final GeneratedColumn<double> correctPoints = GeneratedColumn<double>(
    'correct_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _incorrectPointsMeta = const VerificationMeta(
    'incorrectPoints',
  );
  @override
  late final GeneratedColumn<double> incorrectPoints = GeneratedColumn<double>(
    'incorrect_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _unansweredPointsMeta = const VerificationMeta(
    'unansweredPoints',
  );
  @override
  late final GeneratedColumn<double> unansweredPoints = GeneratedColumn<double>(
    'unanswered_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _drawMeta = const VerificationMeta('draw');
  @override
  late final GeneratedColumn<String> draw = GeneratedColumn<String>(
    'draw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('balancedBySection'),
  );
  static const VerificationMeta _termDefinitionsMeta = const VerificationMeta(
    'termDefinitions',
  );
  @override
  late final GeneratedColumn<String> termDefinitions = GeneratedColumn<String>(
    'term_definitions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('available'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bankId,
    examId,
    startedAt,
    finishedAt,
    elapsedMilliseconds,
    correctCount,
    incorrectCount,
    unansweredCount,
    scoreRatio,
    passed,
    presetName,
    requestedQuestionCount,
    feedback,
    searchText,
    correctPoints,
    incorrectPoints,
    unansweredPoints,
    draw,
    termDefinitions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_result_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank_id')) {
      context.handle(
        _bankIdMeta,
        bankId.isAcceptableOrUnknown(data['bank_id']!, _bankIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bankIdMeta);
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMeta);
    }
    if (data.containsKey('elapsed_milliseconds')) {
      context.handle(
        _elapsedMillisecondsMeta,
        elapsedMilliseconds.isAcceptableOrUnknown(
          data['elapsed_milliseconds']!,
          _elapsedMillisecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elapsedMillisecondsMeta);
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctCountMeta);
    }
    if (data.containsKey('incorrect_count')) {
      context.handle(
        _incorrectCountMeta,
        incorrectCount.isAcceptableOrUnknown(
          data['incorrect_count']!,
          _incorrectCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incorrectCountMeta);
    }
    if (data.containsKey('unanswered_count')) {
      context.handle(
        _unansweredCountMeta,
        unansweredCount.isAcceptableOrUnknown(
          data['unanswered_count']!,
          _unansweredCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unansweredCountMeta);
    }
    if (data.containsKey('score_ratio')) {
      context.handle(
        _scoreRatioMeta,
        scoreRatio.isAcceptableOrUnknown(data['score_ratio']!, _scoreRatioMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreRatioMeta);
    }
    if (data.containsKey('passed')) {
      context.handle(
        _passedMeta,
        passed.isAcceptableOrUnknown(data['passed']!, _passedMeta),
      );
    }
    if (data.containsKey('preset_name')) {
      context.handle(
        _presetNameMeta,
        presetName.isAcceptableOrUnknown(data['preset_name']!, _presetNameMeta),
      );
    }
    if (data.containsKey('requested_question_count')) {
      context.handle(
        _requestedQuestionCountMeta,
        requestedQuestionCount.isAcceptableOrUnknown(
          data['requested_question_count']!,
          _requestedQuestionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedQuestionCountMeta);
    }
    if (data.containsKey('feedback')) {
      context.handle(
        _feedbackMeta,
        feedback.isAcceptableOrUnknown(data['feedback']!, _feedbackMeta),
      );
    } else if (isInserting) {
      context.missing(_feedbackMeta);
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    }
    if (data.containsKey('correct_points')) {
      context.handle(
        _correctPointsMeta,
        correctPoints.isAcceptableOrUnknown(
          data['correct_points']!,
          _correctPointsMeta,
        ),
      );
    }
    if (data.containsKey('incorrect_points')) {
      context.handle(
        _incorrectPointsMeta,
        incorrectPoints.isAcceptableOrUnknown(
          data['incorrect_points']!,
          _incorrectPointsMeta,
        ),
      );
    }
    if (data.containsKey('unanswered_points')) {
      context.handle(
        _unansweredPointsMeta,
        unansweredPoints.isAcceptableOrUnknown(
          data['unanswered_points']!,
          _unansweredPointsMeta,
        ),
      );
    }
    if (data.containsKey('draw')) {
      context.handle(
        _drawMeta,
        draw.isAcceptableOrUnknown(data['draw']!, _drawMeta),
      );
    }
    if (data.containsKey('term_definitions')) {
      context.handle(
        _termDefinitionsMeta,
        termDefinitions.isAcceptableOrUnknown(
          data['term_definitions']!,
          _termDefinitionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      )!,
      elapsedMilliseconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_milliseconds'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      incorrectCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_count'],
      )!,
      unansweredCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unanswered_count'],
      )!,
      scoreRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score_ratio'],
      )!,
      passed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}passed'],
      ),
      presetName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset_name'],
      ),
      requestedQuestionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}requested_question_count'],
      )!,
      feedback: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feedback'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      ),
      correctPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}correct_points'],
      )!,
      incorrectPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}incorrect_points'],
      )!,
      unansweredPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unanswered_points'],
      )!,
      draw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draw'],
      )!,
      termDefinitions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_definitions'],
      )!,
    );
  }

  @override
  $ExamResultRecordsTable createAlias(String alias) {
    return $ExamResultRecordsTable(attachedDatabase, alias);
  }
}

class ExamResultRow extends DataClass implements Insertable<ExamResultRow> {
  /// The session id: the start time in microseconds since epoch.
  final int id;
  final String bankId;
  final String examId;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int elapsedMilliseconds;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;
  final double scoreRatio;

  /// Null until exams have a passing criterion (plans/EXAM_HISTORY_PLAN.md).
  final bool? passed;

  /// The preset's name, or null for the bank's own exam.
  final String? presetName;

  /// How many questions the settings asked for. The exam may have had fewer.
  final int requestedQuestionCount;

  /// `immediate` or `endOfExam`.
  final String feedback;

  /// The search whose matches the questions were drawn from, or null when
  /// they were drawn from the whole bank.
  final String? searchText;

  /// Points of each correct, incorrect and unanswered question. Rows from
  /// before version 5 get those of the bank's exam: +1, 0 and 0.
  final double correctPoints;
  final double incorrectPoints;
  final double unansweredPoints;

  /// `balancedBySection`, `unansweredFirst` or `mistakesFirst`.
  final String draw;

  /// `available` or `hidden`. Rows from before version 6 get `available`:
  /// every simulacro showed the definitions then.
  final String termDefinitions;
  const ExamResultRow({
    required this.id,
    required this.bankId,
    required this.examId,
    required this.startedAt,
    required this.finishedAt,
    required this.elapsedMilliseconds,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
    required this.scoreRatio,
    this.passed,
    this.presetName,
    required this.requestedQuestionCount,
    required this.feedback,
    this.searchText,
    required this.correctPoints,
    required this.incorrectPoints,
    required this.unansweredPoints,
    required this.draw,
    required this.termDefinitions,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank_id'] = Variable<String>(bankId);
    map['exam_id'] = Variable<String>(examId);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['finished_at'] = Variable<DateTime>(finishedAt);
    map['elapsed_milliseconds'] = Variable<int>(elapsedMilliseconds);
    map['correct_count'] = Variable<int>(correctCount);
    map['incorrect_count'] = Variable<int>(incorrectCount);
    map['unanswered_count'] = Variable<int>(unansweredCount);
    map['score_ratio'] = Variable<double>(scoreRatio);
    if (!nullToAbsent || passed != null) {
      map['passed'] = Variable<bool>(passed);
    }
    if (!nullToAbsent || presetName != null) {
      map['preset_name'] = Variable<String>(presetName);
    }
    map['requested_question_count'] = Variable<int>(requestedQuestionCount);
    map['feedback'] = Variable<String>(feedback);
    if (!nullToAbsent || searchText != null) {
      map['search_text'] = Variable<String>(searchText);
    }
    map['correct_points'] = Variable<double>(correctPoints);
    map['incorrect_points'] = Variable<double>(incorrectPoints);
    map['unanswered_points'] = Variable<double>(unansweredPoints);
    map['draw'] = Variable<String>(draw);
    map['term_definitions'] = Variable<String>(termDefinitions);
    return map;
  }

  ExamResultRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExamResultRecordsCompanion(
      id: Value(id),
      bankId: Value(bankId),
      examId: Value(examId),
      startedAt: Value(startedAt),
      finishedAt: Value(finishedAt),
      elapsedMilliseconds: Value(elapsedMilliseconds),
      correctCount: Value(correctCount),
      incorrectCount: Value(incorrectCount),
      unansweredCount: Value(unansweredCount),
      scoreRatio: Value(scoreRatio),
      passed: passed == null && nullToAbsent
          ? const Value.absent()
          : Value(passed),
      presetName: presetName == null && nullToAbsent
          ? const Value.absent()
          : Value(presetName),
      requestedQuestionCount: Value(requestedQuestionCount),
      feedback: Value(feedback),
      searchText: searchText == null && nullToAbsent
          ? const Value.absent()
          : Value(searchText),
      correctPoints: Value(correctPoints),
      incorrectPoints: Value(incorrectPoints),
      unansweredPoints: Value(unansweredPoints),
      draw: Value(draw),
      termDefinitions: Value(termDefinitions),
    );
  }

  factory ExamResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamResultRow(
      id: serializer.fromJson<int>(json['id']),
      bankId: serializer.fromJson<String>(json['bankId']),
      examId: serializer.fromJson<String>(json['examId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime>(json['finishedAt']),
      elapsedMilliseconds: serializer.fromJson<int>(
        json['elapsedMilliseconds'],
      ),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      incorrectCount: serializer.fromJson<int>(json['incorrectCount']),
      unansweredCount: serializer.fromJson<int>(json['unansweredCount']),
      scoreRatio: serializer.fromJson<double>(json['scoreRatio']),
      passed: serializer.fromJson<bool?>(json['passed']),
      presetName: serializer.fromJson<String?>(json['presetName']),
      requestedQuestionCount: serializer.fromJson<int>(
        json['requestedQuestionCount'],
      ),
      feedback: serializer.fromJson<String>(json['feedback']),
      searchText: serializer.fromJson<String?>(json['searchText']),
      correctPoints: serializer.fromJson<double>(json['correctPoints']),
      incorrectPoints: serializer.fromJson<double>(json['incorrectPoints']),
      unansweredPoints: serializer.fromJson<double>(json['unansweredPoints']),
      draw: serializer.fromJson<String>(json['draw']),
      termDefinitions: serializer.fromJson<String>(json['termDefinitions']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bankId': serializer.toJson<String>(bankId),
      'examId': serializer.toJson<String>(examId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime>(finishedAt),
      'elapsedMilliseconds': serializer.toJson<int>(elapsedMilliseconds),
      'correctCount': serializer.toJson<int>(correctCount),
      'incorrectCount': serializer.toJson<int>(incorrectCount),
      'unansweredCount': serializer.toJson<int>(unansweredCount),
      'scoreRatio': serializer.toJson<double>(scoreRatio),
      'passed': serializer.toJson<bool?>(passed),
      'presetName': serializer.toJson<String?>(presetName),
      'requestedQuestionCount': serializer.toJson<int>(requestedQuestionCount),
      'feedback': serializer.toJson<String>(feedback),
      'searchText': serializer.toJson<String?>(searchText),
      'correctPoints': serializer.toJson<double>(correctPoints),
      'incorrectPoints': serializer.toJson<double>(incorrectPoints),
      'unansweredPoints': serializer.toJson<double>(unansweredPoints),
      'draw': serializer.toJson<String>(draw),
      'termDefinitions': serializer.toJson<String>(termDefinitions),
    };
  }

  ExamResultRow copyWith({
    int? id,
    String? bankId,
    String? examId,
    DateTime? startedAt,
    DateTime? finishedAt,
    int? elapsedMilliseconds,
    int? correctCount,
    int? incorrectCount,
    int? unansweredCount,
    double? scoreRatio,
    Value<bool?> passed = const Value.absent(),
    Value<String?> presetName = const Value.absent(),
    int? requestedQuestionCount,
    String? feedback,
    Value<String?> searchText = const Value.absent(),
    double? correctPoints,
    double? incorrectPoints,
    double? unansweredPoints,
    String? draw,
    String? termDefinitions,
  }) => ExamResultRow(
    id: id ?? this.id,
    bankId: bankId ?? this.bankId,
    examId: examId ?? this.examId,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    elapsedMilliseconds: elapsedMilliseconds ?? this.elapsedMilliseconds,
    correctCount: correctCount ?? this.correctCount,
    incorrectCount: incorrectCount ?? this.incorrectCount,
    unansweredCount: unansweredCount ?? this.unansweredCount,
    scoreRatio: scoreRatio ?? this.scoreRatio,
    passed: passed.present ? passed.value : this.passed,
    presetName: presetName.present ? presetName.value : this.presetName,
    requestedQuestionCount:
        requestedQuestionCount ?? this.requestedQuestionCount,
    feedback: feedback ?? this.feedback,
    searchText: searchText.present ? searchText.value : this.searchText,
    correctPoints: correctPoints ?? this.correctPoints,
    incorrectPoints: incorrectPoints ?? this.incorrectPoints,
    unansweredPoints: unansweredPoints ?? this.unansweredPoints,
    draw: draw ?? this.draw,
    termDefinitions: termDefinitions ?? this.termDefinitions,
  );
  ExamResultRow copyWithCompanion(ExamResultRecordsCompanion data) {
    return ExamResultRow(
      id: data.id.present ? data.id.value : this.id,
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      examId: data.examId.present ? data.examId.value : this.examId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      elapsedMilliseconds: data.elapsedMilliseconds.present
          ? data.elapsedMilliseconds.value
          : this.elapsedMilliseconds,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      incorrectCount: data.incorrectCount.present
          ? data.incorrectCount.value
          : this.incorrectCount,
      unansweredCount: data.unansweredCount.present
          ? data.unansweredCount.value
          : this.unansweredCount,
      scoreRatio: data.scoreRatio.present
          ? data.scoreRatio.value
          : this.scoreRatio,
      passed: data.passed.present ? data.passed.value : this.passed,
      presetName: data.presetName.present
          ? data.presetName.value
          : this.presetName,
      requestedQuestionCount: data.requestedQuestionCount.present
          ? data.requestedQuestionCount.value
          : this.requestedQuestionCount,
      feedback: data.feedback.present ? data.feedback.value : this.feedback,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      correctPoints: data.correctPoints.present
          ? data.correctPoints.value
          : this.correctPoints,
      incorrectPoints: data.incorrectPoints.present
          ? data.incorrectPoints.value
          : this.incorrectPoints,
      unansweredPoints: data.unansweredPoints.present
          ? data.unansweredPoints.value
          : this.unansweredPoints,
      draw: data.draw.present ? data.draw.value : this.draw,
      termDefinitions: data.termDefinitions.present
          ? data.termDefinitions.value
          : this.termDefinitions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamResultRow(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('examId: $examId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('elapsedMilliseconds: $elapsedMilliseconds, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount, ')
          ..write('unansweredCount: $unansweredCount, ')
          ..write('scoreRatio: $scoreRatio, ')
          ..write('passed: $passed, ')
          ..write('presetName: $presetName, ')
          ..write('requestedQuestionCount: $requestedQuestionCount, ')
          ..write('feedback: $feedback, ')
          ..write('searchText: $searchText, ')
          ..write('correctPoints: $correctPoints, ')
          ..write('incorrectPoints: $incorrectPoints, ')
          ..write('unansweredPoints: $unansweredPoints, ')
          ..write('draw: $draw, ')
          ..write('termDefinitions: $termDefinitions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bankId,
    examId,
    startedAt,
    finishedAt,
    elapsedMilliseconds,
    correctCount,
    incorrectCount,
    unansweredCount,
    scoreRatio,
    passed,
    presetName,
    requestedQuestionCount,
    feedback,
    searchText,
    correctPoints,
    incorrectPoints,
    unansweredPoints,
    draw,
    termDefinitions,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamResultRow &&
          other.id == this.id &&
          other.bankId == this.bankId &&
          other.examId == this.examId &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.elapsedMilliseconds == this.elapsedMilliseconds &&
          other.correctCount == this.correctCount &&
          other.incorrectCount == this.incorrectCount &&
          other.unansweredCount == this.unansweredCount &&
          other.scoreRatio == this.scoreRatio &&
          other.passed == this.passed &&
          other.presetName == this.presetName &&
          other.requestedQuestionCount == this.requestedQuestionCount &&
          other.feedback == this.feedback &&
          other.searchText == this.searchText &&
          other.correctPoints == this.correctPoints &&
          other.incorrectPoints == this.incorrectPoints &&
          other.unansweredPoints == this.unansweredPoints &&
          other.draw == this.draw &&
          other.termDefinitions == this.termDefinitions);
}

class ExamResultRecordsCompanion extends UpdateCompanion<ExamResultRow> {
  final Value<int> id;
  final Value<String> bankId;
  final Value<String> examId;
  final Value<DateTime> startedAt;
  final Value<DateTime> finishedAt;
  final Value<int> elapsedMilliseconds;
  final Value<int> correctCount;
  final Value<int> incorrectCount;
  final Value<int> unansweredCount;
  final Value<double> scoreRatio;
  final Value<bool?> passed;
  final Value<String?> presetName;
  final Value<int> requestedQuestionCount;
  final Value<String> feedback;
  final Value<String?> searchText;
  final Value<double> correctPoints;
  final Value<double> incorrectPoints;
  final Value<double> unansweredPoints;
  final Value<String> draw;
  final Value<String> termDefinitions;
  const ExamResultRecordsCompanion({
    this.id = const Value.absent(),
    this.bankId = const Value.absent(),
    this.examId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.elapsedMilliseconds = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.incorrectCount = const Value.absent(),
    this.unansweredCount = const Value.absent(),
    this.scoreRatio = const Value.absent(),
    this.passed = const Value.absent(),
    this.presetName = const Value.absent(),
    this.requestedQuestionCount = const Value.absent(),
    this.feedback = const Value.absent(),
    this.searchText = const Value.absent(),
    this.correctPoints = const Value.absent(),
    this.incorrectPoints = const Value.absent(),
    this.unansweredPoints = const Value.absent(),
    this.draw = const Value.absent(),
    this.termDefinitions = const Value.absent(),
  });
  ExamResultRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String bankId,
    required String examId,
    required DateTime startedAt,
    required DateTime finishedAt,
    required int elapsedMilliseconds,
    required int correctCount,
    required int incorrectCount,
    required int unansweredCount,
    required double scoreRatio,
    this.passed = const Value.absent(),
    this.presetName = const Value.absent(),
    required int requestedQuestionCount,
    required String feedback,
    this.searchText = const Value.absent(),
    this.correctPoints = const Value.absent(),
    this.incorrectPoints = const Value.absent(),
    this.unansweredPoints = const Value.absent(),
    this.draw = const Value.absent(),
    this.termDefinitions = const Value.absent(),
  }) : bankId = Value(bankId),
       examId = Value(examId),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt),
       elapsedMilliseconds = Value(elapsedMilliseconds),
       correctCount = Value(correctCount),
       incorrectCount = Value(incorrectCount),
       unansweredCount = Value(unansweredCount),
       scoreRatio = Value(scoreRatio),
       requestedQuestionCount = Value(requestedQuestionCount),
       feedback = Value(feedback);
  static Insertable<ExamResultRow> custom({
    Expression<int>? id,
    Expression<String>? bankId,
    Expression<String>? examId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? elapsedMilliseconds,
    Expression<int>? correctCount,
    Expression<int>? incorrectCount,
    Expression<int>? unansweredCount,
    Expression<double>? scoreRatio,
    Expression<bool>? passed,
    Expression<String>? presetName,
    Expression<int>? requestedQuestionCount,
    Expression<String>? feedback,
    Expression<String>? searchText,
    Expression<double>? correctPoints,
    Expression<double>? incorrectPoints,
    Expression<double>? unansweredPoints,
    Expression<String>? draw,
    Expression<String>? termDefinitions,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bankId != null) 'bank_id': bankId,
      if (examId != null) 'exam_id': examId,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (elapsedMilliseconds != null)
        'elapsed_milliseconds': elapsedMilliseconds,
      if (correctCount != null) 'correct_count': correctCount,
      if (incorrectCount != null) 'incorrect_count': incorrectCount,
      if (unansweredCount != null) 'unanswered_count': unansweredCount,
      if (scoreRatio != null) 'score_ratio': scoreRatio,
      if (passed != null) 'passed': passed,
      if (presetName != null) 'preset_name': presetName,
      if (requestedQuestionCount != null)
        'requested_question_count': requestedQuestionCount,
      if (feedback != null) 'feedback': feedback,
      if (searchText != null) 'search_text': searchText,
      if (correctPoints != null) 'correct_points': correctPoints,
      if (incorrectPoints != null) 'incorrect_points': incorrectPoints,
      if (unansweredPoints != null) 'unanswered_points': unansweredPoints,
      if (draw != null) 'draw': draw,
      if (termDefinitions != null) 'term_definitions': termDefinitions,
    });
  }

  ExamResultRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? bankId,
    Value<String>? examId,
    Value<DateTime>? startedAt,
    Value<DateTime>? finishedAt,
    Value<int>? elapsedMilliseconds,
    Value<int>? correctCount,
    Value<int>? incorrectCount,
    Value<int>? unansweredCount,
    Value<double>? scoreRatio,
    Value<bool?>? passed,
    Value<String?>? presetName,
    Value<int>? requestedQuestionCount,
    Value<String>? feedback,
    Value<String?>? searchText,
    Value<double>? correctPoints,
    Value<double>? incorrectPoints,
    Value<double>? unansweredPoints,
    Value<String>? draw,
    Value<String>? termDefinitions,
  }) {
    return ExamResultRecordsCompanion(
      id: id ?? this.id,
      bankId: bankId ?? this.bankId,
      examId: examId ?? this.examId,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      elapsedMilliseconds: elapsedMilliseconds ?? this.elapsedMilliseconds,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
      unansweredCount: unansweredCount ?? this.unansweredCount,
      scoreRatio: scoreRatio ?? this.scoreRatio,
      passed: passed ?? this.passed,
      presetName: presetName ?? this.presetName,
      requestedQuestionCount:
          requestedQuestionCount ?? this.requestedQuestionCount,
      feedback: feedback ?? this.feedback,
      searchText: searchText ?? this.searchText,
      correctPoints: correctPoints ?? this.correctPoints,
      incorrectPoints: incorrectPoints ?? this.incorrectPoints,
      unansweredPoints: unansweredPoints ?? this.unansweredPoints,
      draw: draw ?? this.draw,
      termDefinitions: termDefinitions ?? this.termDefinitions,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (elapsedMilliseconds.present) {
      map['elapsed_milliseconds'] = Variable<int>(elapsedMilliseconds.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (incorrectCount.present) {
      map['incorrect_count'] = Variable<int>(incorrectCount.value);
    }
    if (unansweredCount.present) {
      map['unanswered_count'] = Variable<int>(unansweredCount.value);
    }
    if (scoreRatio.present) {
      map['score_ratio'] = Variable<double>(scoreRatio.value);
    }
    if (passed.present) {
      map['passed'] = Variable<bool>(passed.value);
    }
    if (presetName.present) {
      map['preset_name'] = Variable<String>(presetName.value);
    }
    if (requestedQuestionCount.present) {
      map['requested_question_count'] = Variable<int>(
        requestedQuestionCount.value,
      );
    }
    if (feedback.present) {
      map['feedback'] = Variable<String>(feedback.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (correctPoints.present) {
      map['correct_points'] = Variable<double>(correctPoints.value);
    }
    if (incorrectPoints.present) {
      map['incorrect_points'] = Variable<double>(incorrectPoints.value);
    }
    if (unansweredPoints.present) {
      map['unanswered_points'] = Variable<double>(unansweredPoints.value);
    }
    if (draw.present) {
      map['draw'] = Variable<String>(draw.value);
    }
    if (termDefinitions.present) {
      map['term_definitions'] = Variable<String>(termDefinitions.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamResultRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('examId: $examId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('elapsedMilliseconds: $elapsedMilliseconds, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount, ')
          ..write('unansweredCount: $unansweredCount, ')
          ..write('scoreRatio: $scoreRatio, ')
          ..write('passed: $passed, ')
          ..write('presetName: $presetName, ')
          ..write('requestedQuestionCount: $requestedQuestionCount, ')
          ..write('feedback: $feedback, ')
          ..write('searchText: $searchText, ')
          ..write('correctPoints: $correctPoints, ')
          ..write('incorrectPoints: $incorrectPoints, ')
          ..write('unansweredPoints: $unansweredPoints, ')
          ..write('draw: $draw, ')
          ..write('termDefinitions: $termDefinitions')
          ..write(')'))
        .toString();
  }
}

class $ExamResultQuestionRecordsTable extends ExamResultQuestionRecords
    with TableInfo<$ExamResultQuestionRecordsTable, ExamResultQuestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamResultQuestionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _examResultIdMeta = const VerificationMeta(
    'examResultId',
  );
  @override
  late final GeneratedColumn<int> examResultId = GeneratedColumn<int>(
    'exam_result_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCodeMeta = const VerificationMeta(
    'questionCode',
  );
  @override
  late final GeneratedColumn<String> questionCode = GeneratedColumn<String>(
    'question_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedOptionMeta = const VerificationMeta(
    'selectedOption',
  );
  @override
  late final GeneratedColumn<String> selectedOption = GeneratedColumn<String>(
    'selected_option',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctOptionMeta = const VerificationMeta(
    'correctOption',
  );
  @override
  late final GeneratedColumn<String> correctOption = GeneratedColumn<String>(
    'correct_option',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    examResultId,
    position,
    questionCode,
    section,
    selectedOption,
    correctOption,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_result_question_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamResultQuestionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_result_id')) {
      context.handle(
        _examResultIdMeta,
        examResultId.isAcceptableOrUnknown(
          data['exam_result_id']!,
          _examResultIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examResultIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('question_code')) {
      context.handle(
        _questionCodeMeta,
        questionCode.isAcceptableOrUnknown(
          data['question_code']!,
          _questionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCodeMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('selected_option')) {
      context.handle(
        _selectedOptionMeta,
        selectedOption.isAcceptableOrUnknown(
          data['selected_option']!,
          _selectedOptionMeta,
        ),
      );
    }
    if (data.containsKey('correct_option')) {
      context.handle(
        _correctOptionMeta,
        correctOption.isAcceptableOrUnknown(
          data['correct_option']!,
          _correctOptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctOptionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {examResultId, position};
  @override
  ExamResultQuestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamResultQuestionRow(
      examResultId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_result_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      questionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_code'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      selectedOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_option'],
      ),
      correctOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_option'],
      )!,
    );
  }

  @override
  $ExamResultQuestionRecordsTable createAlias(String alias) {
    return $ExamResultQuestionRecordsTable(attachedDatabase, alias);
  }
}

class ExamResultQuestionRow extends DataClass
    implements Insertable<ExamResultQuestionRow> {
  /// The [ExamResultRecords] id. Not declared with `references`: SQLite does
  /// not enforce it without `PRAGMA foreign_keys`, and the store deletes
  /// questions before their result.
  final int examResultId;
  final int position;
  final String questionCode;
  final String section;

  /// Null when the question was left unanswered.
  final String? selectedOption;
  final String correctOption;
  const ExamResultQuestionRow({
    required this.examResultId,
    required this.position,
    required this.questionCode,
    required this.section,
    this.selectedOption,
    required this.correctOption,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exam_result_id'] = Variable<int>(examResultId);
    map['position'] = Variable<int>(position);
    map['question_code'] = Variable<String>(questionCode);
    map['section'] = Variable<String>(section);
    if (!nullToAbsent || selectedOption != null) {
      map['selected_option'] = Variable<String>(selectedOption);
    }
    map['correct_option'] = Variable<String>(correctOption);
    return map;
  }

  ExamResultQuestionRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExamResultQuestionRecordsCompanion(
      examResultId: Value(examResultId),
      position: Value(position),
      questionCode: Value(questionCode),
      section: Value(section),
      selectedOption: selectedOption == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedOption),
      correctOption: Value(correctOption),
    );
  }

  factory ExamResultQuestionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamResultQuestionRow(
      examResultId: serializer.fromJson<int>(json['examResultId']),
      position: serializer.fromJson<int>(json['position']),
      questionCode: serializer.fromJson<String>(json['questionCode']),
      section: serializer.fromJson<String>(json['section']),
      selectedOption: serializer.fromJson<String?>(json['selectedOption']),
      correctOption: serializer.fromJson<String>(json['correctOption']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examResultId': serializer.toJson<int>(examResultId),
      'position': serializer.toJson<int>(position),
      'questionCode': serializer.toJson<String>(questionCode),
      'section': serializer.toJson<String>(section),
      'selectedOption': serializer.toJson<String?>(selectedOption),
      'correctOption': serializer.toJson<String>(correctOption),
    };
  }

  ExamResultQuestionRow copyWith({
    int? examResultId,
    int? position,
    String? questionCode,
    String? section,
    Value<String?> selectedOption = const Value.absent(),
    String? correctOption,
  }) => ExamResultQuestionRow(
    examResultId: examResultId ?? this.examResultId,
    position: position ?? this.position,
    questionCode: questionCode ?? this.questionCode,
    section: section ?? this.section,
    selectedOption: selectedOption.present
        ? selectedOption.value
        : this.selectedOption,
    correctOption: correctOption ?? this.correctOption,
  );
  ExamResultQuestionRow copyWithCompanion(
    ExamResultQuestionRecordsCompanion data,
  ) {
    return ExamResultQuestionRow(
      examResultId: data.examResultId.present
          ? data.examResultId.value
          : this.examResultId,
      position: data.position.present ? data.position.value : this.position,
      questionCode: data.questionCode.present
          ? data.questionCode.value
          : this.questionCode,
      section: data.section.present ? data.section.value : this.section,
      selectedOption: data.selectedOption.present
          ? data.selectedOption.value
          : this.selectedOption,
      correctOption: data.correctOption.present
          ? data.correctOption.value
          : this.correctOption,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamResultQuestionRow(')
          ..write('examResultId: $examResultId, ')
          ..write('position: $position, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('selectedOption: $selectedOption, ')
          ..write('correctOption: $correctOption')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    examResultId,
    position,
    questionCode,
    section,
    selectedOption,
    correctOption,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamResultQuestionRow &&
          other.examResultId == this.examResultId &&
          other.position == this.position &&
          other.questionCode == this.questionCode &&
          other.section == this.section &&
          other.selectedOption == this.selectedOption &&
          other.correctOption == this.correctOption);
}

class ExamResultQuestionRecordsCompanion
    extends UpdateCompanion<ExamResultQuestionRow> {
  final Value<int> examResultId;
  final Value<int> position;
  final Value<String> questionCode;
  final Value<String> section;
  final Value<String?> selectedOption;
  final Value<String> correctOption;
  final Value<int> rowid;
  const ExamResultQuestionRecordsCompanion({
    this.examResultId = const Value.absent(),
    this.position = const Value.absent(),
    this.questionCode = const Value.absent(),
    this.section = const Value.absent(),
    this.selectedOption = const Value.absent(),
    this.correctOption = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamResultQuestionRecordsCompanion.insert({
    required int examResultId,
    required int position,
    required String questionCode,
    required String section,
    this.selectedOption = const Value.absent(),
    required String correctOption,
    this.rowid = const Value.absent(),
  }) : examResultId = Value(examResultId),
       position = Value(position),
       questionCode = Value(questionCode),
       section = Value(section),
       correctOption = Value(correctOption);
  static Insertable<ExamResultQuestionRow> custom({
    Expression<int>? examResultId,
    Expression<int>? position,
    Expression<String>? questionCode,
    Expression<String>? section,
    Expression<String>? selectedOption,
    Expression<String>? correctOption,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (examResultId != null) 'exam_result_id': examResultId,
      if (position != null) 'position': position,
      if (questionCode != null) 'question_code': questionCode,
      if (section != null) 'section': section,
      if (selectedOption != null) 'selected_option': selectedOption,
      if (correctOption != null) 'correct_option': correctOption,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamResultQuestionRecordsCompanion copyWith({
    Value<int>? examResultId,
    Value<int>? position,
    Value<String>? questionCode,
    Value<String>? section,
    Value<String?>? selectedOption,
    Value<String>? correctOption,
    Value<int>? rowid,
  }) {
    return ExamResultQuestionRecordsCompanion(
      examResultId: examResultId ?? this.examResultId,
      position: position ?? this.position,
      questionCode: questionCode ?? this.questionCode,
      section: section ?? this.section,
      selectedOption: selectedOption ?? this.selectedOption,
      correctOption: correctOption ?? this.correctOption,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examResultId.present) {
      map['exam_result_id'] = Variable<int>(examResultId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (questionCode.present) {
      map['question_code'] = Variable<String>(questionCode.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (selectedOption.present) {
      map['selected_option'] = Variable<String>(selectedOption.value);
    }
    if (correctOption.present) {
      map['correct_option'] = Variable<String>(correctOption.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamResultQuestionRecordsCompanion(')
          ..write('examResultId: $examResultId, ')
          ..write('position: $position, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('selectedOption: $selectedOption, ')
          ..write('correctOption: $correctOption, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamPresetRecordsTable extends ExamPresetRecords
    with TableInfo<$ExamPresetRecordsTable, ExamPresetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamPresetRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  @override
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feedbackMeta = const VerificationMeta(
    'feedback',
  );
  @override
  late final GeneratedColumn<String> feedback = GeneratedColumn<String>(
    'feedback',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctPointsMeta = const VerificationMeta(
    'correctPoints',
  );
  @override
  late final GeneratedColumn<double> correctPoints = GeneratedColumn<double>(
    'correct_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _incorrectPointsMeta = const VerificationMeta(
    'incorrectPoints',
  );
  @override
  late final GeneratedColumn<double> incorrectPoints = GeneratedColumn<double>(
    'incorrect_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _unansweredPointsMeta = const VerificationMeta(
    'unansweredPoints',
  );
  @override
  late final GeneratedColumn<double> unansweredPoints = GeneratedColumn<double>(
    'unanswered_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _drawMeta = const VerificationMeta('draw');
  @override
  late final GeneratedColumn<String> draw = GeneratedColumn<String>(
    'draw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('balancedBySection'),
  );
  static const VerificationMeta _termDefinitionsMeta = const VerificationMeta(
    'termDefinitions',
  );
  @override
  late final GeneratedColumn<String> termDefinitions = GeneratedColumn<String>(
    'term_definitions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('available'),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bankId,
    id,
    name,
    questionCount,
    feedback,
    correctPoints,
    incorrectPoints,
    unansweredPoints,
    draw,
    termDefinitions,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_preset_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamPresetRow> instance, {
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
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('feedback')) {
      context.handle(
        _feedbackMeta,
        feedback.isAcceptableOrUnknown(data['feedback']!, _feedbackMeta),
      );
    } else if (isInserting) {
      context.missing(_feedbackMeta);
    }
    if (data.containsKey('correct_points')) {
      context.handle(
        _correctPointsMeta,
        correctPoints.isAcceptableOrUnknown(
          data['correct_points']!,
          _correctPointsMeta,
        ),
      );
    }
    if (data.containsKey('incorrect_points')) {
      context.handle(
        _incorrectPointsMeta,
        incorrectPoints.isAcceptableOrUnknown(
          data['incorrect_points']!,
          _incorrectPointsMeta,
        ),
      );
    }
    if (data.containsKey('unanswered_points')) {
      context.handle(
        _unansweredPointsMeta,
        unansweredPoints.isAcceptableOrUnknown(
          data['unanswered_points']!,
          _unansweredPointsMeta,
        ),
      );
    }
    if (data.containsKey('draw')) {
      context.handle(
        _drawMeta,
        draw.isAcceptableOrUnknown(data['draw']!, _drawMeta),
      );
    }
    if (data.containsKey('term_definitions')) {
      context.handle(
        _termDefinitionsMeta,
        termDefinitions.isAcceptableOrUnknown(
          data['term_definitions']!,
          _termDefinitionsMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bankId, id};
  @override
  ExamPresetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamPresetRow(
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      feedback: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feedback'],
      )!,
      correctPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}correct_points'],
      )!,
      incorrectPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}incorrect_points'],
      )!,
      unansweredPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unanswered_points'],
      )!,
      draw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draw'],
      )!,
      termDefinitions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_definitions'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ExamPresetRecordsTable createAlias(String alias) {
    return $ExamPresetRecordsTable(attachedDatabase, alias);
  }
}

class ExamPresetRow extends DataClass implements Insertable<ExamPresetRow> {
  final String bankId;

  /// Stored user data: built-in ids come from the bank, the user's own start
  /// with `custom-`.
  final String id;
  final String name;
  final int questionCount;

  /// `immediate` or `endOfExam`.
  final String feedback;
  final double correctPoints;
  final double incorrectPoints;
  final double unansweredPoints;
  final String draw;
  final String termDefinitions;

  /// Where the preset is shown: smaller first.
  final int position;
  const ExamPresetRow({
    required this.bankId,
    required this.id,
    required this.name,
    required this.questionCount,
    required this.feedback,
    required this.correctPoints,
    required this.incorrectPoints,
    required this.unansweredPoints,
    required this.draw,
    required this.termDefinitions,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bank_id'] = Variable<String>(bankId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['question_count'] = Variable<int>(questionCount);
    map['feedback'] = Variable<String>(feedback);
    map['correct_points'] = Variable<double>(correctPoints);
    map['incorrect_points'] = Variable<double>(incorrectPoints);
    map['unanswered_points'] = Variable<double>(unansweredPoints);
    map['draw'] = Variable<String>(draw);
    map['term_definitions'] = Variable<String>(termDefinitions);
    map['position'] = Variable<int>(position);
    return map;
  }

  ExamPresetRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExamPresetRecordsCompanion(
      bankId: Value(bankId),
      id: Value(id),
      name: Value(name),
      questionCount: Value(questionCount),
      feedback: Value(feedback),
      correctPoints: Value(correctPoints),
      incorrectPoints: Value(incorrectPoints),
      unansweredPoints: Value(unansweredPoints),
      draw: Value(draw),
      termDefinitions: Value(termDefinitions),
      position: Value(position),
    );
  }

  factory ExamPresetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamPresetRow(
      bankId: serializer.fromJson<String>(json['bankId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      feedback: serializer.fromJson<String>(json['feedback']),
      correctPoints: serializer.fromJson<double>(json['correctPoints']),
      incorrectPoints: serializer.fromJson<double>(json['incorrectPoints']),
      unansweredPoints: serializer.fromJson<double>(json['unansweredPoints']),
      draw: serializer.fromJson<String>(json['draw']),
      termDefinitions: serializer.fromJson<String>(json['termDefinitions']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bankId': serializer.toJson<String>(bankId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'questionCount': serializer.toJson<int>(questionCount),
      'feedback': serializer.toJson<String>(feedback),
      'correctPoints': serializer.toJson<double>(correctPoints),
      'incorrectPoints': serializer.toJson<double>(incorrectPoints),
      'unansweredPoints': serializer.toJson<double>(unansweredPoints),
      'draw': serializer.toJson<String>(draw),
      'termDefinitions': serializer.toJson<String>(termDefinitions),
      'position': serializer.toJson<int>(position),
    };
  }

  ExamPresetRow copyWith({
    String? bankId,
    String? id,
    String? name,
    int? questionCount,
    String? feedback,
    double? correctPoints,
    double? incorrectPoints,
    double? unansweredPoints,
    String? draw,
    String? termDefinitions,
    int? position,
  }) => ExamPresetRow(
    bankId: bankId ?? this.bankId,
    id: id ?? this.id,
    name: name ?? this.name,
    questionCount: questionCount ?? this.questionCount,
    feedback: feedback ?? this.feedback,
    correctPoints: correctPoints ?? this.correctPoints,
    incorrectPoints: incorrectPoints ?? this.incorrectPoints,
    unansweredPoints: unansweredPoints ?? this.unansweredPoints,
    draw: draw ?? this.draw,
    termDefinitions: termDefinitions ?? this.termDefinitions,
    position: position ?? this.position,
  );
  ExamPresetRow copyWithCompanion(ExamPresetRecordsCompanion data) {
    return ExamPresetRow(
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      feedback: data.feedback.present ? data.feedback.value : this.feedback,
      correctPoints: data.correctPoints.present
          ? data.correctPoints.value
          : this.correctPoints,
      incorrectPoints: data.incorrectPoints.present
          ? data.incorrectPoints.value
          : this.incorrectPoints,
      unansweredPoints: data.unansweredPoints.present
          ? data.unansweredPoints.value
          : this.unansweredPoints,
      draw: data.draw.present ? data.draw.value : this.draw,
      termDefinitions: data.termDefinitions.present
          ? data.termDefinitions.value
          : this.termDefinitions,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamPresetRow(')
          ..write('bankId: $bankId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('questionCount: $questionCount, ')
          ..write('feedback: $feedback, ')
          ..write('correctPoints: $correctPoints, ')
          ..write('incorrectPoints: $incorrectPoints, ')
          ..write('unansweredPoints: $unansweredPoints, ')
          ..write('draw: $draw, ')
          ..write('termDefinitions: $termDefinitions, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bankId,
    id,
    name,
    questionCount,
    feedback,
    correctPoints,
    incorrectPoints,
    unansweredPoints,
    draw,
    termDefinitions,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamPresetRow &&
          other.bankId == this.bankId &&
          other.id == this.id &&
          other.name == this.name &&
          other.questionCount == this.questionCount &&
          other.feedback == this.feedback &&
          other.correctPoints == this.correctPoints &&
          other.incorrectPoints == this.incorrectPoints &&
          other.unansweredPoints == this.unansweredPoints &&
          other.draw == this.draw &&
          other.termDefinitions == this.termDefinitions &&
          other.position == this.position);
}

class ExamPresetRecordsCompanion extends UpdateCompanion<ExamPresetRow> {
  final Value<String> bankId;
  final Value<String> id;
  final Value<String> name;
  final Value<int> questionCount;
  final Value<String> feedback;
  final Value<double> correctPoints;
  final Value<double> incorrectPoints;
  final Value<double> unansweredPoints;
  final Value<String> draw;
  final Value<String> termDefinitions;
  final Value<int> position;
  final Value<int> rowid;
  const ExamPresetRecordsCompanion({
    this.bankId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.feedback = const Value.absent(),
    this.correctPoints = const Value.absent(),
    this.incorrectPoints = const Value.absent(),
    this.unansweredPoints = const Value.absent(),
    this.draw = const Value.absent(),
    this.termDefinitions = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamPresetRecordsCompanion.insert({
    required String bankId,
    required String id,
    required String name,
    required int questionCount,
    required String feedback,
    this.correctPoints = const Value.absent(),
    this.incorrectPoints = const Value.absent(),
    this.unansweredPoints = const Value.absent(),
    this.draw = const Value.absent(),
    this.termDefinitions = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : bankId = Value(bankId),
       id = Value(id),
       name = Value(name),
       questionCount = Value(questionCount),
       feedback = Value(feedback),
       position = Value(position);
  static Insertable<ExamPresetRow> custom({
    Expression<String>? bankId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? questionCount,
    Expression<String>? feedback,
    Expression<double>? correctPoints,
    Expression<double>? incorrectPoints,
    Expression<double>? unansweredPoints,
    Expression<String>? draw,
    Expression<String>? termDefinitions,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bankId != null) 'bank_id': bankId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (questionCount != null) 'question_count': questionCount,
      if (feedback != null) 'feedback': feedback,
      if (correctPoints != null) 'correct_points': correctPoints,
      if (incorrectPoints != null) 'incorrect_points': incorrectPoints,
      if (unansweredPoints != null) 'unanswered_points': unansweredPoints,
      if (draw != null) 'draw': draw,
      if (termDefinitions != null) 'term_definitions': termDefinitions,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamPresetRecordsCompanion copyWith({
    Value<String>? bankId,
    Value<String>? id,
    Value<String>? name,
    Value<int>? questionCount,
    Value<String>? feedback,
    Value<double>? correctPoints,
    Value<double>? incorrectPoints,
    Value<double>? unansweredPoints,
    Value<String>? draw,
    Value<String>? termDefinitions,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ExamPresetRecordsCompanion(
      bankId: bankId ?? this.bankId,
      id: id ?? this.id,
      name: name ?? this.name,
      questionCount: questionCount ?? this.questionCount,
      feedback: feedback ?? this.feedback,
      correctPoints: correctPoints ?? this.correctPoints,
      incorrectPoints: incorrectPoints ?? this.incorrectPoints,
      unansweredPoints: unansweredPoints ?? this.unansweredPoints,
      draw: draw ?? this.draw,
      termDefinitions: termDefinitions ?? this.termDefinitions,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (feedback.present) {
      map['feedback'] = Variable<String>(feedback.value);
    }
    if (correctPoints.present) {
      map['correct_points'] = Variable<double>(correctPoints.value);
    }
    if (incorrectPoints.present) {
      map['incorrect_points'] = Variable<double>(incorrectPoints.value);
    }
    if (unansweredPoints.present) {
      map['unanswered_points'] = Variable<double>(unansweredPoints.value);
    }
    if (draw.present) {
      map['draw'] = Variable<String>(draw.value);
    }
    if (termDefinitions.present) {
      map['term_definitions'] = Variable<String>(termDefinitions.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamPresetRecordsCompanion(')
          ..write('bankId: $bankId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('questionCount: $questionCount, ')
          ..write('feedback: $feedback, ')
          ..write('correctPoints: $correctPoints, ')
          ..write('incorrectPoints: $incorrectPoints, ')
          ..write('unansweredPoints: $unansweredPoints, ')
          ..write('draw: $draw, ')
          ..write('termDefinitions: $termDefinitions, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamPresetStatesTable extends ExamPresetStates
    with TableInfo<$ExamPresetStatesTable, ExamPresetStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamPresetStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  @override
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedIdMeta = const VerificationMeta(
    'lastUsedId',
  );
  @override
  late final GeneratedColumn<String> lastUsedId = GeneratedColumn<String>(
    'last_used_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [bankId, lastUsedId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_preset_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamPresetStateRow> instance, {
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
    if (data.containsKey('last_used_id')) {
      context.handle(
        _lastUsedIdMeta,
        lastUsedId.isAcceptableOrUnknown(
          data['last_used_id']!,
          _lastUsedIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bankId};
  @override
  ExamPresetStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamPresetStateRow(
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      lastUsedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_used_id'],
      ),
    );
  }

  @override
  $ExamPresetStatesTable createAlias(String alias) {
    return $ExamPresetStatesTable(attachedDatabase, alias);
  }
}

class ExamPresetStateRow extends DataClass
    implements Insertable<ExamPresetStateRow> {
  final String bankId;

  /// The exam or preset of the last simulacro started, if any.
  final String? lastUsedId;
  const ExamPresetStateRow({required this.bankId, this.lastUsedId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bank_id'] = Variable<String>(bankId);
    if (!nullToAbsent || lastUsedId != null) {
      map['last_used_id'] = Variable<String>(lastUsedId);
    }
    return map;
  }

  ExamPresetStatesCompanion toCompanion(bool nullToAbsent) {
    return ExamPresetStatesCompanion(
      bankId: Value(bankId),
      lastUsedId: lastUsedId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedId),
    );
  }

  factory ExamPresetStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamPresetStateRow(
      bankId: serializer.fromJson<String>(json['bankId']),
      lastUsedId: serializer.fromJson<String?>(json['lastUsedId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bankId': serializer.toJson<String>(bankId),
      'lastUsedId': serializer.toJson<String?>(lastUsedId),
    };
  }

  ExamPresetStateRow copyWith({
    String? bankId,
    Value<String?> lastUsedId = const Value.absent(),
  }) => ExamPresetStateRow(
    bankId: bankId ?? this.bankId,
    lastUsedId: lastUsedId.present ? lastUsedId.value : this.lastUsedId,
  );
  ExamPresetStateRow copyWithCompanion(ExamPresetStatesCompanion data) {
    return ExamPresetStateRow(
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      lastUsedId: data.lastUsedId.present
          ? data.lastUsedId.value
          : this.lastUsedId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamPresetStateRow(')
          ..write('bankId: $bankId, ')
          ..write('lastUsedId: $lastUsedId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bankId, lastUsedId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamPresetStateRow &&
          other.bankId == this.bankId &&
          other.lastUsedId == this.lastUsedId);
}

class ExamPresetStatesCompanion extends UpdateCompanion<ExamPresetStateRow> {
  final Value<String> bankId;
  final Value<String?> lastUsedId;
  final Value<int> rowid;
  const ExamPresetStatesCompanion({
    this.bankId = const Value.absent(),
    this.lastUsedId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamPresetStatesCompanion.insert({
    required String bankId,
    this.lastUsedId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bankId = Value(bankId);
  static Insertable<ExamPresetStateRow> custom({
    Expression<String>? bankId,
    Expression<String>? lastUsedId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bankId != null) 'bank_id': bankId,
      if (lastUsedId != null) 'last_used_id': lastUsedId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamPresetStatesCompanion copyWith({
    Value<String>? bankId,
    Value<String?>? lastUsedId,
    Value<int>? rowid,
  }) {
    return ExamPresetStatesCompanion(
      bankId: bankId ?? this.bankId,
      lastUsedId: lastUsedId ?? this.lastUsedId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (lastUsedId.present) {
      map['last_used_id'] = Variable<String>(lastUsedId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamPresetStatesCompanion(')
          ..write('bankId: $bankId, ')
          ..write('lastUsedId: $lastUsedId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamAttemptRecordsTable extends ExamAttemptRecords
    with TableInfo<$ExamAttemptRecordsTable, ExamAttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamAttemptRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankIdMeta = const VerificationMeta('bankId');
  @override
  late final GeneratedColumn<String> bankId = GeneratedColumn<String>(
    'bank_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presetNameMeta = const VerificationMeta(
    'presetName',
  );
  @override
  late final GeneratedColumn<String> presetName = GeneratedColumn<String>(
    'preset_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requestedQuestionCountMeta =
      const VerificationMeta('requestedQuestionCount');
  @override
  late final GeneratedColumn<int> requestedQuestionCount = GeneratedColumn<int>(
    'requested_question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feedbackMeta = const VerificationMeta(
    'feedback',
  );
  @override
  late final GeneratedColumn<String> feedback = GeneratedColumn<String>(
    'feedback',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctPointsMeta = const VerificationMeta(
    'correctPoints',
  );
  @override
  late final GeneratedColumn<double> correctPoints = GeneratedColumn<double>(
    'correct_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _incorrectPointsMeta = const VerificationMeta(
    'incorrectPoints',
  );
  @override
  late final GeneratedColumn<double> incorrectPoints = GeneratedColumn<double>(
    'incorrect_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _unansweredPointsMeta = const VerificationMeta(
    'unansweredPoints',
  );
  @override
  late final GeneratedColumn<double> unansweredPoints = GeneratedColumn<double>(
    'unanswered_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _drawMeta = const VerificationMeta('draw');
  @override
  late final GeneratedColumn<String> draw = GeneratedColumn<String>(
    'draw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('balancedBySection'),
  );
  static const VerificationMeta _termDefinitionsMeta = const VerificationMeta(
    'termDefinitions',
  );
  @override
  late final GeneratedColumn<String> termDefinitions = GeneratedColumn<String>(
    'term_definitions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('available'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMillisecondsMeta =
      const VerificationMeta('elapsedMilliseconds');
  @override
  late final GeneratedColumn<int> elapsedMilliseconds = GeneratedColumn<int>(
    'elapsed_milliseconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentPositionMeta = const VerificationMeta(
    'currentPosition',
  );
  @override
  late final GeneratedColumn<int> currentPosition = GeneratedColumn<int>(
    'current_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bankId,
    examId,
    presetName,
    requestedQuestionCount,
    feedback,
    searchText,
    correctPoints,
    incorrectPoints,
    unansweredPoints,
    draw,
    termDefinitions,
    startedAt,
    updatedAt,
    elapsedMilliseconds,
    currentPosition,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_attempt_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamAttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank_id')) {
      context.handle(
        _bankIdMeta,
        bankId.isAcceptableOrUnknown(data['bank_id']!, _bankIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bankIdMeta);
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('preset_name')) {
      context.handle(
        _presetNameMeta,
        presetName.isAcceptableOrUnknown(data['preset_name']!, _presetNameMeta),
      );
    }
    if (data.containsKey('requested_question_count')) {
      context.handle(
        _requestedQuestionCountMeta,
        requestedQuestionCount.isAcceptableOrUnknown(
          data['requested_question_count']!,
          _requestedQuestionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedQuestionCountMeta);
    }
    if (data.containsKey('feedback')) {
      context.handle(
        _feedbackMeta,
        feedback.isAcceptableOrUnknown(data['feedback']!, _feedbackMeta),
      );
    } else if (isInserting) {
      context.missing(_feedbackMeta);
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    }
    if (data.containsKey('correct_points')) {
      context.handle(
        _correctPointsMeta,
        correctPoints.isAcceptableOrUnknown(
          data['correct_points']!,
          _correctPointsMeta,
        ),
      );
    }
    if (data.containsKey('incorrect_points')) {
      context.handle(
        _incorrectPointsMeta,
        incorrectPoints.isAcceptableOrUnknown(
          data['incorrect_points']!,
          _incorrectPointsMeta,
        ),
      );
    }
    if (data.containsKey('unanswered_points')) {
      context.handle(
        _unansweredPointsMeta,
        unansweredPoints.isAcceptableOrUnknown(
          data['unanswered_points']!,
          _unansweredPointsMeta,
        ),
      );
    }
    if (data.containsKey('draw')) {
      context.handle(
        _drawMeta,
        draw.isAcceptableOrUnknown(data['draw']!, _drawMeta),
      );
    }
    if (data.containsKey('term_definitions')) {
      context.handle(
        _termDefinitionsMeta,
        termDefinitions.isAcceptableOrUnknown(
          data['term_definitions']!,
          _termDefinitionsMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('elapsed_milliseconds')) {
      context.handle(
        _elapsedMillisecondsMeta,
        elapsedMilliseconds.isAcceptableOrUnknown(
          data['elapsed_milliseconds']!,
          _elapsedMillisecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elapsedMillisecondsMeta);
    }
    if (data.containsKey('current_position')) {
      context.handle(
        _currentPositionMeta,
        currentPosition.isAcceptableOrUnknown(
          data['current_position']!,
          _currentPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentPositionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamAttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamAttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_id'],
      )!,
      presetName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset_name'],
      ),
      requestedQuestionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}requested_question_count'],
      )!,
      feedback: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feedback'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      ),
      correctPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}correct_points'],
      )!,
      incorrectPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}incorrect_points'],
      )!,
      unansweredPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unanswered_points'],
      )!,
      draw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draw'],
      )!,
      termDefinitions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_definitions'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      elapsedMilliseconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_milliseconds'],
      )!,
      currentPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_position'],
      )!,
    );
  }

  @override
  $ExamAttemptRecordsTable createAlias(String alias) {
    return $ExamAttemptRecordsTable(attachedDatabase, alias);
  }
}

class ExamAttemptRow extends DataClass implements Insertable<ExamAttemptRow> {
  /// The session id that its answers carry as `examSessionId`, and its result
  /// will have.
  final int id;
  final String bankId;
  final String examId;
  final String? presetName;
  final int requestedQuestionCount;
  final String feedback;
  final String? searchText;
  final double correctPoints;
  final double incorrectPoints;
  final double unansweredPoints;
  final String draw;
  final String termDefinitions;
  final DateTime startedAt;
  final DateTime updatedAt;

  /// The time spent answering, without the time paused.
  final int elapsedMilliseconds;

  /// The position of the question shown when it was saved.
  final int currentPosition;
  const ExamAttemptRow({
    required this.id,
    required this.bankId,
    required this.examId,
    this.presetName,
    required this.requestedQuestionCount,
    required this.feedback,
    this.searchText,
    required this.correctPoints,
    required this.incorrectPoints,
    required this.unansweredPoints,
    required this.draw,
    required this.termDefinitions,
    required this.startedAt,
    required this.updatedAt,
    required this.elapsedMilliseconds,
    required this.currentPosition,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank_id'] = Variable<String>(bankId);
    map['exam_id'] = Variable<String>(examId);
    if (!nullToAbsent || presetName != null) {
      map['preset_name'] = Variable<String>(presetName);
    }
    map['requested_question_count'] = Variable<int>(requestedQuestionCount);
    map['feedback'] = Variable<String>(feedback);
    if (!nullToAbsent || searchText != null) {
      map['search_text'] = Variable<String>(searchText);
    }
    map['correct_points'] = Variable<double>(correctPoints);
    map['incorrect_points'] = Variable<double>(incorrectPoints);
    map['unanswered_points'] = Variable<double>(unansweredPoints);
    map['draw'] = Variable<String>(draw);
    map['term_definitions'] = Variable<String>(termDefinitions);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['elapsed_milliseconds'] = Variable<int>(elapsedMilliseconds);
    map['current_position'] = Variable<int>(currentPosition);
    return map;
  }

  ExamAttemptRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExamAttemptRecordsCompanion(
      id: Value(id),
      bankId: Value(bankId),
      examId: Value(examId),
      presetName: presetName == null && nullToAbsent
          ? const Value.absent()
          : Value(presetName),
      requestedQuestionCount: Value(requestedQuestionCount),
      feedback: Value(feedback),
      searchText: searchText == null && nullToAbsent
          ? const Value.absent()
          : Value(searchText),
      correctPoints: Value(correctPoints),
      incorrectPoints: Value(incorrectPoints),
      unansweredPoints: Value(unansweredPoints),
      draw: Value(draw),
      termDefinitions: Value(termDefinitions),
      startedAt: Value(startedAt),
      updatedAt: Value(updatedAt),
      elapsedMilliseconds: Value(elapsedMilliseconds),
      currentPosition: Value(currentPosition),
    );
  }

  factory ExamAttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamAttemptRow(
      id: serializer.fromJson<int>(json['id']),
      bankId: serializer.fromJson<String>(json['bankId']),
      examId: serializer.fromJson<String>(json['examId']),
      presetName: serializer.fromJson<String?>(json['presetName']),
      requestedQuestionCount: serializer.fromJson<int>(
        json['requestedQuestionCount'],
      ),
      feedback: serializer.fromJson<String>(json['feedback']),
      searchText: serializer.fromJson<String?>(json['searchText']),
      correctPoints: serializer.fromJson<double>(json['correctPoints']),
      incorrectPoints: serializer.fromJson<double>(json['incorrectPoints']),
      unansweredPoints: serializer.fromJson<double>(json['unansweredPoints']),
      draw: serializer.fromJson<String>(json['draw']),
      termDefinitions: serializer.fromJson<String>(json['termDefinitions']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      elapsedMilliseconds: serializer.fromJson<int>(
        json['elapsedMilliseconds'],
      ),
      currentPosition: serializer.fromJson<int>(json['currentPosition']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bankId': serializer.toJson<String>(bankId),
      'examId': serializer.toJson<String>(examId),
      'presetName': serializer.toJson<String?>(presetName),
      'requestedQuestionCount': serializer.toJson<int>(requestedQuestionCount),
      'feedback': serializer.toJson<String>(feedback),
      'searchText': serializer.toJson<String?>(searchText),
      'correctPoints': serializer.toJson<double>(correctPoints),
      'incorrectPoints': serializer.toJson<double>(incorrectPoints),
      'unansweredPoints': serializer.toJson<double>(unansweredPoints),
      'draw': serializer.toJson<String>(draw),
      'termDefinitions': serializer.toJson<String>(termDefinitions),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'elapsedMilliseconds': serializer.toJson<int>(elapsedMilliseconds),
      'currentPosition': serializer.toJson<int>(currentPosition),
    };
  }

  ExamAttemptRow copyWith({
    int? id,
    String? bankId,
    String? examId,
    Value<String?> presetName = const Value.absent(),
    int? requestedQuestionCount,
    String? feedback,
    Value<String?> searchText = const Value.absent(),
    double? correctPoints,
    double? incorrectPoints,
    double? unansweredPoints,
    String? draw,
    String? termDefinitions,
    DateTime? startedAt,
    DateTime? updatedAt,
    int? elapsedMilliseconds,
    int? currentPosition,
  }) => ExamAttemptRow(
    id: id ?? this.id,
    bankId: bankId ?? this.bankId,
    examId: examId ?? this.examId,
    presetName: presetName.present ? presetName.value : this.presetName,
    requestedQuestionCount:
        requestedQuestionCount ?? this.requestedQuestionCount,
    feedback: feedback ?? this.feedback,
    searchText: searchText.present ? searchText.value : this.searchText,
    correctPoints: correctPoints ?? this.correctPoints,
    incorrectPoints: incorrectPoints ?? this.incorrectPoints,
    unansweredPoints: unansweredPoints ?? this.unansweredPoints,
    draw: draw ?? this.draw,
    termDefinitions: termDefinitions ?? this.termDefinitions,
    startedAt: startedAt ?? this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    elapsedMilliseconds: elapsedMilliseconds ?? this.elapsedMilliseconds,
    currentPosition: currentPosition ?? this.currentPosition,
  );
  ExamAttemptRow copyWithCompanion(ExamAttemptRecordsCompanion data) {
    return ExamAttemptRow(
      id: data.id.present ? data.id.value : this.id,
      bankId: data.bankId.present ? data.bankId.value : this.bankId,
      examId: data.examId.present ? data.examId.value : this.examId,
      presetName: data.presetName.present
          ? data.presetName.value
          : this.presetName,
      requestedQuestionCount: data.requestedQuestionCount.present
          ? data.requestedQuestionCount.value
          : this.requestedQuestionCount,
      feedback: data.feedback.present ? data.feedback.value : this.feedback,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      correctPoints: data.correctPoints.present
          ? data.correctPoints.value
          : this.correctPoints,
      incorrectPoints: data.incorrectPoints.present
          ? data.incorrectPoints.value
          : this.incorrectPoints,
      unansweredPoints: data.unansweredPoints.present
          ? data.unansweredPoints.value
          : this.unansweredPoints,
      draw: data.draw.present ? data.draw.value : this.draw,
      termDefinitions: data.termDefinitions.present
          ? data.termDefinitions.value
          : this.termDefinitions,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      elapsedMilliseconds: data.elapsedMilliseconds.present
          ? data.elapsedMilliseconds.value
          : this.elapsedMilliseconds,
      currentPosition: data.currentPosition.present
          ? data.currentPosition.value
          : this.currentPosition,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamAttemptRow(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('examId: $examId, ')
          ..write('presetName: $presetName, ')
          ..write('requestedQuestionCount: $requestedQuestionCount, ')
          ..write('feedback: $feedback, ')
          ..write('searchText: $searchText, ')
          ..write('correctPoints: $correctPoints, ')
          ..write('incorrectPoints: $incorrectPoints, ')
          ..write('unansweredPoints: $unansweredPoints, ')
          ..write('draw: $draw, ')
          ..write('termDefinitions: $termDefinitions, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('elapsedMilliseconds: $elapsedMilliseconds, ')
          ..write('currentPosition: $currentPosition')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bankId,
    examId,
    presetName,
    requestedQuestionCount,
    feedback,
    searchText,
    correctPoints,
    incorrectPoints,
    unansweredPoints,
    draw,
    termDefinitions,
    startedAt,
    updatedAt,
    elapsedMilliseconds,
    currentPosition,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamAttemptRow &&
          other.id == this.id &&
          other.bankId == this.bankId &&
          other.examId == this.examId &&
          other.presetName == this.presetName &&
          other.requestedQuestionCount == this.requestedQuestionCount &&
          other.feedback == this.feedback &&
          other.searchText == this.searchText &&
          other.correctPoints == this.correctPoints &&
          other.incorrectPoints == this.incorrectPoints &&
          other.unansweredPoints == this.unansweredPoints &&
          other.draw == this.draw &&
          other.termDefinitions == this.termDefinitions &&
          other.startedAt == this.startedAt &&
          other.updatedAt == this.updatedAt &&
          other.elapsedMilliseconds == this.elapsedMilliseconds &&
          other.currentPosition == this.currentPosition);
}

class ExamAttemptRecordsCompanion extends UpdateCompanion<ExamAttemptRow> {
  final Value<int> id;
  final Value<String> bankId;
  final Value<String> examId;
  final Value<String?> presetName;
  final Value<int> requestedQuestionCount;
  final Value<String> feedback;
  final Value<String?> searchText;
  final Value<double> correctPoints;
  final Value<double> incorrectPoints;
  final Value<double> unansweredPoints;
  final Value<String> draw;
  final Value<String> termDefinitions;
  final Value<DateTime> startedAt;
  final Value<DateTime> updatedAt;
  final Value<int> elapsedMilliseconds;
  final Value<int> currentPosition;
  const ExamAttemptRecordsCompanion({
    this.id = const Value.absent(),
    this.bankId = const Value.absent(),
    this.examId = const Value.absent(),
    this.presetName = const Value.absent(),
    this.requestedQuestionCount = const Value.absent(),
    this.feedback = const Value.absent(),
    this.searchText = const Value.absent(),
    this.correctPoints = const Value.absent(),
    this.incorrectPoints = const Value.absent(),
    this.unansweredPoints = const Value.absent(),
    this.draw = const Value.absent(),
    this.termDefinitions = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.elapsedMilliseconds = const Value.absent(),
    this.currentPosition = const Value.absent(),
  });
  ExamAttemptRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String bankId,
    required String examId,
    this.presetName = const Value.absent(),
    required int requestedQuestionCount,
    required String feedback,
    this.searchText = const Value.absent(),
    this.correctPoints = const Value.absent(),
    this.incorrectPoints = const Value.absent(),
    this.unansweredPoints = const Value.absent(),
    this.draw = const Value.absent(),
    this.termDefinitions = const Value.absent(),
    required DateTime startedAt,
    required DateTime updatedAt,
    required int elapsedMilliseconds,
    required int currentPosition,
  }) : bankId = Value(bankId),
       examId = Value(examId),
       requestedQuestionCount = Value(requestedQuestionCount),
       feedback = Value(feedback),
       startedAt = Value(startedAt),
       updatedAt = Value(updatedAt),
       elapsedMilliseconds = Value(elapsedMilliseconds),
       currentPosition = Value(currentPosition);
  static Insertable<ExamAttemptRow> custom({
    Expression<int>? id,
    Expression<String>? bankId,
    Expression<String>? examId,
    Expression<String>? presetName,
    Expression<int>? requestedQuestionCount,
    Expression<String>? feedback,
    Expression<String>? searchText,
    Expression<double>? correctPoints,
    Expression<double>? incorrectPoints,
    Expression<double>? unansweredPoints,
    Expression<String>? draw,
    Expression<String>? termDefinitions,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? elapsedMilliseconds,
    Expression<int>? currentPosition,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bankId != null) 'bank_id': bankId,
      if (examId != null) 'exam_id': examId,
      if (presetName != null) 'preset_name': presetName,
      if (requestedQuestionCount != null)
        'requested_question_count': requestedQuestionCount,
      if (feedback != null) 'feedback': feedback,
      if (searchText != null) 'search_text': searchText,
      if (correctPoints != null) 'correct_points': correctPoints,
      if (incorrectPoints != null) 'incorrect_points': incorrectPoints,
      if (unansweredPoints != null) 'unanswered_points': unansweredPoints,
      if (draw != null) 'draw': draw,
      if (termDefinitions != null) 'term_definitions': termDefinitions,
      if (startedAt != null) 'started_at': startedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (elapsedMilliseconds != null)
        'elapsed_milliseconds': elapsedMilliseconds,
      if (currentPosition != null) 'current_position': currentPosition,
    });
  }

  ExamAttemptRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? bankId,
    Value<String>? examId,
    Value<String?>? presetName,
    Value<int>? requestedQuestionCount,
    Value<String>? feedback,
    Value<String?>? searchText,
    Value<double>? correctPoints,
    Value<double>? incorrectPoints,
    Value<double>? unansweredPoints,
    Value<String>? draw,
    Value<String>? termDefinitions,
    Value<DateTime>? startedAt,
    Value<DateTime>? updatedAt,
    Value<int>? elapsedMilliseconds,
    Value<int>? currentPosition,
  }) {
    return ExamAttemptRecordsCompanion(
      id: id ?? this.id,
      bankId: bankId ?? this.bankId,
      examId: examId ?? this.examId,
      presetName: presetName ?? this.presetName,
      requestedQuestionCount:
          requestedQuestionCount ?? this.requestedQuestionCount,
      feedback: feedback ?? this.feedback,
      searchText: searchText ?? this.searchText,
      correctPoints: correctPoints ?? this.correctPoints,
      incorrectPoints: incorrectPoints ?? this.incorrectPoints,
      unansweredPoints: unansweredPoints ?? this.unansweredPoints,
      draw: draw ?? this.draw,
      termDefinitions: termDefinitions ?? this.termDefinitions,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      elapsedMilliseconds: elapsedMilliseconds ?? this.elapsedMilliseconds,
      currentPosition: currentPosition ?? this.currentPosition,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bankId.present) {
      map['bank_id'] = Variable<String>(bankId.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (presetName.present) {
      map['preset_name'] = Variable<String>(presetName.value);
    }
    if (requestedQuestionCount.present) {
      map['requested_question_count'] = Variable<int>(
        requestedQuestionCount.value,
      );
    }
    if (feedback.present) {
      map['feedback'] = Variable<String>(feedback.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (correctPoints.present) {
      map['correct_points'] = Variable<double>(correctPoints.value);
    }
    if (incorrectPoints.present) {
      map['incorrect_points'] = Variable<double>(incorrectPoints.value);
    }
    if (unansweredPoints.present) {
      map['unanswered_points'] = Variable<double>(unansweredPoints.value);
    }
    if (draw.present) {
      map['draw'] = Variable<String>(draw.value);
    }
    if (termDefinitions.present) {
      map['term_definitions'] = Variable<String>(termDefinitions.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (elapsedMilliseconds.present) {
      map['elapsed_milliseconds'] = Variable<int>(elapsedMilliseconds.value);
    }
    if (currentPosition.present) {
      map['current_position'] = Variable<int>(currentPosition.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamAttemptRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bankId: $bankId, ')
          ..write('examId: $examId, ')
          ..write('presetName: $presetName, ')
          ..write('requestedQuestionCount: $requestedQuestionCount, ')
          ..write('feedback: $feedback, ')
          ..write('searchText: $searchText, ')
          ..write('correctPoints: $correctPoints, ')
          ..write('incorrectPoints: $incorrectPoints, ')
          ..write('unansweredPoints: $unansweredPoints, ')
          ..write('draw: $draw, ')
          ..write('termDefinitions: $termDefinitions, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('elapsedMilliseconds: $elapsedMilliseconds, ')
          ..write('currentPosition: $currentPosition')
          ..write(')'))
        .toString();
  }
}

class $ExamAttemptQuestionRecordsTable extends ExamAttemptQuestionRecords
    with TableInfo<$ExamAttemptQuestionRecordsTable, ExamAttemptQuestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamAttemptQuestionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _examAttemptIdMeta = const VerificationMeta(
    'examAttemptId',
  );
  @override
  late final GeneratedColumn<int> examAttemptId = GeneratedColumn<int>(
    'exam_attempt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCodeMeta = const VerificationMeta(
    'questionCode',
  );
  @override
  late final GeneratedColumn<String> questionCode = GeneratedColumn<String>(
    'question_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerOrderMeta = const VerificationMeta(
    'answerOrder',
  );
  @override
  late final GeneratedColumn<String> answerOrder = GeneratedColumn<String>(
    'answer_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedOptionMeta = const VerificationMeta(
    'selectedOption',
  );
  @override
  late final GeneratedColumn<String> selectedOption = GeneratedColumn<String>(
    'selected_option',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 1,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    examAttemptId,
    position,
    questionCode,
    section,
    answerOrder,
    selectedOption,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_attempt_question_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamAttemptQuestionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_attempt_id')) {
      context.handle(
        _examAttemptIdMeta,
        examAttemptId.isAcceptableOrUnknown(
          data['exam_attempt_id']!,
          _examAttemptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examAttemptIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('question_code')) {
      context.handle(
        _questionCodeMeta,
        questionCode.isAcceptableOrUnknown(
          data['question_code']!,
          _questionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCodeMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('answer_order')) {
      context.handle(
        _answerOrderMeta,
        answerOrder.isAcceptableOrUnknown(
          data['answer_order']!,
          _answerOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answerOrderMeta);
    }
    if (data.containsKey('selected_option')) {
      context.handle(
        _selectedOptionMeta,
        selectedOption.isAcceptableOrUnknown(
          data['selected_option']!,
          _selectedOptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {examAttemptId, position};
  @override
  ExamAttemptQuestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamAttemptQuestionRow(
      examAttemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_attempt_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      questionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_code'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      answerOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_order'],
      )!,
      selectedOption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_option'],
      ),
    );
  }

  @override
  $ExamAttemptQuestionRecordsTable createAlias(String alias) {
    return $ExamAttemptQuestionRecordsTable(attachedDatabase, alias);
  }
}

class ExamAttemptQuestionRow extends DataClass
    implements Insertable<ExamAttemptQuestionRow> {
  final int examAttemptId;
  final int position;
  final String questionCode;
  final String section;

  /// The options in the order they are shown, such as `CABD`.
  final String answerOrder;

  /// Null while the question is unanswered.
  final String? selectedOption;
  const ExamAttemptQuestionRow({
    required this.examAttemptId,
    required this.position,
    required this.questionCode,
    required this.section,
    required this.answerOrder,
    this.selectedOption,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exam_attempt_id'] = Variable<int>(examAttemptId);
    map['position'] = Variable<int>(position);
    map['question_code'] = Variable<String>(questionCode);
    map['section'] = Variable<String>(section);
    map['answer_order'] = Variable<String>(answerOrder);
    if (!nullToAbsent || selectedOption != null) {
      map['selected_option'] = Variable<String>(selectedOption);
    }
    return map;
  }

  ExamAttemptQuestionRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExamAttemptQuestionRecordsCompanion(
      examAttemptId: Value(examAttemptId),
      position: Value(position),
      questionCode: Value(questionCode),
      section: Value(section),
      answerOrder: Value(answerOrder),
      selectedOption: selectedOption == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedOption),
    );
  }

  factory ExamAttemptQuestionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamAttemptQuestionRow(
      examAttemptId: serializer.fromJson<int>(json['examAttemptId']),
      position: serializer.fromJson<int>(json['position']),
      questionCode: serializer.fromJson<String>(json['questionCode']),
      section: serializer.fromJson<String>(json['section']),
      answerOrder: serializer.fromJson<String>(json['answerOrder']),
      selectedOption: serializer.fromJson<String?>(json['selectedOption']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examAttemptId': serializer.toJson<int>(examAttemptId),
      'position': serializer.toJson<int>(position),
      'questionCode': serializer.toJson<String>(questionCode),
      'section': serializer.toJson<String>(section),
      'answerOrder': serializer.toJson<String>(answerOrder),
      'selectedOption': serializer.toJson<String?>(selectedOption),
    };
  }

  ExamAttemptQuestionRow copyWith({
    int? examAttemptId,
    int? position,
    String? questionCode,
    String? section,
    String? answerOrder,
    Value<String?> selectedOption = const Value.absent(),
  }) => ExamAttemptQuestionRow(
    examAttemptId: examAttemptId ?? this.examAttemptId,
    position: position ?? this.position,
    questionCode: questionCode ?? this.questionCode,
    section: section ?? this.section,
    answerOrder: answerOrder ?? this.answerOrder,
    selectedOption: selectedOption.present
        ? selectedOption.value
        : this.selectedOption,
  );
  ExamAttemptQuestionRow copyWithCompanion(
    ExamAttemptQuestionRecordsCompanion data,
  ) {
    return ExamAttemptQuestionRow(
      examAttemptId: data.examAttemptId.present
          ? data.examAttemptId.value
          : this.examAttemptId,
      position: data.position.present ? data.position.value : this.position,
      questionCode: data.questionCode.present
          ? data.questionCode.value
          : this.questionCode,
      section: data.section.present ? data.section.value : this.section,
      answerOrder: data.answerOrder.present
          ? data.answerOrder.value
          : this.answerOrder,
      selectedOption: data.selectedOption.present
          ? data.selectedOption.value
          : this.selectedOption,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamAttemptQuestionRow(')
          ..write('examAttemptId: $examAttemptId, ')
          ..write('position: $position, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('answerOrder: $answerOrder, ')
          ..write('selectedOption: $selectedOption')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    examAttemptId,
    position,
    questionCode,
    section,
    answerOrder,
    selectedOption,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamAttemptQuestionRow &&
          other.examAttemptId == this.examAttemptId &&
          other.position == this.position &&
          other.questionCode == this.questionCode &&
          other.section == this.section &&
          other.answerOrder == this.answerOrder &&
          other.selectedOption == this.selectedOption);
}

class ExamAttemptQuestionRecordsCompanion
    extends UpdateCompanion<ExamAttemptQuestionRow> {
  final Value<int> examAttemptId;
  final Value<int> position;
  final Value<String> questionCode;
  final Value<String> section;
  final Value<String> answerOrder;
  final Value<String?> selectedOption;
  final Value<int> rowid;
  const ExamAttemptQuestionRecordsCompanion({
    this.examAttemptId = const Value.absent(),
    this.position = const Value.absent(),
    this.questionCode = const Value.absent(),
    this.section = const Value.absent(),
    this.answerOrder = const Value.absent(),
    this.selectedOption = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamAttemptQuestionRecordsCompanion.insert({
    required int examAttemptId,
    required int position,
    required String questionCode,
    required String section,
    required String answerOrder,
    this.selectedOption = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : examAttemptId = Value(examAttemptId),
       position = Value(position),
       questionCode = Value(questionCode),
       section = Value(section),
       answerOrder = Value(answerOrder);
  static Insertable<ExamAttemptQuestionRow> custom({
    Expression<int>? examAttemptId,
    Expression<int>? position,
    Expression<String>? questionCode,
    Expression<String>? section,
    Expression<String>? answerOrder,
    Expression<String>? selectedOption,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (examAttemptId != null) 'exam_attempt_id': examAttemptId,
      if (position != null) 'position': position,
      if (questionCode != null) 'question_code': questionCode,
      if (section != null) 'section': section,
      if (answerOrder != null) 'answer_order': answerOrder,
      if (selectedOption != null) 'selected_option': selectedOption,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamAttemptQuestionRecordsCompanion copyWith({
    Value<int>? examAttemptId,
    Value<int>? position,
    Value<String>? questionCode,
    Value<String>? section,
    Value<String>? answerOrder,
    Value<String?>? selectedOption,
    Value<int>? rowid,
  }) {
    return ExamAttemptQuestionRecordsCompanion(
      examAttemptId: examAttemptId ?? this.examAttemptId,
      position: position ?? this.position,
      questionCode: questionCode ?? this.questionCode,
      section: section ?? this.section,
      answerOrder: answerOrder ?? this.answerOrder,
      selectedOption: selectedOption ?? this.selectedOption,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examAttemptId.present) {
      map['exam_attempt_id'] = Variable<int>(examAttemptId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (questionCode.present) {
      map['question_code'] = Variable<String>(questionCode.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (answerOrder.present) {
      map['answer_order'] = Variable<String>(answerOrder.value);
    }
    if (selectedOption.present) {
      map['selected_option'] = Variable<String>(selectedOption.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamAttemptQuestionRecordsCompanion(')
          ..write('examAttemptId: $examAttemptId, ')
          ..write('position: $position, ')
          ..write('questionCode: $questionCode, ')
          ..write('section: $section, ')
          ..write('answerOrder: $answerOrder, ')
          ..write('selectedOption: $selectedOption, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuizDatabase extends GeneratedDatabase {
  _$QuizDatabase(QueryExecutor e) : super(e);
  $QuizDatabaseManager get managers => $QuizDatabaseManager(this);
  late final $QuestionProgressRecordsTable questionProgressRecords =
      $QuestionProgressRecordsTable(this);
  late final $QuestionAttemptRecordsTable questionAttemptRecords =
      $QuestionAttemptRecordsTable(this);
  late final $ExamResultRecordsTable examResultRecords =
      $ExamResultRecordsTable(this);
  late final $ExamResultQuestionRecordsTable examResultQuestionRecords =
      $ExamResultQuestionRecordsTable(this);
  late final $ExamPresetRecordsTable examPresetRecords =
      $ExamPresetRecordsTable(this);
  late final $ExamPresetStatesTable examPresetStates = $ExamPresetStatesTable(
    this,
  );
  late final $ExamAttemptRecordsTable examAttemptRecords =
      $ExamAttemptRecordsTable(this);
  late final $ExamAttemptQuestionRecordsTable examAttemptQuestionRecords =
      $ExamAttemptQuestionRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    questionProgressRecords,
    questionAttemptRecords,
    examResultRecords,
    examResultQuestionRecords,
    examPresetRecords,
    examPresetStates,
    examAttemptRecords,
    examAttemptQuestionRecords,
  ];
}

typedef $$QuestionProgressRecordsTableCreateCompanionBuilder =
    QuestionProgressRecordsCompanion Function({
      required String bankId,
      required String questionCode,
      required String section,
      required String lastSelectedOption,
      required String correctOption,
      required bool lastAnswerWasCorrect,
      required int attempts,
      required int correctAttempts,
      required int incorrectAttempts,
      required DateTime firstAnsweredAt,
      required DateTime lastAnsweredAt,
      Value<int> rowid,
    });
typedef $$QuestionProgressRecordsTableUpdateCompanionBuilder =
    QuestionProgressRecordsCompanion Function({
      Value<String> bankId,
      Value<String> questionCode,
      Value<String> section,
      Value<String> lastSelectedOption,
      Value<String> correctOption,
      Value<bool> lastAnswerWasCorrect,
      Value<int> attempts,
      Value<int> correctAttempts,
      Value<int> incorrectAttempts,
      Value<DateTime> firstAnsweredAt,
      Value<DateTime> lastAnsweredAt,
      Value<int> rowid,
    });

class $$QuestionProgressRecordsTableFilterComposer
    extends Composer<_$QuizDatabase, $QuestionProgressRecordsTable> {
  $$QuestionProgressRecordsTableFilterComposer({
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

  ColumnFilters<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSelectedOption => $composableBuilder(
    column: $table.lastSelectedOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lastAnswerWasCorrect => $composableBuilder(
    column: $table.lastAnswerWasCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctAttempts => $composableBuilder(
    column: $table.correctAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectAttempts => $composableBuilder(
    column: $table.incorrectAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstAnsweredAt => $composableBuilder(
    column: $table.firstAnsweredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAnsweredAt => $composableBuilder(
    column: $table.lastAnsweredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionProgressRecordsTableOrderingComposer
    extends Composer<_$QuizDatabase, $QuestionProgressRecordsTable> {
  $$QuestionProgressRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSelectedOption => $composableBuilder(
    column: $table.lastSelectedOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lastAnswerWasCorrect => $composableBuilder(
    column: $table.lastAnswerWasCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctAttempts => $composableBuilder(
    column: $table.correctAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectAttempts => $composableBuilder(
    column: $table.incorrectAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstAnsweredAt => $composableBuilder(
    column: $table.firstAnsweredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAnsweredAt => $composableBuilder(
    column: $table.lastAnsweredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionProgressRecordsTableAnnotationComposer
    extends Composer<_$QuizDatabase, $QuestionProgressRecordsTable> {
  $$QuestionProgressRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get lastSelectedOption => $composableBuilder(
    column: $table.lastSelectedOption,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lastAnswerWasCorrect => $composableBuilder(
    column: $table.lastAnswerWasCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get correctAttempts => $composableBuilder(
    column: $table.correctAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectAttempts => $composableBuilder(
    column: $table.incorrectAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstAnsweredAt => $composableBuilder(
    column: $table.firstAnsweredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAnsweredAt => $composableBuilder(
    column: $table.lastAnsweredAt,
    builder: (column) => column,
  );
}

class $$QuestionProgressRecordsTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $QuestionProgressRecordsTable,
          QuestionProgressRecord,
          $$QuestionProgressRecordsTableFilterComposer,
          $$QuestionProgressRecordsTableOrderingComposer,
          $$QuestionProgressRecordsTableAnnotationComposer,
          $$QuestionProgressRecordsTableCreateCompanionBuilder,
          $$QuestionProgressRecordsTableUpdateCompanionBuilder,
          (
            QuestionProgressRecord,
            BaseReferences<
              _$QuizDatabase,
              $QuestionProgressRecordsTable,
              QuestionProgressRecord
            >,
          ),
          QuestionProgressRecord,
          PrefetchHooks Function()
        > {
  $$QuestionProgressRecordsTableTableManager(
    _$QuizDatabase db,
    $QuestionProgressRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionProgressRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$QuestionProgressRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$QuestionProgressRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bankId = const Value.absent(),
                Value<String> questionCode = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<String> lastSelectedOption = const Value.absent(),
                Value<String> correctOption = const Value.absent(),
                Value<bool> lastAnswerWasCorrect = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> correctAttempts = const Value.absent(),
                Value<int> incorrectAttempts = const Value.absent(),
                Value<DateTime> firstAnsweredAt = const Value.absent(),
                Value<DateTime> lastAnsweredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionProgressRecordsCompanion(
                bankId: bankId,
                questionCode: questionCode,
                section: section,
                lastSelectedOption: lastSelectedOption,
                correctOption: correctOption,
                lastAnswerWasCorrect: lastAnswerWasCorrect,
                attempts: attempts,
                correctAttempts: correctAttempts,
                incorrectAttempts: incorrectAttempts,
                firstAnsweredAt: firstAnsweredAt,
                lastAnsweredAt: lastAnsweredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankId,
                required String questionCode,
                required String section,
                required String lastSelectedOption,
                required String correctOption,
                required bool lastAnswerWasCorrect,
                required int attempts,
                required int correctAttempts,
                required int incorrectAttempts,
                required DateTime firstAnsweredAt,
                required DateTime lastAnsweredAt,
                Value<int> rowid = const Value.absent(),
              }) => QuestionProgressRecordsCompanion.insert(
                bankId: bankId,
                questionCode: questionCode,
                section: section,
                lastSelectedOption: lastSelectedOption,
                correctOption: correctOption,
                lastAnswerWasCorrect: lastAnswerWasCorrect,
                attempts: attempts,
                correctAttempts: correctAttempts,
                incorrectAttempts: incorrectAttempts,
                firstAnsweredAt: firstAnsweredAt,
                lastAnsweredAt: lastAnsweredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $QuestionProgressRecordsTable,
                    QuestionProgressRecord
                  >(table),
                  BaseReferences<
                    _$QuizDatabase,
                    $QuestionProgressRecordsTable,
                    QuestionProgressRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionProgressRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $QuestionProgressRecordsTable,
      QuestionProgressRecord,
      $$QuestionProgressRecordsTableFilterComposer,
      $$QuestionProgressRecordsTableOrderingComposer,
      $$QuestionProgressRecordsTableAnnotationComposer,
      $$QuestionProgressRecordsTableCreateCompanionBuilder,
      $$QuestionProgressRecordsTableUpdateCompanionBuilder,
      (
        QuestionProgressRecord,
        BaseReferences<
          _$QuizDatabase,
          $QuestionProgressRecordsTable,
          QuestionProgressRecord
        >,
      ),
      QuestionProgressRecord,
      PrefetchHooks Function()
    >;
typedef $$QuestionAttemptRecordsTableCreateCompanionBuilder =
    QuestionAttemptRecordsCompanion Function({
      Value<int> id,
      required String bankId,
      required String questionCode,
      required String section,
      required String selectedOption,
      required String correctOption,
      required bool isCorrect,
      required DateTime answeredAt,
      Value<int?> examSessionId,
    });
typedef $$QuestionAttemptRecordsTableUpdateCompanionBuilder =
    QuestionAttemptRecordsCompanion Function({
      Value<int> id,
      Value<String> bankId,
      Value<String> questionCode,
      Value<String> section,
      Value<String> selectedOption,
      Value<String> correctOption,
      Value<bool> isCorrect,
      Value<DateTime> answeredAt,
      Value<int?> examSessionId,
    });

class $$QuestionAttemptRecordsTableFilterComposer
    extends Composer<_$QuizDatabase, $QuestionAttemptRecordsTable> {
  $$QuestionAttemptRecordsTableFilterComposer({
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

  ColumnFilters<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get examSessionId => $composableBuilder(
    column: $table.examSessionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionAttemptRecordsTableOrderingComposer
    extends Composer<_$QuizDatabase, $QuestionAttemptRecordsTable> {
  $$QuestionAttemptRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get examSessionId => $composableBuilder(
    column: $table.examSessionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionAttemptRecordsTableAnnotationComposer
    extends Composer<_$QuizDatabase, $QuestionAttemptRecordsTable> {
  $$QuestionAttemptRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get examSessionId => $composableBuilder(
    column: $table.examSessionId,
    builder: (column) => column,
  );
}

class $$QuestionAttemptRecordsTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $QuestionAttemptRecordsTable,
          QuestionAttemptRecord,
          $$QuestionAttemptRecordsTableFilterComposer,
          $$QuestionAttemptRecordsTableOrderingComposer,
          $$QuestionAttemptRecordsTableAnnotationComposer,
          $$QuestionAttemptRecordsTableCreateCompanionBuilder,
          $$QuestionAttemptRecordsTableUpdateCompanionBuilder,
          (
            QuestionAttemptRecord,
            BaseReferences<
              _$QuizDatabase,
              $QuestionAttemptRecordsTable,
              QuestionAttemptRecord
            >,
          ),
          QuestionAttemptRecord,
          PrefetchHooks Function()
        > {
  $$QuestionAttemptRecordsTableTableManager(
    _$QuizDatabase db,
    $QuestionAttemptRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionAttemptRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$QuestionAttemptRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$QuestionAttemptRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bankId = const Value.absent(),
                Value<String> questionCode = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<String> selectedOption = const Value.absent(),
                Value<String> correctOption = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
                Value<int?> examSessionId = const Value.absent(),
              }) => QuestionAttemptRecordsCompanion(
                id: id,
                bankId: bankId,
                questionCode: questionCode,
                section: section,
                selectedOption: selectedOption,
                correctOption: correctOption,
                isCorrect: isCorrect,
                answeredAt: answeredAt,
                examSessionId: examSessionId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bankId,
                required String questionCode,
                required String section,
                required String selectedOption,
                required String correctOption,
                required bool isCorrect,
                required DateTime answeredAt,
                Value<int?> examSessionId = const Value.absent(),
              }) => QuestionAttemptRecordsCompanion.insert(
                id: id,
                bankId: bankId,
                questionCode: questionCode,
                section: section,
                selectedOption: selectedOption,
                correctOption: correctOption,
                isCorrect: isCorrect,
                answeredAt: answeredAt,
                examSessionId: examSessionId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $QuestionAttemptRecordsTable,
                    QuestionAttemptRecord
                  >(table),
                  BaseReferences<
                    _$QuizDatabase,
                    $QuestionAttemptRecordsTable,
                    QuestionAttemptRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionAttemptRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $QuestionAttemptRecordsTable,
      QuestionAttemptRecord,
      $$QuestionAttemptRecordsTableFilterComposer,
      $$QuestionAttemptRecordsTableOrderingComposer,
      $$QuestionAttemptRecordsTableAnnotationComposer,
      $$QuestionAttemptRecordsTableCreateCompanionBuilder,
      $$QuestionAttemptRecordsTableUpdateCompanionBuilder,
      (
        QuestionAttemptRecord,
        BaseReferences<
          _$QuizDatabase,
          $QuestionAttemptRecordsTable,
          QuestionAttemptRecord
        >,
      ),
      QuestionAttemptRecord,
      PrefetchHooks Function()
    >;
typedef $$ExamResultRecordsTableCreateCompanionBuilder =
    ExamResultRecordsCompanion Function({
      Value<int> id,
      required String bankId,
      required String examId,
      required DateTime startedAt,
      required DateTime finishedAt,
      required int elapsedMilliseconds,
      required int correctCount,
      required int incorrectCount,
      required int unansweredCount,
      required double scoreRatio,
      Value<bool?> passed,
      Value<String?> presetName,
      required int requestedQuestionCount,
      required String feedback,
      Value<String?> searchText,
      Value<double> correctPoints,
      Value<double> incorrectPoints,
      Value<double> unansweredPoints,
      Value<String> draw,
      Value<String> termDefinitions,
    });
typedef $$ExamResultRecordsTableUpdateCompanionBuilder =
    ExamResultRecordsCompanion Function({
      Value<int> id,
      Value<String> bankId,
      Value<String> examId,
      Value<DateTime> startedAt,
      Value<DateTime> finishedAt,
      Value<int> elapsedMilliseconds,
      Value<int> correctCount,
      Value<int> incorrectCount,
      Value<int> unansweredCount,
      Value<double> scoreRatio,
      Value<bool?> passed,
      Value<String?> presetName,
      Value<int> requestedQuestionCount,
      Value<String> feedback,
      Value<String?> searchText,
      Value<double> correctPoints,
      Value<double> incorrectPoints,
      Value<double> unansweredPoints,
      Value<String> draw,
      Value<String> termDefinitions,
    });

class $$ExamResultRecordsTableFilterComposer
    extends Composer<_$QuizDatabase, $ExamResultRecordsTable> {
  $$ExamResultRecordsTableFilterComposer({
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

  ColumnFilters<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examId => $composableBuilder(
    column: $table.examId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMilliseconds => $composableBuilder(
    column: $table.elapsedMilliseconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unansweredCount => $composableBuilder(
    column: $table.unansweredCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scoreRatio => $composableBuilder(
    column: $table.scoreRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presetName => $composableBuilder(
    column: $table.presetName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requestedQuestionCount => $composableBuilder(
    column: $table.requestedQuestionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draw => $composableBuilder(
    column: $table.draw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamResultRecordsTableOrderingComposer
    extends Composer<_$QuizDatabase, $ExamResultRecordsTable> {
  $$ExamResultRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examId => $composableBuilder(
    column: $table.examId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMilliseconds => $composableBuilder(
    column: $table.elapsedMilliseconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unansweredCount => $composableBuilder(
    column: $table.unansweredCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scoreRatio => $composableBuilder(
    column: $table.scoreRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presetName => $composableBuilder(
    column: $table.presetName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requestedQuestionCount => $composableBuilder(
    column: $table.requestedQuestionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draw => $composableBuilder(
    column: $table.draw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamResultRecordsTableAnnotationComposer
    extends Composer<_$QuizDatabase, $ExamResultRecordsTable> {
  $$ExamResultRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get examId =>
      $composableBuilder(column: $table.examId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedMilliseconds => $composableBuilder(
    column: $table.elapsedMilliseconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unansweredCount => $composableBuilder(
    column: $table.unansweredCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scoreRatio => $composableBuilder(
    column: $table.scoreRatio,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get passed =>
      $composableBuilder(column: $table.passed, builder: (column) => column);

  GeneratedColumn<String> get presetName => $composableBuilder(
    column: $table.presetName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get requestedQuestionCount => $composableBuilder(
    column: $table.requestedQuestionCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feedback =>
      $composableBuilder(column: $table.feedback, builder: (column) => column);

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => column,
  );

  GeneratedColumn<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => column,
  );

  GeneratedColumn<String> get draw =>
      $composableBuilder(column: $table.draw, builder: (column) => column);

  GeneratedColumn<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => column,
  );
}

class $$ExamResultRecordsTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $ExamResultRecordsTable,
          ExamResultRow,
          $$ExamResultRecordsTableFilterComposer,
          $$ExamResultRecordsTableOrderingComposer,
          $$ExamResultRecordsTableAnnotationComposer,
          $$ExamResultRecordsTableCreateCompanionBuilder,
          $$ExamResultRecordsTableUpdateCompanionBuilder,
          (
            ExamResultRow,
            BaseReferences<
              _$QuizDatabase,
              $ExamResultRecordsTable,
              ExamResultRow
            >,
          ),
          ExamResultRow,
          PrefetchHooks Function()
        > {
  $$ExamResultRecordsTableTableManager(
    _$QuizDatabase db,
    $ExamResultRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamResultRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamResultRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamResultRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bankId = const Value.absent(),
                Value<String> examId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> finishedAt = const Value.absent(),
                Value<int> elapsedMilliseconds = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> incorrectCount = const Value.absent(),
                Value<int> unansweredCount = const Value.absent(),
                Value<double> scoreRatio = const Value.absent(),
                Value<bool?> passed = const Value.absent(),
                Value<String?> presetName = const Value.absent(),
                Value<int> requestedQuestionCount = const Value.absent(),
                Value<String> feedback = const Value.absent(),
                Value<String?> searchText = const Value.absent(),
                Value<double> correctPoints = const Value.absent(),
                Value<double> incorrectPoints = const Value.absent(),
                Value<double> unansweredPoints = const Value.absent(),
                Value<String> draw = const Value.absent(),
                Value<String> termDefinitions = const Value.absent(),
              }) => ExamResultRecordsCompanion(
                id: id,
                bankId: bankId,
                examId: examId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                elapsedMilliseconds: elapsedMilliseconds,
                correctCount: correctCount,
                incorrectCount: incorrectCount,
                unansweredCount: unansweredCount,
                scoreRatio: scoreRatio,
                passed: passed,
                presetName: presetName,
                requestedQuestionCount: requestedQuestionCount,
                feedback: feedback,
                searchText: searchText,
                correctPoints: correctPoints,
                incorrectPoints: incorrectPoints,
                unansweredPoints: unansweredPoints,
                draw: draw,
                termDefinitions: termDefinitions,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bankId,
                required String examId,
                required DateTime startedAt,
                required DateTime finishedAt,
                required int elapsedMilliseconds,
                required int correctCount,
                required int incorrectCount,
                required int unansweredCount,
                required double scoreRatio,
                Value<bool?> passed = const Value.absent(),
                Value<String?> presetName = const Value.absent(),
                required int requestedQuestionCount,
                required String feedback,
                Value<String?> searchText = const Value.absent(),
                Value<double> correctPoints = const Value.absent(),
                Value<double> incorrectPoints = const Value.absent(),
                Value<double> unansweredPoints = const Value.absent(),
                Value<String> draw = const Value.absent(),
                Value<String> termDefinitions = const Value.absent(),
              }) => ExamResultRecordsCompanion.insert(
                id: id,
                bankId: bankId,
                examId: examId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                elapsedMilliseconds: elapsedMilliseconds,
                correctCount: correctCount,
                incorrectCount: incorrectCount,
                unansweredCount: unansweredCount,
                scoreRatio: scoreRatio,
                passed: passed,
                presetName: presetName,
                requestedQuestionCount: requestedQuestionCount,
                feedback: feedback,
                searchText: searchText,
                correctPoints: correctPoints,
                incorrectPoints: incorrectPoints,
                unansweredPoints: unansweredPoints,
                draw: draw,
                termDefinitions: termDefinitions,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamResultRecordsTable, ExamResultRow>(table),
                  BaseReferences<
                    _$QuizDatabase,
                    $ExamResultRecordsTable,
                    ExamResultRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamResultRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $ExamResultRecordsTable,
      ExamResultRow,
      $$ExamResultRecordsTableFilterComposer,
      $$ExamResultRecordsTableOrderingComposer,
      $$ExamResultRecordsTableAnnotationComposer,
      $$ExamResultRecordsTableCreateCompanionBuilder,
      $$ExamResultRecordsTableUpdateCompanionBuilder,
      (
        ExamResultRow,
        BaseReferences<_$QuizDatabase, $ExamResultRecordsTable, ExamResultRow>,
      ),
      ExamResultRow,
      PrefetchHooks Function()
    >;
typedef $$ExamResultQuestionRecordsTableCreateCompanionBuilder =
    ExamResultQuestionRecordsCompanion Function({
      required int examResultId,
      required int position,
      required String questionCode,
      required String section,
      Value<String?> selectedOption,
      required String correctOption,
      Value<int> rowid,
    });
typedef $$ExamResultQuestionRecordsTableUpdateCompanionBuilder =
    ExamResultQuestionRecordsCompanion Function({
      Value<int> examResultId,
      Value<int> position,
      Value<String> questionCode,
      Value<String> section,
      Value<String?> selectedOption,
      Value<String> correctOption,
      Value<int> rowid,
    });

class $$ExamResultQuestionRecordsTableFilterComposer
    extends Composer<_$QuizDatabase, $ExamResultQuestionRecordsTable> {
  $$ExamResultQuestionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get examResultId => $composableBuilder(
    column: $table.examResultId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamResultQuestionRecordsTableOrderingComposer
    extends Composer<_$QuizDatabase, $ExamResultQuestionRecordsTable> {
  $$ExamResultQuestionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get examResultId => $composableBuilder(
    column: $table.examResultId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamResultQuestionRecordsTableAnnotationComposer
    extends Composer<_$QuizDatabase, $ExamResultQuestionRecordsTable> {
  $$ExamResultQuestionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get examResultId => $composableBuilder(
    column: $table.examResultId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctOption => $composableBuilder(
    column: $table.correctOption,
    builder: (column) => column,
  );
}

class $$ExamResultQuestionRecordsTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $ExamResultQuestionRecordsTable,
          ExamResultQuestionRow,
          $$ExamResultQuestionRecordsTableFilterComposer,
          $$ExamResultQuestionRecordsTableOrderingComposer,
          $$ExamResultQuestionRecordsTableAnnotationComposer,
          $$ExamResultQuestionRecordsTableCreateCompanionBuilder,
          $$ExamResultQuestionRecordsTableUpdateCompanionBuilder,
          (
            ExamResultQuestionRow,
            BaseReferences<
              _$QuizDatabase,
              $ExamResultQuestionRecordsTable,
              ExamResultQuestionRow
            >,
          ),
          ExamResultQuestionRow,
          PrefetchHooks Function()
        > {
  $$ExamResultQuestionRecordsTableTableManager(
    _$QuizDatabase db,
    $ExamResultQuestionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamResultQuestionRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExamResultQuestionRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExamResultQuestionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> examResultId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> questionCode = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<String?> selectedOption = const Value.absent(),
                Value<String> correctOption = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamResultQuestionRecordsCompanion(
                examResultId: examResultId,
                position: position,
                questionCode: questionCode,
                section: section,
                selectedOption: selectedOption,
                correctOption: correctOption,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int examResultId,
                required int position,
                required String questionCode,
                required String section,
                Value<String?> selectedOption = const Value.absent(),
                required String correctOption,
                Value<int> rowid = const Value.absent(),
              }) => ExamResultQuestionRecordsCompanion.insert(
                examResultId: examResultId,
                position: position,
                questionCode: questionCode,
                section: section,
                selectedOption: selectedOption,
                correctOption: correctOption,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ExamResultQuestionRecordsTable,
                    ExamResultQuestionRow
                  >(table),
                  BaseReferences<
                    _$QuizDatabase,
                    $ExamResultQuestionRecordsTable,
                    ExamResultQuestionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamResultQuestionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $ExamResultQuestionRecordsTable,
      ExamResultQuestionRow,
      $$ExamResultQuestionRecordsTableFilterComposer,
      $$ExamResultQuestionRecordsTableOrderingComposer,
      $$ExamResultQuestionRecordsTableAnnotationComposer,
      $$ExamResultQuestionRecordsTableCreateCompanionBuilder,
      $$ExamResultQuestionRecordsTableUpdateCompanionBuilder,
      (
        ExamResultQuestionRow,
        BaseReferences<
          _$QuizDatabase,
          $ExamResultQuestionRecordsTable,
          ExamResultQuestionRow
        >,
      ),
      ExamResultQuestionRow,
      PrefetchHooks Function()
    >;
typedef $$ExamPresetRecordsTableCreateCompanionBuilder =
    ExamPresetRecordsCompanion Function({
      required String bankId,
      required String id,
      required String name,
      required int questionCount,
      required String feedback,
      Value<double> correctPoints,
      Value<double> incorrectPoints,
      Value<double> unansweredPoints,
      Value<String> draw,
      Value<String> termDefinitions,
      required int position,
      Value<int> rowid,
    });
typedef $$ExamPresetRecordsTableUpdateCompanionBuilder =
    ExamPresetRecordsCompanion Function({
      Value<String> bankId,
      Value<String> id,
      Value<String> name,
      Value<int> questionCount,
      Value<String> feedback,
      Value<double> correctPoints,
      Value<double> incorrectPoints,
      Value<double> unansweredPoints,
      Value<String> draw,
      Value<String> termDefinitions,
      Value<int> position,
      Value<int> rowid,
    });

class $$ExamPresetRecordsTableFilterComposer
    extends Composer<_$QuizDatabase, $ExamPresetRecordsTable> {
  $$ExamPresetRecordsTableFilterComposer({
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

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draw => $composableBuilder(
    column: $table.draw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamPresetRecordsTableOrderingComposer
    extends Composer<_$QuizDatabase, $ExamPresetRecordsTable> {
  $$ExamPresetRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draw => $composableBuilder(
    column: $table.draw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamPresetRecordsTableAnnotationComposer
    extends Composer<_$QuizDatabase, $ExamPresetRecordsTable> {
  $$ExamPresetRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feedback =>
      $composableBuilder(column: $table.feedback, builder: (column) => column);

  GeneratedColumn<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => column,
  );

  GeneratedColumn<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => column,
  );

  GeneratedColumn<String> get draw =>
      $composableBuilder(column: $table.draw, builder: (column) => column);

  GeneratedColumn<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$ExamPresetRecordsTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $ExamPresetRecordsTable,
          ExamPresetRow,
          $$ExamPresetRecordsTableFilterComposer,
          $$ExamPresetRecordsTableOrderingComposer,
          $$ExamPresetRecordsTableAnnotationComposer,
          $$ExamPresetRecordsTableCreateCompanionBuilder,
          $$ExamPresetRecordsTableUpdateCompanionBuilder,
          (
            ExamPresetRow,
            BaseReferences<
              _$QuizDatabase,
              $ExamPresetRecordsTable,
              ExamPresetRow
            >,
          ),
          ExamPresetRow,
          PrefetchHooks Function()
        > {
  $$ExamPresetRecordsTableTableManager(
    _$QuizDatabase db,
    $ExamPresetRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamPresetRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamPresetRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamPresetRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bankId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<String> feedback = const Value.absent(),
                Value<double> correctPoints = const Value.absent(),
                Value<double> incorrectPoints = const Value.absent(),
                Value<double> unansweredPoints = const Value.absent(),
                Value<String> draw = const Value.absent(),
                Value<String> termDefinitions = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamPresetRecordsCompanion(
                bankId: bankId,
                id: id,
                name: name,
                questionCount: questionCount,
                feedback: feedback,
                correctPoints: correctPoints,
                incorrectPoints: incorrectPoints,
                unansweredPoints: unansweredPoints,
                draw: draw,
                termDefinitions: termDefinitions,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankId,
                required String id,
                required String name,
                required int questionCount,
                required String feedback,
                Value<double> correctPoints = const Value.absent(),
                Value<double> incorrectPoints = const Value.absent(),
                Value<double> unansweredPoints = const Value.absent(),
                Value<String> draw = const Value.absent(),
                Value<String> termDefinitions = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => ExamPresetRecordsCompanion.insert(
                bankId: bankId,
                id: id,
                name: name,
                questionCount: questionCount,
                feedback: feedback,
                correctPoints: correctPoints,
                incorrectPoints: incorrectPoints,
                unansweredPoints: unansweredPoints,
                draw: draw,
                termDefinitions: termDefinitions,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamPresetRecordsTable, ExamPresetRow>(table),
                  BaseReferences<
                    _$QuizDatabase,
                    $ExamPresetRecordsTable,
                    ExamPresetRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamPresetRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $ExamPresetRecordsTable,
      ExamPresetRow,
      $$ExamPresetRecordsTableFilterComposer,
      $$ExamPresetRecordsTableOrderingComposer,
      $$ExamPresetRecordsTableAnnotationComposer,
      $$ExamPresetRecordsTableCreateCompanionBuilder,
      $$ExamPresetRecordsTableUpdateCompanionBuilder,
      (
        ExamPresetRow,
        BaseReferences<_$QuizDatabase, $ExamPresetRecordsTable, ExamPresetRow>,
      ),
      ExamPresetRow,
      PrefetchHooks Function()
    >;
typedef $$ExamPresetStatesTableCreateCompanionBuilder =
    ExamPresetStatesCompanion Function({
      required String bankId,
      Value<String?> lastUsedId,
      Value<int> rowid,
    });
typedef $$ExamPresetStatesTableUpdateCompanionBuilder =
    ExamPresetStatesCompanion Function({
      Value<String> bankId,
      Value<String?> lastUsedId,
      Value<int> rowid,
    });

class $$ExamPresetStatesTableFilterComposer
    extends Composer<_$QuizDatabase, $ExamPresetStatesTable> {
  $$ExamPresetStatesTableFilterComposer({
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

  ColumnFilters<String> get lastUsedId => $composableBuilder(
    column: $table.lastUsedId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamPresetStatesTableOrderingComposer
    extends Composer<_$QuizDatabase, $ExamPresetStatesTable> {
  $$ExamPresetStatesTableOrderingComposer({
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

  ColumnOrderings<String> get lastUsedId => $composableBuilder(
    column: $table.lastUsedId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamPresetStatesTableAnnotationComposer
    extends Composer<_$QuizDatabase, $ExamPresetStatesTable> {
  $$ExamPresetStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get lastUsedId => $composableBuilder(
    column: $table.lastUsedId,
    builder: (column) => column,
  );
}

class $$ExamPresetStatesTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $ExamPresetStatesTable,
          ExamPresetStateRow,
          $$ExamPresetStatesTableFilterComposer,
          $$ExamPresetStatesTableOrderingComposer,
          $$ExamPresetStatesTableAnnotationComposer,
          $$ExamPresetStatesTableCreateCompanionBuilder,
          $$ExamPresetStatesTableUpdateCompanionBuilder,
          (
            ExamPresetStateRow,
            BaseReferences<
              _$QuizDatabase,
              $ExamPresetStatesTable,
              ExamPresetStateRow
            >,
          ),
          ExamPresetStateRow,
          PrefetchHooks Function()
        > {
  $$ExamPresetStatesTableTableManager(
    _$QuizDatabase db,
    $ExamPresetStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamPresetStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamPresetStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamPresetStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bankId = const Value.absent(),
                Value<String?> lastUsedId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamPresetStatesCompanion(
                bankId: bankId,
                lastUsedId: lastUsedId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankId,
                Value<String?> lastUsedId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamPresetStatesCompanion.insert(
                bankId: bankId,
                lastUsedId: lastUsedId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamPresetStatesTable, ExamPresetStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$QuizDatabase,
                    $ExamPresetStatesTable,
                    ExamPresetStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamPresetStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $ExamPresetStatesTable,
      ExamPresetStateRow,
      $$ExamPresetStatesTableFilterComposer,
      $$ExamPresetStatesTableOrderingComposer,
      $$ExamPresetStatesTableAnnotationComposer,
      $$ExamPresetStatesTableCreateCompanionBuilder,
      $$ExamPresetStatesTableUpdateCompanionBuilder,
      (
        ExamPresetStateRow,
        BaseReferences<
          _$QuizDatabase,
          $ExamPresetStatesTable,
          ExamPresetStateRow
        >,
      ),
      ExamPresetStateRow,
      PrefetchHooks Function()
    >;
typedef $$ExamAttemptRecordsTableCreateCompanionBuilder =
    ExamAttemptRecordsCompanion Function({
      Value<int> id,
      required String bankId,
      required String examId,
      Value<String?> presetName,
      required int requestedQuestionCount,
      required String feedback,
      Value<String?> searchText,
      Value<double> correctPoints,
      Value<double> incorrectPoints,
      Value<double> unansweredPoints,
      Value<String> draw,
      Value<String> termDefinitions,
      required DateTime startedAt,
      required DateTime updatedAt,
      required int elapsedMilliseconds,
      required int currentPosition,
    });
typedef $$ExamAttemptRecordsTableUpdateCompanionBuilder =
    ExamAttemptRecordsCompanion Function({
      Value<int> id,
      Value<String> bankId,
      Value<String> examId,
      Value<String?> presetName,
      Value<int> requestedQuestionCount,
      Value<String> feedback,
      Value<String?> searchText,
      Value<double> correctPoints,
      Value<double> incorrectPoints,
      Value<double> unansweredPoints,
      Value<String> draw,
      Value<String> termDefinitions,
      Value<DateTime> startedAt,
      Value<DateTime> updatedAt,
      Value<int> elapsedMilliseconds,
      Value<int> currentPosition,
    });

class $$ExamAttemptRecordsTableFilterComposer
    extends Composer<_$QuizDatabase, $ExamAttemptRecordsTable> {
  $$ExamAttemptRecordsTableFilterComposer({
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

  ColumnFilters<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examId => $composableBuilder(
    column: $table.examId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presetName => $composableBuilder(
    column: $table.presetName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requestedQuestionCount => $composableBuilder(
    column: $table.requestedQuestionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draw => $composableBuilder(
    column: $table.draw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMilliseconds => $composableBuilder(
    column: $table.elapsedMilliseconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentPosition => $composableBuilder(
    column: $table.currentPosition,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamAttemptRecordsTableOrderingComposer
    extends Composer<_$QuizDatabase, $ExamAttemptRecordsTable> {
  $$ExamAttemptRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get bankId => $composableBuilder(
    column: $table.bankId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examId => $composableBuilder(
    column: $table.examId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presetName => $composableBuilder(
    column: $table.presetName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requestedQuestionCount => $composableBuilder(
    column: $table.requestedQuestionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draw => $composableBuilder(
    column: $table.draw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMilliseconds => $composableBuilder(
    column: $table.elapsedMilliseconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentPosition => $composableBuilder(
    column: $table.currentPosition,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamAttemptRecordsTableAnnotationComposer
    extends Composer<_$QuizDatabase, $ExamAttemptRecordsTable> {
  $$ExamAttemptRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bankId =>
      $composableBuilder(column: $table.bankId, builder: (column) => column);

  GeneratedColumn<String> get examId =>
      $composableBuilder(column: $table.examId, builder: (column) => column);

  GeneratedColumn<String> get presetName => $composableBuilder(
    column: $table.presetName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get requestedQuestionCount => $composableBuilder(
    column: $table.requestedQuestionCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feedback =>
      $composableBuilder(column: $table.feedback, builder: (column) => column);

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<double> get correctPoints => $composableBuilder(
    column: $table.correctPoints,
    builder: (column) => column,
  );

  GeneratedColumn<double> get incorrectPoints => $composableBuilder(
    column: $table.incorrectPoints,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unansweredPoints => $composableBuilder(
    column: $table.unansweredPoints,
    builder: (column) => column,
  );

  GeneratedColumn<String> get draw =>
      $composableBuilder(column: $table.draw, builder: (column) => column);

  GeneratedColumn<String> get termDefinitions => $composableBuilder(
    column: $table.termDefinitions,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get elapsedMilliseconds => $composableBuilder(
    column: $table.elapsedMilliseconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentPosition => $composableBuilder(
    column: $table.currentPosition,
    builder: (column) => column,
  );
}

class $$ExamAttemptRecordsTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $ExamAttemptRecordsTable,
          ExamAttemptRow,
          $$ExamAttemptRecordsTableFilterComposer,
          $$ExamAttemptRecordsTableOrderingComposer,
          $$ExamAttemptRecordsTableAnnotationComposer,
          $$ExamAttemptRecordsTableCreateCompanionBuilder,
          $$ExamAttemptRecordsTableUpdateCompanionBuilder,
          (
            ExamAttemptRow,
            BaseReferences<
              _$QuizDatabase,
              $ExamAttemptRecordsTable,
              ExamAttemptRow
            >,
          ),
          ExamAttemptRow,
          PrefetchHooks Function()
        > {
  $$ExamAttemptRecordsTableTableManager(
    _$QuizDatabase db,
    $ExamAttemptRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamAttemptRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamAttemptRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamAttemptRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bankId = const Value.absent(),
                Value<String> examId = const Value.absent(),
                Value<String?> presetName = const Value.absent(),
                Value<int> requestedQuestionCount = const Value.absent(),
                Value<String> feedback = const Value.absent(),
                Value<String?> searchText = const Value.absent(),
                Value<double> correctPoints = const Value.absent(),
                Value<double> incorrectPoints = const Value.absent(),
                Value<double> unansweredPoints = const Value.absent(),
                Value<String> draw = const Value.absent(),
                Value<String> termDefinitions = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> elapsedMilliseconds = const Value.absent(),
                Value<int> currentPosition = const Value.absent(),
              }) => ExamAttemptRecordsCompanion(
                id: id,
                bankId: bankId,
                examId: examId,
                presetName: presetName,
                requestedQuestionCount: requestedQuestionCount,
                feedback: feedback,
                searchText: searchText,
                correctPoints: correctPoints,
                incorrectPoints: incorrectPoints,
                unansweredPoints: unansweredPoints,
                draw: draw,
                termDefinitions: termDefinitions,
                startedAt: startedAt,
                updatedAt: updatedAt,
                elapsedMilliseconds: elapsedMilliseconds,
                currentPosition: currentPosition,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bankId,
                required String examId,
                Value<String?> presetName = const Value.absent(),
                required int requestedQuestionCount,
                required String feedback,
                Value<String?> searchText = const Value.absent(),
                Value<double> correctPoints = const Value.absent(),
                Value<double> incorrectPoints = const Value.absent(),
                Value<double> unansweredPoints = const Value.absent(),
                Value<String> draw = const Value.absent(),
                Value<String> termDefinitions = const Value.absent(),
                required DateTime startedAt,
                required DateTime updatedAt,
                required int elapsedMilliseconds,
                required int currentPosition,
              }) => ExamAttemptRecordsCompanion.insert(
                id: id,
                bankId: bankId,
                examId: examId,
                presetName: presetName,
                requestedQuestionCount: requestedQuestionCount,
                feedback: feedback,
                searchText: searchText,
                correctPoints: correctPoints,
                incorrectPoints: incorrectPoints,
                unansweredPoints: unansweredPoints,
                draw: draw,
                termDefinitions: termDefinitions,
                startedAt: startedAt,
                updatedAt: updatedAt,
                elapsedMilliseconds: elapsedMilliseconds,
                currentPosition: currentPosition,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamAttemptRecordsTable, ExamAttemptRow>(table),
                  BaseReferences<
                    _$QuizDatabase,
                    $ExamAttemptRecordsTable,
                    ExamAttemptRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamAttemptRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $ExamAttemptRecordsTable,
      ExamAttemptRow,
      $$ExamAttemptRecordsTableFilterComposer,
      $$ExamAttemptRecordsTableOrderingComposer,
      $$ExamAttemptRecordsTableAnnotationComposer,
      $$ExamAttemptRecordsTableCreateCompanionBuilder,
      $$ExamAttemptRecordsTableUpdateCompanionBuilder,
      (
        ExamAttemptRow,
        BaseReferences<
          _$QuizDatabase,
          $ExamAttemptRecordsTable,
          ExamAttemptRow
        >,
      ),
      ExamAttemptRow,
      PrefetchHooks Function()
    >;
typedef $$ExamAttemptQuestionRecordsTableCreateCompanionBuilder =
    ExamAttemptQuestionRecordsCompanion Function({
      required int examAttemptId,
      required int position,
      required String questionCode,
      required String section,
      required String answerOrder,
      Value<String?> selectedOption,
      Value<int> rowid,
    });
typedef $$ExamAttemptQuestionRecordsTableUpdateCompanionBuilder =
    ExamAttemptQuestionRecordsCompanion Function({
      Value<int> examAttemptId,
      Value<int> position,
      Value<String> questionCode,
      Value<String> section,
      Value<String> answerOrder,
      Value<String?> selectedOption,
      Value<int> rowid,
    });

class $$ExamAttemptQuestionRecordsTableFilterComposer
    extends Composer<_$QuizDatabase, $ExamAttemptQuestionRecordsTable> {
  $$ExamAttemptQuestionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get examAttemptId => $composableBuilder(
    column: $table.examAttemptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerOrder => $composableBuilder(
    column: $table.answerOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamAttemptQuestionRecordsTableOrderingComposer
    extends Composer<_$QuizDatabase, $ExamAttemptQuestionRecordsTable> {
  $$ExamAttemptQuestionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get examAttemptId => $composableBuilder(
    column: $table.examAttemptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerOrder => $composableBuilder(
    column: $table.answerOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamAttemptQuestionRecordsTableAnnotationComposer
    extends Composer<_$QuizDatabase, $ExamAttemptQuestionRecordsTable> {
  $$ExamAttemptQuestionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get examAttemptId => $composableBuilder(
    column: $table.examAttemptId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get answerOrder => $composableBuilder(
    column: $table.answerOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedOption => $composableBuilder(
    column: $table.selectedOption,
    builder: (column) => column,
  );
}

class $$ExamAttemptQuestionRecordsTableTableManager
    extends
        RootTableManager<
          _$QuizDatabase,
          $ExamAttemptQuestionRecordsTable,
          ExamAttemptQuestionRow,
          $$ExamAttemptQuestionRecordsTableFilterComposer,
          $$ExamAttemptQuestionRecordsTableOrderingComposer,
          $$ExamAttemptQuestionRecordsTableAnnotationComposer,
          $$ExamAttemptQuestionRecordsTableCreateCompanionBuilder,
          $$ExamAttemptQuestionRecordsTableUpdateCompanionBuilder,
          (
            ExamAttemptQuestionRow,
            BaseReferences<
              _$QuizDatabase,
              $ExamAttemptQuestionRecordsTable,
              ExamAttemptQuestionRow
            >,
          ),
          ExamAttemptQuestionRow,
          PrefetchHooks Function()
        > {
  $$ExamAttemptQuestionRecordsTableTableManager(
    _$QuizDatabase db,
    $ExamAttemptQuestionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamAttemptQuestionRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExamAttemptQuestionRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExamAttemptQuestionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> examAttemptId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> questionCode = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<String> answerOrder = const Value.absent(),
                Value<String?> selectedOption = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamAttemptQuestionRecordsCompanion(
                examAttemptId: examAttemptId,
                position: position,
                questionCode: questionCode,
                section: section,
                answerOrder: answerOrder,
                selectedOption: selectedOption,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int examAttemptId,
                required int position,
                required String questionCode,
                required String section,
                required String answerOrder,
                Value<String?> selectedOption = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamAttemptQuestionRecordsCompanion.insert(
                examAttemptId: examAttemptId,
                position: position,
                questionCode: questionCode,
                section: section,
                answerOrder: answerOrder,
                selectedOption: selectedOption,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ExamAttemptQuestionRecordsTable,
                    ExamAttemptQuestionRow
                  >(table),
                  BaseReferences<
                    _$QuizDatabase,
                    $ExamAttemptQuestionRecordsTable,
                    ExamAttemptQuestionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamAttemptQuestionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuizDatabase,
      $ExamAttemptQuestionRecordsTable,
      ExamAttemptQuestionRow,
      $$ExamAttemptQuestionRecordsTableFilterComposer,
      $$ExamAttemptQuestionRecordsTableOrderingComposer,
      $$ExamAttemptQuestionRecordsTableAnnotationComposer,
      $$ExamAttemptQuestionRecordsTableCreateCompanionBuilder,
      $$ExamAttemptQuestionRecordsTableUpdateCompanionBuilder,
      (
        ExamAttemptQuestionRow,
        BaseReferences<
          _$QuizDatabase,
          $ExamAttemptQuestionRecordsTable,
          ExamAttemptQuestionRow
        >,
      ),
      ExamAttemptQuestionRow,
      PrefetchHooks Function()
    >;

class $QuizDatabaseManager {
  final _$QuizDatabase _db;
  $QuizDatabaseManager(this._db);
  $$QuestionProgressRecordsTableTableManager get questionProgressRecords =>
      $$QuestionProgressRecordsTableTableManager(
        _db,
        _db.questionProgressRecords,
      );
  $$QuestionAttemptRecordsTableTableManager get questionAttemptRecords =>
      $$QuestionAttemptRecordsTableTableManager(
        _db,
        _db.questionAttemptRecords,
      );
  $$ExamResultRecordsTableTableManager get examResultRecords =>
      $$ExamResultRecordsTableTableManager(_db, _db.examResultRecords);
  $$ExamResultQuestionRecordsTableTableManager get examResultQuestionRecords =>
      $$ExamResultQuestionRecordsTableTableManager(
        _db,
        _db.examResultQuestionRecords,
      );
  $$ExamPresetRecordsTableTableManager get examPresetRecords =>
      $$ExamPresetRecordsTableTableManager(_db, _db.examPresetRecords);
  $$ExamPresetStatesTableTableManager get examPresetStates =>
      $$ExamPresetStatesTableTableManager(_db, _db.examPresetStates);
  $$ExamAttemptRecordsTableTableManager get examAttemptRecords =>
      $$ExamAttemptRecordsTableTableManager(_db, _db.examAttemptRecords);
  $$ExamAttemptQuestionRecordsTableTableManager
  get examAttemptQuestionRecords =>
      $$ExamAttemptQuestionRecordsTableTableManager(
        _db,
        _db.examAttemptQuestionRecords,
      );
}
