import '../exams/exam_specification.dart';
import 'question_section.dart';

/// What a question bank contains, and where its files are.
final class QuestionBankManifest {
  const QuestionBankManifest({
    required this.id,
    required this.packageName,
    required this.edition,
    required this.sections,
    required this.exams,
    this.filePrefix = '',
  });

  /// Stored with the user's answers, so it must not change once released.
  final String id;

  /// The package whose assets hold the bank.
  final String packageName;

  /// The version of the content, and the name of its folder.
  final String edition;

  /// In the order in which they are shown.
  final List<QuestionSection> sections;

  /// The exams to practice for, most important first.
  final List<ExamSpecification> exams;

  /// Precedes the section code in file names.
  final String filePrefix;

  String get sourceDirectoryPath => 'assets/$edition';

  String get outputDirectoryPath => 'assets/${edition}_json';

  String get nonShuffleableCodesPath =>
      '$sourceDirectoryPath/non_shuffleable.txt';

  String sourceFilePath(QuestionSection section) =>
      '$sourceDirectoryPath/${_fileName(section)}.txt';

  String outputFilePath(QuestionSection section) =>
      '$outputDirectoryPath/${_fileName(section)}.json';

  /// The key of a section's questions in an app's asset bundle.
  String assetKey(QuestionSection section) =>
      'packages/$packageName/${outputFilePath(section)}';

  String _fileName(QuestionSection section) {
    if (!sections.contains(section)) {
      throw ArgumentError.value(
        section,
        'section',
        'Expected one of: ${sections.map((item) => item.code).join(', ')}.',
      );
    }
    return '$filePrefix${section.code}';
  }
}
