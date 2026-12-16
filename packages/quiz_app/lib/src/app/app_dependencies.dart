import 'dart:async';
import 'dart:math';

import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:quiz_database/quiz_database.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:study_progress_repository/study_progress_repository.dart';
import 'package:search_repository/search_repository.dart';

import '../navigation/analytics_navigator_observer.dart';
import 'bundled_question_bank.dart';
import 'quiz_app_configuration.dart';

final class AppDependencies {
  AppDependencies({
    required this.studyProgressRepository,
    required this.examRepository,
    required this.examPresetRepository,
    required this.settingsRepository,
    required this.entitlementRepository,
    required this.searchRepository,
    required this.questionBank,
    this._closeDatabase,
    this._closeSearchIndexes,
    this.authenticationRepository,
    AnalyticsRepository? analyticsRepository,
    Random? random,
  }) : analyticsRepository = analyticsRepository ?? AnalyticsRepository.none(),
       random = random ?? Random();

  /// Opens the repositories and data clients of [configuration]. Events go
  /// to [analyticsRepository], which the app chose, or nowhere. Premium is
  /// sold through [purchaseClient], the store the app chose for this
  /// platform; without one nothing is for sale.
  factory AppDependencies.open(
    QuizAppConfiguration configuration, {
    AnalyticsRepository? analyticsRepository,
    AuthenticationRepository? authenticationRepository,
    PurchaseClient? purchaseClient,
  }) {
    final bankId = configuration.questionBank.id;
    // One database file for the user's data, shared by the stores and
    // repositories that keep it, so their watchers see each other's writes.
    // They don't own it: it closes after them (ADR 0011).
    final database = QuizDatabase.named(configuration.storageName);
    final studyProgress = DriftStudyProgressRepository(
      database,
      bankId: bankId,
    );
    // One index database for every search (ADR 0004).
    final searchIndexes = DriftSearchIndexes.open(
      databaseName: '${configuration.storageName}_search',
      bankId: bankId,
    );
    return AppDependencies(
      studyProgressRepository: studyProgress,
      examRepository: DriftExamRepository(database, bankId: bankId),
      examPresetRepository: DriftExamPresetRepository(
        database,
        bankId: bankId,
        defaultPresets: configuration.questionBank.defaultExamPresets,
      ),
      closeDatabase: database.close,
      settingsRepository: SharedPreferencesSettingsRepository(
        keyPrefix: configuration.storageName,
      ),
      // Without a store client nothing is for sale, so a user can't go past
      // the free uses (ADR 0012).
      entitlementRepository: StoreEntitlementRepository(
        storage: SharedPreferencesEntitlementStorage(
          keyPrefix: configuration.storageName,
        ),
        client: purchaseClient,
        loadAffiliates: () async => const [],
        policy: configuration.featurePolicy,
        // The developer override of Ajustes counts in debug builds only.
        allowsOverride: kDebugMode,
      ),
      searchRepository: SearchRepository(
        questions: searchIndexes.questions,
        glossary: searchIndexes.glossary,
      ),
      closeSearchIndexes: searchIndexes.close,
      questionBank: bundledQuestionBank(configuration.questionBank),
      analyticsRepository: analyticsRepository,
      authenticationRepository: authenticationRepository,
    );
  }

  /// Every answer and the progress they add up to (ADR 0011).
  final StudyProgressRepository studyProgressRepository;

  /// The simulacros: the one in progress and the saved results.
  final ExamRepository examRepository;
  final ExamPresetRepository examPresetRepository;
  final SettingsRepository settingsRepository;

  /// What the user may use under the app's policy, and what they bought
  /// (ADR 0012).
  final EntitlementRepository entitlementRepository;

  /// Finds questions and glossary terms. `HomeBloc` indexes the bank in the
  /// background once it loads.
  final SearchRepository searchRepository;

  /// Counts what users do. Sends nothing until the user's choice enables it,
  /// and nothing at all in builds without a provider, tests and screenshots.
  final AnalyticsRepository analyticsRepository;

  /// Null when sign-in is unavailable. A configured repository can still
  /// have a signed-out user. Disposing the app must never sign the user out.
  final AuthenticationRepository? authenticationRepository;

  /// Counts the screens the user sees with [analyticsRepository]. One for the
  /// app's navigator, made once.
  late final AnalyticsNavigatorObserver analyticsNavigatorObserver =
      AnalyticsNavigatorObserver(analyticsRepository);

  /// Closes the database of the user's data, after the stores and
  /// repositories that use it. Null when they own their storage, as fakes do.
  final Future<void> Function()? _closeDatabase;

  /// Closes the database the searches share, after them. Null when the
  /// searches own their storage, as fakes do.
  final Future<void> Function()? _closeSearchIndexes;

  /// The bank's questions and glossary, loaded once (ADR 0011).
  final QuestionBankRepository questionBank;

  /// Draws exam questions. Tests and screenshots pass a seeded one.
  final Random random;

  Future<void>? _closeFuture;

  Future<void> close() {
    return _closeFuture ??= Future.wait<void>([
      _closeUserData(),
      Future<void>.sync(settingsRepository.close),
      entitlementRepository.close(),
      _closeSearches(),
      questionBank.close(),
    ]);
  }

  Future<void> _closeUserData() async {
    await Future.wait<void>([
      Future<void>.sync(studyProgressRepository.close),
      Future<void>.sync(examRepository.close),
      Future<void>.sync(examPresetRepository.close),
    ]);
    await _closeDatabase?.call();
  }

  Future<void> _closeSearches() async {
    await searchRepository.close();
    await _closeSearchIndexes?.call();
  }
}
