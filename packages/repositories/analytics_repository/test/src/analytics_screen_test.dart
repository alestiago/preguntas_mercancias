import 'package:analytics_repository/analytics_repository.dart';
import 'package:test/test.dart';

void main() {
  // Ids feed the provider's insights: a failure here means a rename split a
  // screen's history in two. Add every new screen here.
  test('every screen keeps its id', () {
    expect(
      {for (final screen in AnalyticsScreen.values) screen: screen.id},
      {
        AnalyticsScreen.onboarding: 'onboarding',
        AnalyticsScreen.home: 'home',
        AnalyticsScreen.sectionSelection: 'section_selection',
        AnalyticsScreen.practice: 'practice',
        AnalyticsScreen.practiceSummary: 'practice_summary',
        AnalyticsScreen.examSetup: 'exam_setup',
        AnalyticsScreen.examResult: 'exam_result',
        AnalyticsScreen.examResultSettings: 'exam_result_settings',
        AnalyticsScreen.history: 'history',
        AnalyticsScreen.questionSearch: 'question_search',
        AnalyticsScreen.settings: 'settings',
        AnalyticsScreen.examPresets: 'exam_presets',
        AnalyticsScreen.examPresetEditor: 'exam_preset_editor',
        AnalyticsScreen.glossary: 'glossary',
        AnalyticsScreen.questionCredits: 'question_credits',
        AnalyticsScreen.featureLimits: 'feature_limits',
      },
    );
  });
}
