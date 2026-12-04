---
status: active
updated: 2026-12-03
issue: none yet (not opened on purpose; open one per item once approved)
---

# Plan: past simulacros in the history

A user asked to see their past simulacros in the history. Today the history
lists one row per answered question, so the only trace of a simulacro is 30
loose rows mixed with practice answers. Its result ("Resultado del simulacro")
disappears as soon as the user leaves the summary page.

This plan saves each finished simulacro and adds a "Simulacros" tab to the
history. From that tab, the user can reopen a result and study from it.

## 1. Goals and non-goals

Goals:

- Every simulacro the user **finishes** is saved and listed in the history,
  newest first, with its score, date and time taken.
- Tapping a past simulacro reopens the same result page that the user saw when
  they finished it.
- Past results help the user study, not just look back: practise the questions
  they got wrong, or retake the same exam (phase 2).
- The user can see whether they are improving (phase 3).
- Later (H03): each result says "Aprobado" or "Suspendido". The product owner
  decided on 2026-12-02 to leave this out of the first version, so phase 1
  shows the score only.
- Works the same in every app (ADR 0007). Nothing here asks which product is
  running.

Non-goals:

- **Recovering simulacros taken before this ships.** That is not possible. Each
  stored attempt (`QuestionAttemptRecords`) is one answer with no session, so
  nothing says which answers belonged to which simulacro. Unanswered questions
  were never stored at all. The empty state copy says this plainly (§3).
- Saving abandoned simulacros. Leaving one already warns "Perderás el progreso
  de este intento", and a half-done exam score would mislead. Their individual
  answers keep counting towards progress, as they do today.
- Sync, export or sharing. The app stays offline.

## 2. What exists today

| Piece | Where | Relevance |
| --- | --- | --- |
| Answer history (one row per attempt, grouped by day, paged) | [`history/`](../packages/quiz_app/lib/src/history/) | Becomes the "Respuestas" tab unchanged |
| Every answer is written immediately, also in simulacros | [`PracticeBloc._onAnswerPressed`](../packages/quiz_app/lib/src/practice/bloc/practice_bloc.dart) | Simulacro attempts already feed progress (ADR 0002) |
| Frozen result of a session | [`PracticeSummary`](../packages/quiz_app/lib/src/practice/summary/practice_summary.dart) | What we persist. `PracticeBloc` freezes it on finish (P02) and then nothing keeps it |
| Result page | [`PracticeSummaryPage`](../packages/quiz_app/lib/src/practice/summary/practice_summary_page.dart) | Already has `PracticeSummaryReturnDestination.answerHistory` and the string `backToAnswerHistory`, which nothing uses yet |
| Exam rules | [`ExamSpecification`](../packages/quiz_questions/lib/src/exams/exam_specification.dart) | `id`, `questionCount`, `draw`, `timeLimit`, `scoring`, `feedback`. **No passing score.** The result page hard-codes `scoreRatio >= 0.5` to choose its icon |
| Schema | [`quiz_database.dart`](../packages/quiz_persistence/lib/src/database/quiz_database.dart) | Version 1, two tables, no migration code or schema dumps yet |

## 3. UX

### History screen

The history (the clock icon on home) gets a segmented control under the app
bar with two tabs: **Simulacros** | **Respuestas**.

- "Respuestas" is today's list, unchanged in phase 1.
- It opens on "Simulacros", because that is what the user asked for and it is
  the higher-level view. See open question Q1.

### Simulacro list

One card per finished simulacro, newest first, paged like the answer history.

```text
┌──────────────────────────────────────────────┐
│ 2 dic 2026, 18:40                            │
│ 24/30 (80%)                                  │
│ Tiempo empleado: 24:13                     › │
└──────────────────────────────────────────────┘
```

- The score reuses the existing `scorePill` string.
- Dates and times use [`HistoryDateTimeFormat`](../packages/quiz_app/lib/src/history/history_date_time_format.dart).
- No "Aprobado" / "Suspendido" badge in phase 1. H03 adds it at the top right
  of the card, and only for exams that define a passing criterion.
- An app with more than one `ExamSpecification` also shows which exam it was.
  Both apps have one today (`id: 'simulacro'`), so this is hidden for now.

