import 'dart:io';

import 'package:quiz_questions/quiz_questions.dart';

/// Loads the compiled questions of [manifest] from disk, the way an app loads
/// them from its assets.
///
/// Paths are relative to [rootDirectory], the bank's package; by default the
/// current directory, which is the package when its tests run.
Future<QuestionCatalog> loadCompiledQuestionBank(
  QuestionBankManifest manifest, {
  Directory? rootDirectory,
}) {
  return _loaderFromDisk(manifest, rootDirectory).loadCatalog();
}

/// Loads the compiled glossary of [manifest] from disk, like
/// [loadCompiledQuestionBank].
Future<Glossary> loadCompiledGlossary(
  QuestionBankManifest manifest, {
  Directory? rootDirectory,
}) {
  return _loaderFromDisk(manifest, rootDirectory).loadGlossary();
}

QuestionBankLoader _loaderFromDisk(
  QuestionBankManifest manifest,
  Directory? rootDirectory,
) {
  final root = rootDirectory ?? Directory.current;
  final assetPrefix = 'packages/${manifest.packageName}/';

  return QuestionBankLoader(
    manifest: manifest,
    // Every asset key of the bank starts with assetPrefix.
    loadString: (key) =>
        File('${root.path}/${key.substring(assetPrefix.length)}')
            .readAsString(),
  );
}
