# quiz_app: agent notes

See [README.md](README.md) for the feature map and the state conventions. Rules
agents most often get wrong:

- **No products here**: never import a `pm_*` or `scs_*` package or a question
  bank, or check which app is running. Add a property to `QuizAppConfiguration` instead (ADR 0007).
- **Paid features** (ADR 0012): an app's limits are its
  `QuizAppConfiguration.featurePolicy`. The feature's BLoC follows
  `EntitlementRepository.watchAccess()`, puts a `FeatureAvailability`
  (`shared/feature_availability.dart`) in its state, and calls `use(feature)`
  where the use happens (`ExamSetupCubit.claimStart`). Never check for
  Premium or which app this is. The action's main button is a
  `FeatureActionButton` (`premium/widgets/`): locked, it opens the sheet of
  the entitlement that unlocks it (`PremiumSheet` for Premium, chosen by an
  exhaustive `switch`, so a new `Entitlement` needs its sheet) and calls
  `onUnlocked` once unlocked; counting free uses or bought
  (`isPremiumAction`), it is Premium's `PremiumButton` and runs at once. Put
  `PremiumBadge` where `isPremiumAction`. Never open `PremiumSheet` from a
  screen yourself.
- **Exam rules**: they come from `ExamSpecification`. A new kind of draw, time
  limit or scoring is a new variant of its sealed type.
- **Session modes**: behavior comes from `PracticeSessionConfiguration`
  (`lib/src/practice/session/practice_session_configuration.dart`). Never add boolean mode
  flags. A new mode must pick an explicit completion policy (ADR 0003).
- **Eligibility vs. session status**: lifetime eligibility is
  `PracticeQuestionPolicy`. Session answer status is a separate concept (ADR 0002).
- **Answer identity**: stored and compared options are canonical. Shuffling is
  display-only through `QuestionAnswerPresentation`.
- **Async generations**: loads carry a generation number (`LoadGeneration` of
  `dart_kit`), or run in a `restartable()` handler whose emitter a newer load
  cancels (`HomeBloc`). Results from older loads are dropped on purpose. Keep
  that guard.
- **Intentional no-ops**: duplicate taps, navigation during an answer write and
  duplicate reset requests are ignored on purpose. Don't "fix" them.
- **Pages and analytics**: every page implements `AppPage` (its
  `AnalyticsScreen`) and opens through `AppNavigator`, whose routes
  `AnalyticsNavigatorObserver` counts. Never push a page with a bare
  `MaterialPageRoute`: it wouldn't be counted. Content that changes without
  navigation, like the onboarding gate's, wraps each screen in
  `AnalyticsScreenScope`. Import `analytics_repository` with `show`: its
  `OnboardingCompleted` event clashes with `SettingsBloc`'s.
- **Layers** (ADR 0011): BLoCs and Cubits receive repositories
  (`packages/repositories/`) and combine them; a page or widget reads a
  repository only to create a BLoC, and asks the BLoC. Only `lib/src/app/`
  imports a data client (`quiz_database`, `quiz_search`).
  `test/src/app/layers_test.dart` checks both. What several screens share,
  like the simulacro in progress or the glossary, is a Cubit the app
  provides (`PendingExamAttemptCubit`, `GlossaryTermsCubit`).
- **BlocListeners** are private subclasses of `BlocListener` in the file that
  uses them, named after what they react to (`_WriteFailedListener`): the
  `listenWhen` is fixed inside, and they take one callback named after the
  event (`onFailed`). Two triggers make two listeners, in a
  `MultiBlocListener`. See
  `docs/decisions/log.md` (2026-12-12).
- **Ownership**: repositories belong to `AppDependenciesOwner`. BLoCs and
  Cubits are consumers and must never close injected repositories.
- **Strings**: edit `lib/l10n/app_es.arb`, then run `fvm flutter gen-l10n`.
  Never edit `app_localizations*.dart`, and commit them with the `.arb`.
- **Keys tests find** are static members of the public widget of their file,
  next to where it uses them: `static const nextKey = ValueKey(...)`, or a
  static method for keys built from a value (`answerKey(option)`). Export the
  widget with `show` from `lib/testing.dart`, which only tests and
  `QuizAppRobot` import. Mark `@visibleForTesting` a key only this package's
  tests read; leave it off one the robot reads, since the robot lives in
  another package's `lib/`, where the annotation warns (and the gate fails).
  Declare only keys something reads; a key nothing reads stays inline.
- **A practice session on its own page** in a test:
  `tester.pumpPracticePage(session, loadQuestions: ..., progressStore: ...)`.
- **Tests**: use `package:quiz_app_test` (`pumpApp`, fakes, `QuizAppFixtures`
  and `QuizAppRobot`). Use the bank `QuizAppFixtures.questionBank`,
  which belongs to no product. Mirror `lib/` paths under `test/src/`.
- **Onboarding in app tests**: `pumpApp` defaults to an onboarded user. If you
  pass your own `FakeSettingsRepository`, set `onboardingCompleted: true` unless the
  test is about onboarding. Otherwise the app opens on onboarding, not home.
- **Onboarding never blocks**: the gate sends the user home when settings fail
  to load or the flag can't be written. Don't turn it into a hard gate.
- **Widgetbook**: a widget exported from `lib/component_library.dart` needs a
  use case in `../../widgetbook/src/quiz_app/lib/src/...` at the mirrored path.

Check: `fvm exec ../../tool/verify.sh --only quiz_app` (also include `widgetbook` if
you touched exported widgets).