### Opening a past result

Tapping a card pushes `PracticeSummaryPage` with
`returnDestination: answerHistory`, so its button reads "Volver al historial".
The page is the same one shown when the simulacro finished, rebuilt from the
saved record.

If a saved question code is no longer in the bank, its row shows "Pregunta no
disponible" (an existing string) with its code. That row stays in the score,
because the score is frozen (§4).

### Empty state

```text
        (icon)
Aún no has terminado ningún simulacro.
Los que termines a partir de ahora aparecerán aquí.

        [ Hacer un simulacro ]
```

"A partir de ahora" matters: users who took simulacros before the update would
otherwise think the app lost them. The button starts a simulacro, just like the
one on home.

### After finishing a simulacro

The result page shows as it does today. If saving fails, the page still shows
and a snackbar says "No se pudo guardar el simulacro en el historial." A storage
error never hides a result the user just earned.

### Phase 2: studying from a result

The result page, reached from the history or right after finishing, gets two
actions under the question list:

- **Repasar falladas**: practise the incorrect and unanswered questions from
  that simulacro.
- **Repetir simulacro**: the same questions in a new simulacro, with answers
  shuffled according to settings.

### Phase 3: progress and less noise

- A trend chart above the list shows the score of the last 10 simulacros, with
  a line at the passing score once H03 exists. Load the `dataviz` skill
  before drawing it.
- In "Respuestas", answers from one simulacro fold into a single expandable row
  ("Simulacro · 24/30 (80%)") instead of 30 loose rows. A "Solo falladas" filter
  narrows the list.

### Draft copy (Spanish, for `app_es.arb`)

| Key (proposal) | Text |
| --- | --- |
| `historyExamsTab` | Simulacros |
| `historyAnswersTab` | Respuestas |
| `examHistoryEmpty` | Aún no has terminado ningún simulacro. Los que termines a partir de ahora aparecerán aquí. |
| `examHistoryStartExam` | Hacer un simulacro |
| `examHistoryLoadFailure` | No se pudo cargar el historial de simulacros. |
| `examResultSaveFailure` | No se pudo guardar el simulacro en el historial. |
| `practiceSummaryReviewIncorrect` (phase 2) | Repasar falladas |
| `practiceSummaryRetakeExam` (phase 2) | Repetir simulacro |
| `examResultPassed` / `examResultFailed` (H03, later) | Aprobado / Suspendido |

## 4. Data and architecture

### Schema version 2

Two new tables and one new column, in **one** migration, so phase 3 needs no
second schema change.

```dart
class ExamResultRecords extends Table {
  IntColumn get id => integer()();                 // see "Session identity"
  TextColumn get bankId => text()();
  TextColumn get examId => text()();               // ExamSpecification.id
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime()();
  IntColumn get elapsedMilliseconds => integer()();
  IntColumn get correctCount => integer()();
  IntColumn get incorrectCount => integer()();
  IntColumn get unansweredCount => integer()();
  RealColumn get scoreRatio => real()();           // frozen, as shown
  BoolColumn get passed => boolean().nullable()(); // always null until H03

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ExamResultQuestionRecords extends Table {
  IntColumn get examResultId => integer().references(ExamResultRecords, #id)();
  IntColumn get position => integer()();
  TextColumn get questionCode => text()();
  TextColumn get section => text()();
  TextColumn get selectedOption => text().withLength(min: 1, max: 1).nullable()();
  TextColumn get correctOption => text().withLength(min: 1, max: 1)();

  @override
  Set<Column<Object>> get primaryKey => {examResultId, position};
}

// QuestionAttemptRecords gains:
IntColumn get examSessionId => integer().nullable()();
```

Decisions:

- **Store codes, not text.** The page rebuilds questions from the bank by code,
  and question codes are already stable stored data. `correctOption` and
  `section` are copied, as in `QuestionAttemptRecords`, so a result still
  scores and groups correctly if a question later leaves the bank.
- **Freeze the score.** `scoreRatio` is stored as it was shown. A later change
  to `ExamScoring` must not rewrite past results.
