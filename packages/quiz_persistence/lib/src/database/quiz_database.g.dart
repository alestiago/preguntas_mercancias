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
          ..write('passed: $passed')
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
          other.passed == this.passed);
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
  }) : bankId = Value(bankId),
       examId = Value(examId),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt),
       elapsedMilliseconds = Value(elapsedMilliseconds),
       correctCount = Value(correctCount),
       incorrectCount = Value(incorrectCount),
       unansweredCount = Value(unansweredCount),
       scoreRatio = Value(scoreRatio);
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
          ..write('passed: $passed')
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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    questionProgressRecords,
    questionAttemptRecords,
    examResultRecords,
    examResultQuestionRecords,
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
}
