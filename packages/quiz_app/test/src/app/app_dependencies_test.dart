import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_analytics/quiz_analytics.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app/src/app/app_dependencies_owner.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  test('closes every owned dependency exactly once', () async {
    final progressStore = FakeQuestionProgressStore();
    final settingsStore = FakeSettingsStore();
    final search = FakeQuestionSearch();
    final glossarySearch = FakeGlossarySearch();
    final dependencies = testAppDependencies(
      questionProgressStore: progressStore,
      settingsStore: settingsStore,
      questionSearch: search,
      glossarySearch: glossarySearch,
    );

    await dependencies.close();
    await dependencies.close();

    expect(progressStore.closeCallCount, 1);
    expect(settingsStore.closeCallCount, 1);
    expect(search.closeCallCount, 1);
    expect(glossarySearch.closeCallCount, 1);
  });

  group('glossary', () {
    test('is empty until the catalog loads, then holds the terms', () async {
      final dependencies = testAppDependencies(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.questions()),
        loadGlossary: () async => QuizAppFixtures.glossary(),
      );
      expect(dependencies.glossary.value, Glossary.empty);

      await dependencies.loadQuestionCatalog();

      expect(dependencies.glossary.value, QuizAppFixtures.glossary());
    });

    test('starts indexing the glossary for search once it loads', () async {
      final search = FakeGlossarySearch.closedAfterTest();
      final dependencies = testAppDependencies(
        glossarySearch: search,
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.questions()),
        loadGlossary: () async => QuizAppFixtures.glossary(),
      );

      await dependencies.loadQuestionCatalog();
      await pumpEventQueue();

      expect(search.ensureIndexedCallCount, 1);
    });

    test('a failed glossary indexing does not fail the load', () async {
      final search = FakeGlossarySearch.closedAfterTest()
        ..indexError = StateError('Index failed.');
      final catalog = QuestionCatalog(QuizAppFixtures.questions());
      final dependencies = testAppDependencies(
        glossarySearch: search,
        loadQuestionCatalog: () async => catalog,
        loadGlossary: () async => QuizAppFixtures.glossary(),
      );

      expect(await dependencies.loadQuestionCatalog(), same(catalog));
      await pumpEventQueue();
      expect(dependencies.glossary.value, QuizAppFixtures.glossary());
    });

    test('a glossary that fails to load leaves prompts plain', () async {
      final catalog = QuestionCatalog(QuizAppFixtures.questions());
      var glossaryLoads = 0;
      final dependencies = testAppDependencies(
        loadQuestionCatalog: () async => catalog,
        loadGlossary: () async {
          glossaryLoads++;
          if (glossaryLoads == 1) {
            throw StateError('Missing asset.');
          }
          return QuizAppFixtures.glossary();
        },
      );

      expect(await dependencies.loadQuestionCatalog(), same(catalog));
      expect(dependencies.glossary.value, Glossary.empty);
      expect(glossaryLoads, 1);
    });

    test('loads again when the catalog loads again after a failure', () async {
      var catalogLoads = 0;
      var glossaryLoads = 0;
      final dependencies = testAppDependencies(
        loadQuestionCatalog: () async {
          catalogLoads++;
          if (catalogLoads == 1) {
            throw StateError('Catalog failed.');
          }
          return QuestionCatalog(QuizAppFixtures.questions());
        },
        loadGlossary: () async {
          glossaryLoads++;
          if (glossaryLoads == 1) {
            throw StateError('Glossary failed.');
          }
          return QuizAppFixtures.glossary();
        },
      );

      await expectLater(dependencies.loadQuestionCatalog(), throwsStateError);
      await dependencies.loadQuestionCatalog();

      expect(dependencies.glossary.value, QuizAppFixtures.glossary());
    });
  });

  test('closes the search database once, after the searches', () async {
    final closed = <String>[];
    final questionSearch = FakeQuestionSearch();
    final glossarySearch = FakeGlossarySearch();
    final dependencies = AppDependencies(
      questionProgressStore: FakeQuestionProgressStore.closedAfterTest(),
      examPresetStore: FakeExamPresetStore.closedAfterTest(),
      settingsStore: FakeSettingsStore.closedAfterTest(),
      questionSearch: questionSearch,
      glossarySearch: glossarySearch,
      loadQuestionCatalog: () async => QuestionCatalog(const []),
      loadGlossary: () async => Glossary.empty,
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

  test('starts indexing the catalog for search once it loads', () async {
    final search = FakeQuestionSearch.closedAfterTest();
    final dependencies = testAppDependencies(
      questionSearch: search,
      loadQuestionCatalog: () async =>
          QuestionCatalog(QuizAppFixtures.questions()),
    );
    expect(search.ensureIndexedCallCount, 0);

    await dependencies.loadQuestionCatalog();
    await dependencies.loadQuestionCatalog();

    expect(search.ensureIndexedCallCount, 1);
  });

  test('a failed background indexing does not fail the load', () async {
    final search = FakeQuestionSearch.closedAfterTest()
      ..indexError = StateError('Index failed.');
    final catalog = QuestionCatalog(QuizAppFixtures.questions());
    final dependencies = testAppDependencies(
      questionSearch: search,
      loadQuestionCatalog: () async => catalog,
    );

    expect(await dependencies.loadQuestionCatalog(), same(catalog));
    await pumpEventQueue();
    expect(search.ensureIndexedCallCount, 1);
  });

  test('loads the catalog once, and again after a failure', () async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final settingsStore = FakeSettingsStore.closedAfterTest();
    var loadCount = 0;
    final catalog = QuestionCatalog(QuizAppFixtures.questions());
    final dependencies = testAppDependencies(
      questionProgressStore: progressStore,
      settingsStore: settingsStore,
      loadQuestionCatalog: () async {
        loadCount += 1;
        if (loadCount == 1) {
          throw StateError('First load failed.');
        }
        return catalog;
      },
    );

    await expectLater(dependencies.loadQuestionCatalog(), throwsStateError);
    expect(await dependencies.loadQuestionCatalog(), same(catalog));
    expect(await dependencies.loadQuestionCatalog(), same(catalog));
    expect(loadCount, 2);
  });

  testWidgets('the app provides the analytics it was given', (tester) async {
    final analytics = FakeAnalytics();

    await tester.pumpWidget(
      QuizApp(
        configuration: QuizAppFixtures.configuration,
        dependencies: testAppDependencies(analytics: analytics),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.element(find.byType(Navigator).first).read<Analytics>(),
      same(analytics),
    );
  });

  testWidgets('the app does not close injected dependencies', (tester) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final settingsStore = FakeSettingsStore.closedAfterTest();

    await tester.pumpWidget(
      QuizApp(
        configuration: QuizAppFixtures.configuration,
        dependencies: testAppDependencies(
          questionProgressStore: progressStore,
          settingsStore: settingsStore,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    expect(progressStore.closeCallCount, 0);
    expect(settingsStore.closeCallCount, 0);
  });

  testWidgets('reports asynchronous dependency close failures', (tester) async {
    final progressStore = _FailingQuestionProgressStore();
    final settingsStore = FakeSettingsStore();
    final errors = <Object>[];

    await tester.pumpWidget(
      AppDependenciesOwner(
        dependencies: testAppDependencies(
          questionProgressStore: progressStore,
          settingsStore: settingsStore,
        ),
        onCloseError: (error, _) => errors.add(error),
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(errors, [isA<StateError>()]);
    expect(progressStore.closeCallCount, 1);
    expect(settingsStore.closeCallCount, 1);
  });
}

final class _FailingQuestionProgressStore extends FakeQuestionProgressStore {
  @override
  Future<void> close() async {
    closeCallCount += 1;
    throw StateError('Could not close progress storage.');
  }
}
