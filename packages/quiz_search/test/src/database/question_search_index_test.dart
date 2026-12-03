import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/src/database/question_search_database.dart';
import 'package:quiz_search/src/database/question_search_index.dart';

import '../../helpers/build_question.dart';

void main() {
  late QuestionSearchDatabase database;

  setUp(() => database = QuestionSearchDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<List<QuestionSearchEntry>> entriesOf(String bankId) {
    return (database.select(database.questionSearchEntries)
          ..where((entry) => entry.bankId.equals(bankId))
          ..orderBy([(entry) => OrderingTerm.asc(entry.code)]))
        .get();
  }

  group('QuestionSearchIndex', () {
    test('builds one row per question from an empty index', () async {
      final index = QuestionSearchIndex(database, bankId: 'bank');

      final rebuilt = await index.ensureIndexed(
        QuestionCatalog([
          buildQuestion('1A01', prompt: '¿Qué dice el Código de Comercio?'),
          buildQuestion('1A02', reference: null),
        ]),
      );

      expect(rebuilt, isTrue);
      final entries = await entriesOf('bank');
      expect(entries.map((entry) => entry.code), ['1A01', '1A02']);
      expect(entries.first.section, '1A');
      expect(entries.first.prompt, '¿Qué dice el Código de Comercio?');
      expect(
        entries.first.answers,
        'Respuesta A\nRespuesta B\nRespuesta C\n'
        'Respuesta D',
      );
      expect(entries.first.reference, 'Ley 16/1987, art. 6');
      expect(entries.last.reference, '');
    });

    test('does nothing when the catalog has not changed', () async {
      final catalog = QuestionCatalog([buildQuestion('1A01')]);
      await QuestionSearchIndex(
        database,
        bankId: 'bank',
      ).ensureIndexed(catalog);

      // A new index on the same file, as on the next launch.
      final rebuilt = await QuestionSearchIndex(
        database,
        bankId: 'bank',
      ).ensureIndexed(QuestionCatalog([buildQuestion('1A01')]));

      expect(rebuilt, isFalse);
      expect(await entriesOf('bank'), hasLength(1));
    });

    test('rebuilds after a question is corrected, added or removed', () async {
      final index = QuestionSearchIndex(database, bankId: 'bank');
      await index.ensureIndexed(
        QuestionCatalog([buildQuestion('1A01'), buildQuestion('1A02')]),
      );

      final rebuilt = await index.ensureIndexed(
        QuestionCatalog([
          buildQuestion('1A01', prompt: 'Enunciado corregido'),
          buildQuestion('1A03'),
        ]),
      );

      expect(rebuilt, isTrue);
      final entries = await entriesOf('bank');
      expect(entries.map((entry) => entry.code), ['1A01', '1A03']);
      expect(entries.first.prompt, 'Enunciado corregido');
    });

    test('keeps banks apart, even when question codes match', () async {
      await QuestionSearchIndex(database, bankId: 'bank').ensureIndexed(
        QuestionCatalog([buildQuestion('1A01', prompt: 'Del banco')]),
      );
      final other = QuestionSearchIndex(database, bankId: 'other');
      await other.ensureIndexed(
        QuestionCatalog([buildQuestion('1A01', prompt: 'Del otro banco')]),
      );

      await other.ensureIndexed(
        QuestionCatalog([buildQuestion('1A02', prompt: 'Del otro banco')]),
      );

      expect((await entriesOf('bank')).single.prompt, 'Del banco');
      expect((await entriesOf('other')).single.code, '1A02');
    });

    test('rebuilds once when asked twice at the same time', () async {
      final index = QuestionSearchIndex(database, bankId: 'bank');
      final catalog = QuestionCatalog([buildQuestion('1A01')]);

      final results = await Future.wait([
        index.ensureIndexed(catalog),
        index.ensureIndexed(catalog),
      ]);

      expect(results.where((rebuilt) => rebuilt), hasLength(1));
      expect(await entriesOf('bank'), hasLength(1));
    });

    test('indexes text so that case and accents are ignored', () async {
      await QuestionSearchIndex(database, bankId: 'bank').ensureIndexed(
        QuestionCatalog([
          buildQuestion('1A01', prompt: 'Según el Código de Comercio'),
          buildQuestion('1A02', prompt: 'Otra cosa'),
        ]),
      );

      final rows = await database
          .customSelect(
            'SELECT code FROM question_search_entries '
            "WHERE question_search_entries MATCH 'codigo'",
          )
          .get();

      expect(rows.map((row) => row.read<String>('code')), ['1A01']);
    });
  });

  group('questionSearchFingerprint', () {
    test('is equal for catalogs with the same indexed text', () {
      expect(
        questionSearchFingerprint(QuestionCatalog([buildQuestion('1A01')])),
        questionSearchFingerprint(QuestionCatalog([buildQuestion('1A01')])),
      );
    });

    test('ignores what the index does not store', () {
      final base = questionSearchFingerprint(
        QuestionCatalog([buildQuestion('1A01')]),
      );

      expect(
        questionSearchFingerprint(
          QuestionCatalog([
            buildQuestion(
              '1A01',
              correctOption: QuestionOption.d,
              doctrinalReference: 'Otra doctrina',
              shuffleable: false,
            ),
          ]),
        ),
        base,
      );
    });

    test('changes with any indexed text, and with the order', () {
      final base = questionSearchFingerprint(
        QuestionCatalog([buildQuestion('1A01'), buildQuestion('1A02')]),
      );

      for (final changed in [
        [buildQuestion('1A01', prompt: 'Otro'), buildQuestion('1A02')],
        [buildQuestion('1A01', reference: 'Otra ley'), buildQuestion('1A02')],
        [buildQuestion('1A01', reference: null), buildQuestion('1A02')],
        [buildQuestion('1A01', firstAnswer: 'Otra'), buildQuestion('1A02')],
        [buildQuestion('1A01', section: '1B'), buildQuestion('1A02')],
        [buildQuestion('1A02'), buildQuestion('1A01')],
        [buildQuestion('1A01')],
      ]) {
        expect(
          questionSearchFingerprint(QuestionCatalog(changed)),
          isNot(base),
          reason: '$changed',
        );
      }
    });
  });
}
