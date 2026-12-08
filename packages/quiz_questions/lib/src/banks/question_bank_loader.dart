import 'dart:convert';

import '../glossary/glossary.dart';
import '../models/question.dart';
import '../models/question_catalog.dart';
import '../serialization/glossary_json_codec.dart';
import '../serialization/question_json_codec.dart';
import 'question_bank_manifest.dart';
import 'question_section.dart';

/// Reads a text file, given its key in the asset bundle.
typedef LoadString = Future<String> Function(String key);

/// Loads a bank's compiled questions.
final class QuestionBankLoader {
  const QuestionBankLoader({required this.manifest, required this.loadString});

  final QuestionBankManifest manifest;

  /// In a Flutter app, `rootBundle.loadString`.
  final LoadString loadString;

  Future<QuestionCatalog> loadCatalog() async {
    final questionsBySection = await Future.wait(
      manifest.sections.map(_loadSection),
    );
    return QuestionCatalog(questionsBySection.expand((questions) => questions));
  }

  /// The terms that the questions refer to, or [Glossary.empty] if the bank
  /// has none.
  Future<Glossary> loadGlossary() async {
    if (!manifest.hasGlossary) {
      return Glossary.empty;
    }
    final key = manifest.glossaryAssetKey;
    try {
      return await GlossaryJsonCodec.decode(jsonDecode(await loadString(key)));
    } on FormatException catch (error) {
      throw FormatException('Invalid glossary in $key: ${error.message}');
    }
  }

  Future<List<Question>> _loadSection(QuestionSection section) async {
    final key = manifest.assetKey(section);
    final json = jsonDecode(await loadString(key));
    if (json is! List<Object?>) {
      throw FormatException('Expected a list of questions in $key.');
    }

    final questions = <Question>[];
    for (final rawQuestion in json) {
      if (rawQuestion is! Map<String, Object?>) {
        throw FormatException('Expected a question object in $key.');
      }

      final question = await QuestionJsonCodec.decode(rawQuestion);
      if (question.section != section.code) {
        throw FormatException(
          'Question ${question.code} in $key has section '
          '${question.section}, not ${section.code}.',
        );
      }
      questions.add(question);
    }
    return questions;
  }
}
