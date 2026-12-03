import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app/src/app/app_dependencies_owner.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  test('closes every owned dependency exactly once', () async {
    final progressStore = FakeQuestionProgressStore();
    final settingsStore = FakeSettingsStore();
    final search = FakeQuestionSearch();
    final dependencies = testAppDependencies(
      questionProgressStore: progressStore,
      settingsStore: settingsStore,
      questionSearch: search,
    );

    await dependencies.close();
    await dependencies.close();

    expect(progressStore.closeCallCount, 1);
    expect(settingsStore.closeCallCount, 1);
    expect(search.closeCallCount, 1);
  });

  test('starts indexing the catalog for search once it loads', () async {
    final search = FakeQuestionSearch.closedAfterTest();
    final dependencies = testAppDependencies(
      questionSearch: search,
      loadQuestionCatalog: () async => QuestionCatalog(buildQuestions()),
    );
    expect(search.ensureIndexedCallCount, 0);

    await dependencies.loadQuestionCatalog();
    await dependencies.loadQuestionCatalog();

    expect(search.ensureIndexedCallCount, 1);
  });

  test('a failed background indexing does not fail the load', () async {
    final search = FakeQuestionSearch.closedAfterTest()
      ..indexError = StateError('Index failed.');
    final catalog = QuestionCatalog(buildQuestions());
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
    final catalog = QuestionCatalog(buildQuestions());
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

  testWidgets('the app does not close injected dependencies', (tester) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final settingsStore = FakeSettingsStore.closedAfterTest();

    await tester.pumpWidget(
      QuizApp(
        configuration: testConfiguration,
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
