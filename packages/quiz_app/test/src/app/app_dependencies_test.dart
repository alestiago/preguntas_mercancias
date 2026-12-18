import 'dart:async';
import 'dart:io';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:account_session_repository/account_session_repository.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app/src/app/app_dependencies_owner.dart';
import 'package:quiz_app/src/app/run_quiz_app.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:search_repository/search_repository.dart';

void main() {
  test(
    'missing or unavailable authentication allows anonymous startup',
    () async {
      expect(await startAuthentication(null), isNull);
      expect(await startAuthentication(() async => null), isNull);
      expect(
        await startAuthentication(() async {
          throw const AuthenticationException(
            AuthenticationFailure.unavailable,
          );
        }),
        isNull,
      );
    },
  );

  testWidgets('a stalled identity provider cannot block offline study', (
    tester,
  ) async {
    final pending = Completer<AuthenticationClient?>();
    final startup = startAuthentication(() => pending.future);
    await tester.pump(const Duration(seconds: 10));
    expect(await startup, isNull);
    pending.complete(null);
  });

  testWidgets(
    'the app exposes the signed-in account without owning its session',
    (tester) async {
      const user = User(id: 'learner');
      final client = FakeAuthenticationClient(user: user);
      final authentication = await startAuthentication(() async => client);
      final dependencies = testAppDependencies(
        authenticationRepository: authentication,
      );
      addTearDown(() async {
        await dependencies.close();
        expect(client.currentUser, user);
      });
      await tester.pumpWidget(
        QuizApp(
          configuration: QuizAppFixtures.configuration,
          dependencies: dependencies,
        ),
      );
      await tester.pumpAndSettle();
      final provided = tester
          .element(find.byType(Navigator).first)
          .read<AuthenticationRepository>();
      expect(provided, same(authentication));
      expect(provided.currentUser, user);
    },
  );

  AccountSessionRepository createSessions() => AccountSessionRepository(
    userId: 'learner',
    client: _UnusedSessionClient(),
    device: (name: 'Phone', kind: DeviceKind.phone, platform: 'Android'),
    loadDeviceKey: () => fail('Injection must leave the device key alone'),
    getIdTokenFor: (_) => fail('Injection must not ask for a token'),
  );

  testWidgets('provides the injected session repository without signing in', (
    tester,
  ) async {
    final sessions = createSessions();
    final dependencies = testAppDependencies(
      accountSessionRepository: sessions,
    );
    await tester.pumpWidget(
      QuizApp(
        configuration: QuizAppFixtures.configuration,
        dependencies: dependencies,
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Navigator).first);
    expect(context.read<AccountSessionRepository>(), same(sessions));
    expect(
      context.read<EntitlementRepository>(),
      same(dependencies.entitlementRepository),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(sessions.close());
    await tester.pump();
  });

  test('open keeps injected repositories and closes them once', () async {
    // Drift asks for platform directories even when no queries run.
    final directory = await Directory.systemTemp.createTemp('dependencies-');
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(paths, (_) async => directory.path);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(paths, null);
      await directory.delete(recursive: true);
    });
    final sessions = createSessions();
    final entitlements = FakeEntitlementRepository();
    final dependencies = AppDependencies.open(
      QuizAppFixtures.configuration,
      accountSessionRepository: sessions,
      entitlementRepository: entitlements,
    );
    expect(dependencies.accountSessionRepository, same(sessions));
    expect(dependencies.entitlementRepository, same(entitlements));
    final closing = dependencies.close();
    expect(dependencies.close(), same(closing));
    await closing;
    await expectLater(
      sessions.current(),
      throwsA(
        isA<AccountSessionException>().having(
          (error) => error.failure,
          'failure',
          AccountSessionFailure.closed,
        ),
      ),
    );
    expect(entitlements.closeCallCount, 1);
  });

  test('open rejects competing sources of entitlements', () {
    final entitlements = FakeEntitlementRepository.closedAfterTest();
    expect(
      () => AppDependencies.open(
        QuizAppFixtures.configuration,
        entitlementRepository: entitlements,
        storeClient: _UnusedStoreClient(),
      ),
      throwsArgumentError,
    );
  });

  test('closes every owned dependency exactly once', () async {
    final progressStore = FakeExamRepository();
    final studyProgress = FakeStudyProgressRepository();
    final settingsRepository = FakeSettingsRepository();
    final search = FakeQuestionSearch();
    final glossarySearch = FakeGlossarySearch();
    final dependencies = testAppDependencies(
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
      settingsRepository: settingsRepository,
      questionSearch: search,
      glossarySearch: glossarySearch,
    );

    await dependencies.close();
    await dependencies.close();

    expect(progressStore.closeCallCount, 1);
    expect(studyProgress.closeCallCount, 1);
    expect(settingsRepository.closeCallCount, 1);
    expect(search.closeCallCount, 1);
    expect(glossarySearch.closeCallCount, 1);
  });

  test('closes the user database once, after the stores using it', () async {
    final closed = <String>[];
    final studyProgress = FakeStudyProgressRepository();
    final progressStore = FakeExamRepository();
    final presetRepository = FakeExamPresetRepository();
    final dependencies = AppDependencies(
      studyProgressRepository: studyProgress,
      examRepository: progressStore,
      examPresetRepository: presetRepository,
      settingsRepository: FakeSettingsRepository.closedAfterTest(),
      entitlementRepository: FakeEntitlementRepository.closedAfterTest(),
      searchRepository: testSearchRepository(),
      questionBank: testQuestionBank(),
      closeDatabase: () async {
        closed.add('database');
        expect(studyProgress.closeCallCount, 1);
        expect(progressStore.closeCallCount, 1);
        expect(presetRepository.closeCallCount, 1);
      },
    );

    await dependencies.close();
    await dependencies.close();

    expect(closed, ['database']);
  });

  test('closes the search database once, after the searches', () async {
    final closed = <String>[];
    final questionSearch = FakeQuestionSearch();
    final glossarySearch = FakeGlossarySearch();
    final dependencies = AppDependencies(
      studyProgressRepository: FakeStudyProgressRepository.closedAfterTest(),
      examRepository: FakeExamRepository.closedAfterTest(),
      examPresetRepository: FakeExamPresetRepository.closedAfterTest(),
      settingsRepository: FakeSettingsRepository.closedAfterTest(),
      entitlementRepository: FakeEntitlementRepository.closedAfterTest(),
      searchRepository: SearchRepository(
        questions: questionSearch,
        glossary: glossarySearch,
      ),
      questionBank: QuestionBankRepository(
        loadCatalog: () async => QuestionCatalog(const []),
        loadGlossary: () async => Glossary.empty,
      ),
      closeSearchIndexes: () async {
        closed.add('database');
        expect(questionSearch.closeCallCount, 1);
        expect(glossarySearch.closeCallCount, 1);
      },
    );

    await dependencies.close();
    await dependencies.close();

    expect(closed, ['database']);
  });

  testWidgets('the app provides the question bank it owns', (tester) async {
    final dependencies = testAppDependencies();
    addTearDown(dependencies.close);

    await tester.pumpWidget(
      QuizApp(
        configuration: QuizAppFixtures.configuration,
        dependencies: dependencies,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .element(find.byType(Navigator).first)
          .read<AccountSessionRepository?>(),
      isNull,
    );
    expect(
      tester
          .element(find.byType(Navigator).first)
          .read<AuthenticationRepository?>(),
      isNull,
    );
    expect(
      tester
          .element(find.byType(Navigator).first)
          .read<QuestionBankRepository>(),
      same(dependencies.questionBank),
    );
  });

  testWidgets('the app provides the analytics it was given', (tester) async {
    final analytics = enabledTestAnalytics(FakeAnalyticsClient());

    await tester.pumpWidget(
      QuizApp(
        configuration: QuizAppFixtures.configuration,
        dependencies: testAppDependencies(analyticsRepository: analytics),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.element(find.byType(Navigator).first).read<AnalyticsRepository>(),
      same(analytics),
    );
  });

  testWidgets('the app does not close injected dependencies', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final progressStoreProgress = FakeStudyProgressRepository.closedAfterTest();
    final settingsRepository = FakeSettingsRepository.closedAfterTest();

    await tester.pumpWidget(
      QuizApp(
        configuration: QuizAppFixtures.configuration,
        dependencies: testAppDependencies(
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          settingsRepository: settingsRepository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    expect(progressStore.closeCallCount, 0);
    expect(settingsRepository.closeCallCount, 0);
  });

  testWidgets('resuming refreshes access until the owner is disposed', (
    tester,
  ) async {
    // The owner closes these fakes before the widget test's clock stops.
    final entitlements = FakeEntitlementRepository();
    await tester.pumpWidget(
      AppDependenciesOwner(
        dependencies: testAppDependencies(
          entitlementRepository: entitlements,
          examRepository: FakeExamRepository(),
          examPresetRepository: FakeExamPresetRepository(),
          studyProgressRepository: FakeStudyProgressRepository(),
          settingsRepository: FakeSettingsRepository(),
        ),
        child: const SizedBox.shrink(),
      ),
    );
    void resume() {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    resume();
    await tester.pump();
    expect(entitlements.refreshAccessCallCount, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(entitlements.closeCallCount, 1);
    resume();
    expect(entitlements.refreshAccessCallCount, 1);
  });

  testWidgets('reports asynchronous dependency close failures', (tester) async {
    final progressStore = _FailingQuestionProgressStore();
    // Closed by the dependencies, which the test checks.
    final progressStoreProgress = FakeStudyProgressRepository();
    final settingsRepository = FakeSettingsRepository();
    final errors = <Object>[];

    await tester.pumpWidget(
      AppDependenciesOwner(
        dependencies: testAppDependencies(
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          settingsRepository: settingsRepository,
        ),
        onCloseError: (error, _) => errors.add(error),
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(errors, [isA<StateError>()]);
    expect(progressStore.closeCallCount, 1);
    expect(settingsRepository.closeCallCount, 1);
  });
}

final class _UnusedStoreClient extends Fake implements StoreClient {}

final class _UnusedSessionClient extends Fake implements AccountSessionClient {}

final class _FailingQuestionProgressStore extends FakeExamRepository {
  @override
  Future<void> close() async {
    closeCallCount += 1;
    throw StateError('Could not close progress storage.');
  }
}
