import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

void main() {
  const section = QuestionSection(code: '1A', title: 'Civil law');
  const manifest = QuestionBankManifest(
    id: 'bank',
    packageName: 'some_bank',
    edition: 'edition_1',
    filePrefix: 'pre',
    sections: [section],
    exams: [],
  );

  test('derives every path', () {
    expect(manifest.sourceFilePath(section), 'assets/edition_1/pre1A.txt');
    expect(
      manifest.outputFilePath(section),
      'assets/edition_1_json/pre1A.json',
    );
    expect(
      manifest.assetKey(section),
      'packages/some_bank/assets/edition_1_json/pre1A.json',
    );
    expect(
      manifest.nonShuffleableCodesPath,
      'assets/edition_1/non_shuffleable.txt',
    );
    expect(manifest.glossarySourcePath, 'assets/edition_1/glossary.txt');
    expect(manifest.glossaryOutputPath, 'assets/edition_1_json/glossary.json');
    expect(
      manifest.glossaryAssetKey,
      'packages/some_bank/assets/edition_1_json/glossary.json',
    );
  });

  test('has no glossary unless it says so', () {
    expect(manifest.hasGlossary, isFalse);
  });

  test('rejects sections of other banks', () {
    expect(
      () => manifest.assetKey(const QuestionSection(code: '2A')),
      throwsArgumentError,
    );
  });

  test('sections without a title show their code', () {
    expect(section.label, 'Civil law');
    expect(const QuestionSection(code: '1A').label, '1A');
  });
}
