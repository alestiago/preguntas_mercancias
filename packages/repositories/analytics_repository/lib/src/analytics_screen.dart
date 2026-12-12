/// A screen of the apps that analytics counts each time the user sees it.
///
/// Every screen counted is here, so reviewing what is collected means reading
/// this file and `analytics_event.dart`. Dialogs and sheets are not screens:
/// what happens in them is an event.
///
/// Like event names, [id] feeds the provider's insights: renaming one splits
/// its history in two. Never change it after a release
/// (`analytics_screen_test.dart` pins them).
enum AnalyticsScreen {
  onboarding('onboarding'),
  home('home'),
  sectionSelection('section_selection'),

  /// A practice session or an exam: the same screen, told apart by the events
  /// that start them.
  practice('practice'),
  practiceSummary('practice_summary'),
  examSetup('exam_setup'),
  examResult('exam_result'),

  /// The settings a saved simulacro followed, read-only.
  examResultSettings('exam_result_settings'),
  history('history'),
  questionSearch('question_search'),
  settings('settings'),
  examPresets('exam_presets'),
  examPresetEditor('exam_preset_editor'),
  glossary('glossary'),
  questionCredits('question_credits'),

  /// What each feature allows and what the user used of it.
  featureLimits('feature_limits');

  const AnalyticsScreen(this.id);

  /// The screen's name in the provider, in snake_case.
  final String id;
}
