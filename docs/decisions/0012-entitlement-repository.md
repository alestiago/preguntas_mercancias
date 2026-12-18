# ADR 0012: One repository for what the user may use

- Status: Accepted
- Scope: paid features: the rules each app sets, what the user bought, how
  much they used each feature, and how features ask
- Date: 2026-12-12

## Context

`quiz_entitlements` (2026-12-05) decided whether a user may use a feature
with an async `FeatureAccess` service that read two interfaces it declared:
`EntitlementRepository` (what the user owns) and `FeatureUsageRepository`
(when they used each feature). It didn't fit the four layers of ADR 0011:

- `FeatureAccess` combined two repositories, which ADR 0011 reserves for
  BLoCs, yet BLoCs would have received it as if it were a repository.
- `EntitlementsCubit`, a business-layer cubit, implemented
  `EntitlementRepository`, so the dependency ran upward: from something BLoCs
  read to a BLoC.
- What the user bought (`purchase_repository`) and what they may use were in
  different objects, though buying must change the answer at once.
- Nothing kept the uses, and no app said what it limits.

The first limit to ship: Preguntas Mercancías gives three official exams in
a lifetime, then unlimited with Premium; the SCS app keeps everything free.

## Decision

1. **`entitlement_repository` is the one repository of the domain "what the
   user may use"**: what they bought, what buying costs, the uses of limited
   features, and the developer override. It is `purchase_repository`
   renamed and extended. Affiliate codes were part of it until 2026-12-16,
   when they were removed until attribution is built (PURCHASES_PLAN C04). Features reach it like any
   repository (ADR 0011): pages hand it to BLoCs.
2. **Each app's rules are a `FeaturePolicy` in `QuizAppConfiguration`**
   (`featurePolicy`, unrestricted by default), given to the repository's
   constructor by `AppDependencies`, as `defaultExamPresets` is given to
   `ExamPresetRepository`. Features never read the policy, and never ask which
   app they are in (ADR 0007).
3. **BLoCs ask, views show.** A BLoC follows
   `EntitlementRepository.watchAccess()`, a stream of `FeatureAccess`
   values, and puts in its state a `FeatureAvailability` (available with
   the uses left, locked with the entitlement to offer, or null to hide),
   built by `FeatureAvailability.of(access, feature)`, which asks
   `decide(feature)`. Views never see a decision or a policy.
4. **`use(feature)` decides and records in one step**, one call at a time, so
   two taps can't both take the last use. Only rules that count uses (a usage
   limit, a trial) record one; an unlimited feature, including for a user
   with Premium, keeps no history.
5. **`quiz_entitlements` is pure rules**: `Feature`, `Entitlement`,
   `FeatureRule`, `FeaturePolicy`, `FeatureDecision` and the `FeatureAccess`
   value with a synchronous `decide`. It declares no repository.
6. **Uses are stored with the purchases, in shared preferences**
   (`<prefix>.feature_uses`, feature id to UTC dates), not in the quiz
   database, so "Reiniciar progreso" doesn't give the free uses back. Their
   format is stored user data.
7. **The developer override moves from `SettingsRepository` into
   `EntitlementRepository`**, under the same key, and counts only with
   `allowsOverride` (`kDebugMode`, set by `app/`). Ajustes changes it through
   `EntitlementOverrideCubit`, which the settings page creates.
8. **A use of `Feature.officialExam` is starting a new simulacro of the
   official exam from the setup screen.** Resuming a paused one (ADR 0009)
   and retaking a finished one from its summary (the same questions again)
   are not uses.
9. **A locked feature stays visible and opens `PremiumSheet`** (`premium/`).
   Its `PremiumCubit` decides what the sheet says from the policy (what the
   entitlement gives more of, and until when) and from the store (the
   price, the purchase), and the sheet closes once `watchAccess` allows the
   feature, whatever unlocked it. The sheet has the same title whatever
   feature stopped («Aprende sin límites»), and no button to close it: the
   user swipes it down or taps outside. In the simulacro setup a locked option can
   still be chosen (a default never is): the start button then asks for
   Premium, in Premium's green, and opens the sheet. Above it, the chosen
   option's free uses show with a tick for each one done ("Te quedan 2 de 3
   simulacros gratis de Examen oficial"), from `remaining` and `limit`, or
   the `limit` a denied decision carries once all are spent. While free uses
   are left, the start button is Premium's too, and starts at once. Saving a preset
   (`Feature.customPreset`), a new one or changes to one that exists, works
   the same way in its editor: every setting can be tried, the save button
   asks for Premium, and the preset is saved once it is bought. Both
   screens use one `FeatureActionButton`, so a counted, locked or bought
   action looks and behaves the same on each. Deleting a preset is never
   limited. A user who bought Premium still sees its mark on
   what it unlocks (the badge, the green button with the medal), and uses it
   without the sheet: `AllowedFeatureDecision.grantedBy` says what they own
   that allows it, and `FeatureAvailable.grantedBy` carries it to the view.