- **Reserve `passed` now.** The column exists in v2 but phase 1 always writes
  null, so H03 needs no second migration. H03 decides what results saved before
  it show: no badge, or a badge computed from their stored counts with the new
  criterion. The counts are enough to do either.
- **Session identity.** When a simulacro starts, the app picks its id: the
  start time in microseconds since epoch. Only one simulacro runs at a time on
  one device, so this is unique without a UUID dependency. Each attempt written
  during the simulacro carries it in `examSessionId`. The result row is written
  only on finish, in one transaction with its question rows.
  - An abandoned simulacro leaves attempts whose `examSessionId` matches no
    result. Phase 3 shows them as ordinary answers.
  - There are no "in progress" rows, so nothing needs cleaning up after a crash.
  - Rejected alternative: inserting the result row at start and updating it on
    finish. That needs cleanup for abandoned and crashed sessions, for no
    benefit.
- **Migration.** Going from v1 to v2 creates the two tables and adds the
  nullable column. Existing attempts keep `examSessionId = null`.
  - This is the repo's first migration. P01 already dumped v1 and set up the
    tests. Follow "Schema dumps and migrations" in the
    [quiz_persistence README](../packages/quiz_persistence/README.md):
    `tool/regen.sh` dumps v2 and generates the `stepByStep` helper, and
    `migration_test.dart` already checks the upgrade from v1.
  - Also add a data test there: attempts and progress written at v1 survive
    the upgrade unchanged.
  - If the app is still unreleased when this lands, the migration is still
    written. It is cheap, and it exercises the path the next change will need.

### Store API (`quiz_persistence`)

Extend `QuestionProgressStore` rather than adding a second store. Results,
attempts and progress live in one database, and "Reiniciar progreso" must
clear all of them in one transaction.

```dart
/// Atomically saves a finished exam and its questions.
Future<void> recordExamResult(ExamResultRecord result);

/// Emits a bounded, newest-first prefix of saved exams on subscription
/// and on observed changes. Same contract as [watchAnswerHistory].
Stream<ExamResultHistoryPage> watchExamResults({required int limit});

/// Loads one saved exam with its questions, or null if it was cleared.
Future<ExamResultRecord?> loadExamResult(int id);
```

- `recordAnswer` takes the optional `examSessionId` through
  `QuestionAnswerRecord`.
- `clear()` deletes results too.
- The fake in `packages/quiz_app_test/lib/src/fakes/` implements the same
  contracts.
- Like everything else in the store, this is scoped to `bankId`.
- New public models (`ExamResultRecord`, `ExamResultQuestionRecord`,
  `ExamResultHistoryPage`) go in `lib/src/models/`. No Drift types are exported.

### App (`quiz_app`)

- **Saving.** Since P02, `PracticeBloc` freezes the summary on
  `PracticeFinishRequested` (`PracticeLoaded.summary`), and the view only
  navigates. H02 adds the write to that handler:
  1. It writes the result for simulacro sessions (`config.exam != null`)
     before it emits the summary.
  2. A failed write still emits the summary and reports the failure for the
     snackbar.
- **Rebuilding a summary.** Since P03, `PracticeSummary` is built from plain
  data (questions, selected options, elapsed time, scoring), and
  `PracticeSummary.fromSession` freezes a live session. H04 still needs two
  things:
  - Missing questions are represented explicitly, so the page can show
    "Pregunta no disponible". Today the page needs a full `Question` for every
    row.
  - The frozen `scoreRatio` is shown instead of recomputing it.
- **History.**
  - `history/` gains a small `ExamHistoryBloc`, with the same loading, empty,
    failure and paged states as `AnswerHistoryBloc`, plus an
    `exam_history_list.dart` widget.
  - `AnswerHistoryView` becomes the tabbed screen.
  - Keep the two blocs separate, so each tab loads and fails on its own.
- **Passing criterion (H03, later).** A new sealed type in `quiz_questions`
  (pure Dart), like `ExamScoring` and `ExamTimeLimit`, not a plain number:

  ```dart
  sealed class ExamPassingCriterion { … }
  final class NoExamPassingCriterion extends ExamPassingCriterion { … } // default
  final class MinimumScoreExamPassingCriterion extends ExamPassingCriterion {
    final double minimumScoreRatio;
  }
  ```

  - `ExamSpecification.passingCriterion` defaults to `NoExamPassingCriterion`.
    Each bank sets its own criterion.
  - Stricter real exam rules (a minimum per part, a maximum number of errors)
    become new variants later.
  - When it lands, the result page header uses it instead of the hard-coded
    `scoreRatio >= 0.5`. Until then that check stays as it is.
  - Phase 1 does not touch `ExamSpecification`.
