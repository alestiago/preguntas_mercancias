import 'dart:convert';
import 'dart:io';

import 'package:quiz_questions/question_ingestion.dart';

import '../parsers/glossary_text_parser.dart';
import '../parsers/labeled_records.dart';
import '../parsers/question_text_parser.dart';
import 'glossary_matcher.dart';

/// Compiles a bank's text sources into the JSON that apps load.
///
/// When the bank has a glossary, it is compiled first, and each question gets
/// the terms found in its prompt (see [GlossaryMatcher]).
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
  const encoder = JsonEncoder.withIndent('  ');

  final entries = manifest.hasGlossary
      ? const GlossaryTextParser().parse(
          await file(manifest.glossarySourcePath).readAsString(),
        )
      : const <GlossaryEntry>[];
  final matcher = GlossaryMatcher(entries);
  final unusedTermIds = {for (final entry in entries) entry.term.id};
  if (manifest.hasGlossary) {
    final glossary = Glossary(entries.map((entry) => entry.term));
    final output = file(manifest.glossaryOutputPath);
    await output.parent.create(recursive: true);
    await output.writeAsString(
      '${encoder.convert(GlossaryJsonCodec.encode(glossary))}\n',
    );
  }

  for (final section in manifest.sections) {
    final source = await file(manifest.sourceFilePath(section)).readAsString();
    final questions = [
      for (final question in await parser.parse(source, section: section.code))
        _withPromptTerms(question, matcher.termsIn(question.prompt)),
    ];
    for (final question in questions) {
      unusedTermIds.removeAll(question.promptTerms.map((term) => term.termId));
    }
    final output = file(manifest.outputFilePath(section));
    await output.parent.create(recursive: true);

    await output.writeAsString(
      '${encoder.convert(questions.map(QuestionJsonCodec.encode).toList())}\n',
    );
    unmatchedCodes.removeAll(questions.map((question) => question.code));
    questionCounts[manifest.outputFilePath(section)] = questions.length;
  }

  return QuestionBankCompilation(
    questionCounts: questionCounts,
    unmatchedCodes: unmatchedCodes.toList()..sort(),
    glossaryTermCount: entries.length,
    unusedTermIds: unusedTermIds.toList()..sort(),
  );
}

Question _withPromptTerms(Question question, List<QuestionTerm> promptTerms) {
  if (promptTerms.isEmpty) {
    return question;
  }
  return Question(
    code: question.code,
    section: question.section,
    prompt: question.prompt,
    answers: question.answers,
    correctOption: question.correctOption,
    reference: question.reference,
    doctrinalReference: question.doctrinalReference,
    shuffleable: question.shuffleable,
    promptTerms: promptTerms,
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
  if (manifest.hasGlossary) {
    stdout.writeln(
      'Wrote ${compilation.glossaryTermCount} glossary terms to '
      '${manifest.glossaryOutputPath}',
    );
  }
  if (compilation.unusedTermIds.isNotEmpty) {
    stderr.writeln(
      'Warning: ${compilation.unusedTermIds.length} glossary term(s) appear in '
      'no question: ${compilation.unusedTermIds.join(', ')}',
    );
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
    this.glossaryTermCount = 0,
    this.unusedTermIds = const [],
  });

  /// The number of questions written to each file.
  final Map<String, int> questionCounts;

  /// Non-shuffleable codes that match no question. Probably mistakes.
  final List<String> unmatchedCodes;

  /// The number of terms written to the glossary.
  final int glossaryTermCount;

  /// Glossary terms that no question contains: drafted ahead of their
  /// aliases, or a mistake.
  final List<String> unusedTermIds;
}

Future<Set<String>> _readCodes(File file) async {
  if (!file.existsSync()) {
    return {};
  }

  return readContentLines(await file.readAsString()).toSet();
}