10. **Premium lasts a year from the purchase, paid once and never renewed.**
    A lifetime purchase is a promise for as long as the app exists; a year
    covers preparing an exam, a retake included. Each app's policy says how
    long each entitlement lasts (`FeaturePolicy.durations`; mercancías: 365
    days), and the sheet shows it as a breakdown: «Pagas hoy», «Premium
    hasta» the day a year from now, and «Renovación: Ninguna».
    `FeaturePolicy.endsAtFor` calculates the date for the sheet and
    the repository. The repository gives each purchase an end (`Purchase.endsAt`:
    the day it was paid plus that time, saved with it) and stops counting it
    once it has passed. For a web purchase the verified server grant supplies
    the exact expiry. Reconciliation preserves this deadline across recovery.
    The web cache is scoped to the app, bank and account. Free uses remain
    device-scoped. Opening Checkout leaves the purchase pending until a
    server sync confirms the grant. The product is a non-renewing subscription on the App
    Store and a prepaid plan on Google Play, neither of which renews.
    Ajustes says how long is left («Te quedan 365 días de Premium», «Hasta
    el 14 dic 2027.»), or when it ended (`PremiumStatusCubit`). It reads the
    purchases, not the access, so the developer override doesn't change it.

## Alternatives considered

- **Keep `FeatureAccess` as a service between the layers**: rejected. It
  keeps the cubit acting as a repository and a fifth layer nobody can place.
- **Repositories expose only raw facts and each BLoC applies the policy**:
  rejected. Every limited feature would combine purchases, uses and the
  override, and repeat the override's rule.
- **Separate access and purchase repositories**: rejected. Access needs the
  purchases, and a repository may not use another (ADR 0011). If payments
  grow (subscriptions, a web checkout), buying can become a data client of
  this repository.
- **Uses in the quiz database**: rejected. It needs a schema migration, and
  resetting progress, which clears that database's answers, would invite
  clearing the uses with them.
- **Counting a retake as a use**: rejected for now. A retake repeats the
  questions of an exam already counted. Revisit if it is abused.

## Consequences

- A new limit is a `FeaturePolicy` entry in an app, plus `use` where the use
  happens, a `FeatureAvailability` in that screen's state, and a
  `FeatureActionButton` as its main button. A new `Feature` needs its
  benefit in `premium_benefit_text.dart` and its continue label in
  `PremiumWelcomeView`. A new `Entitlement` needs its own sheet: the
  `switch` in `FeatureActionButton` doesn't compile until it has one.
- Each app picks its store client (`runQuizApp`'s `storeClient`); without
  one nothing is for sale, and a mercancías user without the developer
  override can't go past three official exams. Until `premium` exists in
  App Store Connect and the Play Console, mercancías' debug builds sell
  through `DemoStoreClient`, which charges nothing, and Android has no
  license key, so nothing is for sale there (the TODOs in
  `pm_store_client.dart`). Set up both stores before releasing the limit.
- A purchase ends by the device's clock, which the user can change. For a
  cheap product that is accepted, as the checks on the device are.
- The repository refreshes access when the next purchase ends
  (`PurchaseEndTimer`). On resume,
  `AppDependenciesOwner` calls `refreshAccess()`. Both paths refresh
  access and the receipt in Settings offline. `use` still checks the clock.
- `PurchaseCoordinator` serializes updates from the store stream and syncs.
  A late response cannot overwrite a payment received during its query or
  replace a newer applied snapshot (`DeliveryLedger`). If the transaction stream fails or
  ends, the open request resolves as unavailable and a sync checks for
  payment. A later verified payment still grants access.
- `PurchaseReconciler` preserves the original deadline on repeated undated
  restores. Only a distinct known identity establishes a new undated payment.
  The optional `transaction_id` stores the StoreKit identifier separately
  from the order number. Existing copies need no migration. StoreKit events
  must match the verified product and transaction IDs. The verified date
  determines the deadline.
- Tests: `feature_access_test.dart` (the rules), `store_entitlement_repository_test.dart`
  (access, `use`, one at a time, the override),
  `shared_preferences_entitlement_storage_test.dart` (the stored format),
  `exam_setup_cubit_test.dart` and `exam_setup_page_test.dart` (the official
  exam's free uses, and the sheet it opens), `premium_cubit_test.dart` and
  `premium_sheet_test.dart` (the sheet), and each app's configuration test
  (its policy).

## Related code

- [`quiz_entitlements/`](../../packages/quiz_entitlements/)
- [`entitlement_repository/`](../../packages/repositories/entitlement_repository/)
- [`quiz_app_configuration.dart`](../../packages/quiz_app/lib/src/app/quiz_app_configuration.dart): `featurePolicy`
- [`app_dependencies.dart`](../../packages/quiz_app/lib/src/app/app_dependencies.dart)
- [`feature_availability.dart`](../../packages/quiz_app/lib/src/shared/feature_availability.dart)
- [`exam_setup_cubit.dart`](../../packages/quiz_app/lib/src/exam_setup/cubit/exam_setup_cubit.dart)
- [`premium_sheet.dart`](../../packages/quiz_app/lib/src/premium/premium_sheet.dart) and [`premium_cubit.dart`](../../packages/quiz_app/lib/src/premium/cubit/premium_cubit.dart)
- [`entitlement_override_cubit.dart`](../../packages/quiz_app/lib/src/settings/cubit/entitlement_override_cubit.dart)
- [`pm_feature_policy.dart`](../../apps/pm_app/lib/src/pm_feature_policy.dart)