- **Phase 2 sessions.**
  - "Repetir simulacro" is `PracticeSessionConfiguration.simulacro` with a source that
    returns a fixed list of questions.
  - "Repasar falladas" needs a session over a fixed list that ends when every
    question has been answered correctly. The existing review mode does not fit:
    it selects by lifetime eligibility, and ADR 0002 makes mastery sticky, so a
    question that was right once and wrong in this exam would be left out.
  - This is a new `PracticeMode` with an explicit completion policy
    (ADR 0003), designed in its own issue.
- **Components.** The result card and the trend chart start as `quiz_app`
  widgets. Move either to `ui_kit` (style class plus story, ADR 0006) only if a
  second screen needs it.

## 5. Items and order

| ID | Item | Phase | Depends on |
| --- | --- | --- | --- |
| P01 | Drift migration setup: v1 schema dump, `migration_test.dart`, `regen.sh` and hook (done) | prep | — |
| P02 | `PracticeBloc` owns the session clock and freezes the summary on `PracticeFinishRequested` (done) | prep | — |
| P03 | `PracticeSummary` from plain data, plus `PracticeSummary.fromSession` (done) | prep | — |
| H01 | Schema v2, migration and its data test, store API, fake (done) | 1 | P01 |
| H02 | Save the result on finish, with `examSessionId` on attempts and the snackbar on failure (done) | 1 | H01, P02 |
| H04 | History tabs, simulacro list, empty state, reopen a result (missing questions, frozen score) (done) | 1 | H01, H02, P03 |
| H05 | "Repetir simulacro" and "Repasar falladas" (`PracticeMode.mistakeReview`, ADR 0001 and 0003) (done) | 2 | H04 |
| H06 | Score trend chart (done) | 3 | H04 (H03 adds the passing line) |
| H07 | Fold simulacro answers in "Respuestas", plus the "Solo falladas" filter (done) | 3 | H02 |
| H03 | `ExamPassingCriterion` in `ExamSpecification`, banks' criteria, "Aprobado" / "Suspendido" on the result page and the cards | later | H04, Q2 |

H01 touches the Drift schema and H02, H04 and H05 touch `app_es.arb`. Both are
shared hotspots, so keep those edits small and rebase often.

Everything but H03 was implemented on 2026-12-03. The plan stays `active`
until H03 lands (or is dropped). Two points changed while implementing:

- The store API keeps a result apart from its questions:
  `recordExamResult(result, questions:)`, `loadExamResults`,
  `watchExamResults`, `loadExamResultQuestions` and `loadExamResultsByIds`,
  instead of one `loadExamResult` with its questions.
- The history uses a `TabBar` in the app bar rather than a segmented control.

Each item, in the same change:

- tests (store contract and migration tests, bloc tests, and a `QuizAppRobot`
  flow "finish a simulacro → history → reopen it");
- screenshots before and after (`tool/agent/screenshots.sh`);
- a line in [docs/decisions/log.md](../docs/decisions/log.md) for:
  - abandoned simulacros not being saved;
  - frozen scores;
  - session ids taken from the start time.

## 6. Open questions for the product owner

- **Q1.** Should the history open on "Simulacros" (recommended, since it is
  what was asked for) or stay on "Respuestas"?
- **Q2.** What is the passing criterion for each product's simulacro? Only
  needed for H03. It does not block phases 1–3.
- **Q3.** Should "Reiniciar progreso" also delete saved simulacros?
  (Recommended: yes. One reset means a clean start, and keeping exam scores for
  questions whose progress is gone would be confusing. If yes, the
  confirmation "Se borrarán tus respuestas y estadísticas." should also
  mention simulacros.)
- **Q4.** Is a shortcut on home ("Último simulacro: 24/30") wanted? It is not
  in this plan.
