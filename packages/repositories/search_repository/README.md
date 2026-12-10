# search_repository

Finds the questions and glossary terms of one bank. The repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md): its data
clients are the two indexes of [`quiz_search`](../../quiz_search/)
(`QuestionSearch`, `GlossarySearch`), which it owns and closes.

## Behavior

- A search first makes its index match the content (`indexQuestions`,
  `indexGlossary`), which is cheap once it does, so nobody searches a stale
  index. A failed indexing is forgotten and fails the search; the next search
  tries again.
- `findAllQuestionCodes` gives every match without pages, such as to draw a
  simulacro from a search (ADR 0008).
- Indexing the bank as soon as it loads is `HomeBloc`'s job: the bank is
  another repository's, and a repository may not use another.

## Ownership

`quiz_app`'s `AppDependencies` opens the index database, builds the two
indexes and this repository, closes the repository and then the database.
Tests build the real repository over `FakeQuestionSearch` and
`FakeGlossarySearch` from `quiz_app_test`.
