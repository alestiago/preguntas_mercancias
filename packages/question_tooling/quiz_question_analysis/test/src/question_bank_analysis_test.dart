@TestOn('vm')
library;

import 'dart:io';

import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

const _source = '''
COD: Q-1
PREGUNTA: ¿Cuál de las siguientes no es una obligación?
A: Pagar.
B: Cargar la mercancía en el vehículo del porteador.
C: Entregar.
D: Todas son correctas.
SOLUCION: B

COD: Q-2
PREGUNTA: Si no hay pacto, ¿quién paga el transporte?
A: El cargador.
B: El destinatario.
C: El porteador.
D: Nadie.
SOLUCION: A
''';

void main() {
  late Directory root;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('question_bank_analysis');
    addTearDown(() => root.deleteSync(recursive: true));
    File('${root.path}/${testManifest.sourceFilePath(testSection)}')
      ..createSync(recursive: true)
      ..writeAsStringSync(_source);
    await compileQuestionBank(testManifest, rootDirectory: root);
  });

  void writeLabels(String content) {
    File('${root.path}/${testManifest.polarityLabelsPath}')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  test('keeps the analysis next to the bank, by edition', () {
    expect(testManifest.polarityLabelsPath, 'analysis/edition_1/polarity.txt');
    expect(testManifest.analysisReportPath, 'analysis/edition_1/report.md');
  });

  test('loads the compiled bank with its polarity labels', () async {
    writeLabels('Q-2 positive\n');

    final input = await loadBankAnalysisInput(
      testManifest,
      rootDirectory: root,
    );

    expect(input.questions.map((q) => q.question.code), ['Q-1', 'Q-2']);
    expect(input.questions[0].polarity, QuestionPolarity.negative);
    expect(input.questions[0].needsPolarityReview, isTrue);
    expect(input.questions[1].polarityReviewed, isTrue);
  });

  test('loads without a labels file', () async {
    final input = await loadBankAnalysisInput(
      testManifest,
      rootDirectory: root,
    );
    expect(input.questions.every((q) => !q.polarityReviewed), isTrue);
  });

  test('rejects labels for codes the bank does not have', () {
    writeLabels('Q-9 negative\n');
    expect(
      loadBankAnalysisInput(testManifest, rootDirectory: root),
      throwsA(isA<FormatException>()),
    );
  });

  test('renders every analysis into one report', () async {
    final input = await loadBankAnalysisInput(
      testManifest,
      rootDirectory: root,
    );

    final report = renderBankAnalysisReport(input);

    expect(report, startsWith('# Question analysis: bank (edition_1)'));
    for (final analysis in defaultQuestionAnalyses) {
      expect(report, contains('## '), reason: '$analysis');
      expect(report, contains('<a id="${analysis.analyze(input).id}"></a>'));
    }
  });
}
