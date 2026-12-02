import 'dart:io';

import '../banks/question_bank_loader.dart';
import '../banks/question_bank_manifest.dart';
import '../models/question_catalog.dart';

/// Loads the compiled questions of [manifest] from disk, the way an app loads
/// them from its assets.
///
/// Paths are relative to [rootDirectory], the bank's package; by default the
/// current directory, which is the package when its tests run.
Future<QuestionCatalog> loadCompiledQuestionBank(
  QuestionBankManifest manifest, {
  Directory? rootDirectory,
}) {
  final root = rootDirectory ?? Directory.current;
  final assetPrefix = 'packages/${manifest.packageName}/';

  return QuestionBankLoader(
    manifest: manifest,
    // Every key is manifest.assetKey(section), so it starts with assetPrefix.
    loadString: (key) =>
        File('${root.path}/${key.substring(assetPrefix.length)}')
            .readAsString(),
  ).loadCatalog();
}
