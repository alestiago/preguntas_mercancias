import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/questions/load_questions.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  test('shares concurrent loads and caches a successful catalog', () async {
    final sourceLoad = Completer<QuestionCatalog>();
    var loadCount = 0;
    final loadCatalog = cacheQuestionCatalog(() {
      loadCount += 1;
      return sourceLoad.future;
    });

    final firstLoad = loadCatalog();
    final concurrentLoad = loadCatalog();

    expect(loadCount, 1);
    expect(identical(firstLoad, concurrentLoad), isTrue);

    final catalog = QuestionCatalog(buildQuestions());
    sourceLoad.complete(catalog);

    expect(await firstLoad, same(catalog));
    expect(await loadCatalog(), same(catalog));
    expect(loadCount, 1);
  });

  test('clears a failed load so a later call can retry', () async {
    var loadCount = 0;
    final catalog = QuestionCatalog(buildQuestions());
    final loadCatalog = cacheQuestionCatalog(() async {
      loadCount += 1;
      if (loadCount == 1) {
        throw StateError('First load failed.');
      }
      return catalog;
    });

    await expectLater(loadCatalog(), throwsStateError);

    expect(await loadCatalog(), same(catalog));
    expect(loadCount, 2);
  });
}
