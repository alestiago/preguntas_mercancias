import 'dart:convert';
import 'dart:io';

import '../banks/question_bank_manifest.dart';
import '../parsers/question_text_parser.dart';
import '../serialization/question_json_codec.dart';

/// Compiles a bank's text sources into the JSON that apps load.
///
/// Paths are relative to [rootDirectory], the bank's package. Throws a
/// [FileSystemException] if a source is missing and a [FormatException] if one
/// is malformed.
Future<QuestionBankCompilation> compileQuestionBank(
  QuestionBankManifest manifest, {
  required Directory rootDirectory,
}) async {
  File file(String path) => File('${rootDirectory.path}/$path');

  final nonShuffleableCodes = await _readCodes(
    file(manifest.nonShuffleableCodesPath),
  );
  final unmatchedCodes = Set<String>.of(nonShuffleableCodes);
  final parser = QuestionTextParser(nonShuffleableCodes: nonShuffleableCodes);
  final questionCounts = <String, int>{};

  for (final section in manifest.sections) {
    final source = await file(manifest.sourceFilePath(section)).readAsString();
    final questions = await parser.parse(source, section: section.code);
    final output = file(manifest.outputFilePath(section));
    await output.parent.create(recursive: true);

    const encoder = JsonEncoder.withIndent('  ');
    await output.writeAsString(
      '${encoder.convert(questions.map(QuestionJsonCodec.encode).toList())}\n',
    );
    unmatchedCodes.removeAll(questions.map((question) => question.code));
    questionCounts[manifest.outputFilePath(section)] = questions.length;
  }

  return QuestionBankCompilation(
    questionCounts: questionCounts,
    unmatchedCodes: unmatchedCodes.toList()..sort(),
  );
}

/// Runs [compileQuestionBank] as a command, from the bank's package directory.
Future<void> runQuestionBankCompiler(QuestionBankManifest manifest) async {
  final compilation = await compileQuestionBank(
    manifest,
    rootDirectory: Directory.current,
  );

  for (final MapEntry(key: path, value: count)
      in compilation.questionCounts.entries) {
    stdout.writeln('Wrote $count questions to $path');
  }
  if (compilation.unmatchedCodes.isNotEmpty) {
    stderr.writeln(
      'Warning: ${compilation.unmatchedCodes.length} code(s) in '
      '${manifest.nonShuffleableCodesPath} did not match any question: '
      '${compilation.unmatchedCodes.join(', ')}',
    );
  }
}

final class QuestionBankCompilation {
  const QuestionBankCompilation({
    required this.questionCounts,
    required this.unmatchedCodes,
  });

  /// The number of questions written to each file.
  final Map<String, int> questionCounts;

  /// Non-shuffleable codes that match no question. Probably mistakes.
  final List<String> unmatchedCodes;
}

Future<Set<String>> _readCodes(File file) async {
  if (!file.existsSync()) {
    return {};
  }

  return {
    for (final line in await file.readAsLines())
      if (line.trim() case final code
          when code.isNotEmpty && !code.startsWith('#'))
        code,
  };
}
