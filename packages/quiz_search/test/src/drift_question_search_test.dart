import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:quiz_search/src/database/question_search_database.dart';

import '../helpers/build_question.dart';

void main() {
  late QuestionSearchDatabase database;
  late DriftQuestionSearch search;

  setUp(() {
    database = QuestionSearchDatabase(NativeDatabase.memory());
    search = DriftQuestionSearch(database, bankId: 'bank');
  });
  tearDown(() => search.close());

  final catalog = QuestionCatalog([
    buildQuestion(
      '1A01001',
      prompt:
          'Si el arrendatario de unas naves adeuda la renta, ¿cómo debe '
          'proceder la empresa?',
      reference: 'RD 1211/1990, art. 6',
    ),
    buildQuestion(
      '1A01002',
      prompt: 'Según el Código de Comercio, el contrato de transporte…',
      reference: 'Código de Comercio, art. 349',
    ),
    buildQuestion(
      '1B02001',
      section: '1B',
      prompt: 'El transportista responde de las mercancías',
      firstAnswer: 'Según la Ley 15/2009',
      reference: 'Ley 15/2009, art. 47',
    ),
    buildQuestion(
      '1B02002',
      section: '1B',
      prompt: 'Pregunta sobre la Ley 16/1987',
      reference: 'Ley 16/1987, art. 22',
    ),
  ]);

  Future<List<String>> codesFor(
    String text, {
    Set<String> sections = const {},
  }) async {
    final results = await search.search(
      QuestionSearchQuery(text: text, sections: sections),
    );
    return [for (final hit in results.hits) hit.questionCode];
  }

  group('DriftQuestionSearch', () {
    setUp(() => search.ensureIndexed(catalog));

    test('ignores case and accents', () async {
      expect(await codesFor('codigo'), ['1A01002']);
      expect(await codesFor('CÓDIGO'), ['1A01002']);
      expect(await codesFor('mercancias'), ['1B02001']);
    });

    test('matches word prefixes', () async {
      expect(await codesFor('arrend'), ['1A01001']);
      expect(await codesFor('transport'), containsAll(['1A01002', '1B02001']));
    });

    test('requires every word, in any column and order', () async {
      expect(await codesFor('comercio contrato'), ['1A01002']);
      expect(await codesFor('transportista 15/2009'), ['1B02001']);
      expect(await codesFor('arrendatario comercio'), isEmpty);
    });

    test('finds a law by its number', () async {
      expect(await codesFor('16/1987'), ['1B02002']);
      expect(await codesFor('Ley 15/2009'), ['1B02001']);
    });

    test('finds a question by its code or a code prefix', () async {
      expect(await codesFor('1A01002'), ['1A01002']);
      expect(await codesFor('1b02'), unorderedEquals(['1B02001', '1B02002']));
    });

    test('treats typed operators as plain text', () async {
      for (final text in [
        '"codigo',
        'codigo"',
        '-codigo',
        'codigo:',
        'NEAR(codigo',
        'codigo OR',
        '*codigo^',
      ]) {
        expect(await codesFor(text), isA<List<String>>(), reason: text);
      }
      expect(await codesFor('"código" -comercio:'), ['1A01002']);
    });

    test('matches nothing for empty or one-character text', () async {
      expect(await codesFor(''), isEmpty);
      expect(await codesFor('  '), isEmpty);
      expect(await codesFor('a'), isEmpty);
      expect(await codesFor('"*'), isEmpty);
    });

    test('searches only the given sections', () async {
      expect(
        await codesFor('ley', sections: {'1B'}),
        unorderedEquals(['1B02001', '1B02002']),
      );
      expect(await codesFor('codigo', sections: {'1B'}), isEmpty);
      expect(await codesFor('art', sections: {'1A', '1B'}), hasLength(4));
    });

    test('ranks a match in the code over one elsewhere', () async {
      await search.ensureIndexed(
        QuestionCatalog([
          buildQuestion('1C01', prompt: 'Habla de 1C02 en el texto'),
          buildQuestion('1C02', prompt: 'Otra pregunta'),
        ]),
      );

      expect(await codesFor('1C02'), ['1C02', '1C01']);
    });

    test('ranks a match in the prompt over one in the answers', () async {
      await search.ensureIndexed(
        QuestionCatalog([
          buildQuestion('1C01', firstAnswer: 'Habla de la carga'),
          buildQuestion('1C02', prompt: 'Sobre la carga'),
        ]),
      );

      expect(await codesFor('carga'), ['1C02', '1C01']);
    });

    test('pages the results', () async {
      final query = QuestionSearchQuery(text: 'art', limit: 3);

      final first = await search.search(query);
      final second = await search.search(query.nextPage());

      expect(first.hits, hasLength(3));
      expect(first.hasMore, isTrue);
      expect(second.hits, hasLength(1));
      expect(second.hasMore, isFalse);
      expect(
        {...first.hits, ...second.hits}.map((hit) => hit.questionCode),
        hasLength(4),
      );
    });

    test('finds every matching code, best first, without pages', () async {
      final codes = await search.findAllCodes(
        QuestionSearchQuery(text: 'art', limit: 1, offset: 2),
      );
      final pages = await search.search(
        QuestionSearchQuery(text: 'art', limit: 50),
      );

      expect(codes, hasLength(4));
      expect(codes, [for (final hit in pages.hits) hit.questionCode]);
    });

    test('finds every code only in the given sections', () async {
      expect(
        await search.findAllCodes(
          QuestionSearchQuery(text: 'ley', sections: {'1B'}),
        ),
        unorderedEquals(['1B02001', '1B02002']),
      );
      expect(
        await search.findAllCodes(
          QuestionSearchQuery(text: 'ley', sections: {'1A'}),
        ),
        isEmpty,
      );
    });

    test('finds no codes for empty or one-character text', () async {
      expect(await search.findAllCodes(QuestionSearchQuery(text: '')), isEmpty);
      expect(
        await search.findAllCodes(QuestionSearchQuery(text: 'a')),
        isEmpty,
      );
    });

    test('marks the matching words in the prompt', () async {
      final results = await search.search(
        QuestionSearchQuery(text: 'codigo comercio'),
      );

      final prompt = results.hits.single.prompt;
      expect(
        prompt.text,
        'Según el Código de Comercio, el contrato de transporte…',
      );
      expect(
        [
          for (final part in prompt.parts)
            if (part.isHighlighted) part.text,
        ],
        ['Código', 'Comercio'],
      );
    });

    test('shows the reference only when it matched', () async {
      final byLaw = await search.search(QuestionSearchQuery(text: '1211'));
      final byPrompt = await search.search(
        QuestionSearchQuery(text: 'arrendatario'),
      );

      final reference = byLaw.hits.single.reference!;
      expect(reference.text, 'RD 1211/1990, art. 6');
      expect(
        [
          for (final part in reference.parts)
            if (part.isHighlighted) part.text,
        ],
        ['1211'],
      );
      expect(byPrompt.hits.single.reference, isNull);
    });

    test('cuts a long prompt around the matches', () async {
      final words = List.generate(80, (index) => 'palabra$index');
      await search.ensureIndexed(
        QuestionCatalog([
          buildQuestion(
            '1C01',
            prompt: [...words.take(60), 'clave', ...words.skip(60)].join(' '),
          ),
        ]),
      );

      final prompt = (await search.search(QuestionSearchQuery(text: 'clave')))
          .hits
          .single
          .prompt;

      expect(prompt.text, contains('clave'));
      expect(prompt.text, contains('…'));
      expect(prompt.text, isNot(contains('palabra0 ')));
    });

    test('keeps banks apart', () async {
      final other = DriftQuestionSearch(database, bankId: 'other');
      await other.ensureIndexed(
        QuestionCatalog([buildQuestion('9Z01', prompt: 'Código del otro')]),
      );

      expect(await codesFor('codigo'), ['1A01002']);
      final otherResults = await other.search(
        QuestionSearchQuery(text: 'codigo'),
      );
      expect(otherResults.hits.single.questionCode, '9Z01');
    });
  });

  group('DriftQuestionSearch indexing', () {
    test('a search waits for the indexing in progress', () async {
      final indexing = search.ensureIndexed(catalog);

      final results = await search.search(QuestionSearchQuery(text: 'codigo'));

      await indexing;
      expect(results.hits.single.questionCode, '1A01002');
    });

    test('indexes the same catalog once', () async {
      final first = search.ensureIndexed(catalog);
      final second = search.ensureIndexed(catalog);

      expect(identical(first, second), isTrue);
      await first;
    });

    test('retries after a failed indexing', () async {
      var opens = 0;
      final flaky = DriftQuestionSearch(
        QuestionSearchDatabase(
          NativeDatabase.memory(
            setup: (_) {
              opens += 1;
              if (opens == 1) {
                throw StateError('Could not open the index.');
              }
            },
          ),
        ),
        bankId: 'bank',
      );
      addTearDown(flaky.close);

      await expectLater(flaky.ensureIndexed(catalog), throwsStateError);
      // The second call runs again instead of returning the failed future.
      await flaky.ensureIndexed(catalog);

      final results = await flaky.search(QuestionSearchQuery(text: 'codigo'));
      expect(results.hits.single.questionCode, '1A01002');
    });
  });
}
