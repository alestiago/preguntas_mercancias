# question_bank_repository

The content of one question bank: its questions (`QuestionCatalog`) and the
glossary their prompts link to. The repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md): it loads
both once, through a `QuestionBankLoader` or any functions that load them, and
shares a successful load with every caller. Pure Dart.

`quiz_app` provides it to the features (`RepositoryProvider`), and
`AppDependencies` owns and closes it.

## Use

```dart
final bank = QuestionBankRepository.fromLoader(
  QuestionBankLoader(manifest: manifest, loadString: rootBundle.loadString),
);
final catalog = await bank.loadCatalog(); // the glossary loads with it
final glossary = bank.glossary;           // empty until then
```
