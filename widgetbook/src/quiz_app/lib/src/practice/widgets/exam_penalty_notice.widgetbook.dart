import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/exam_scoring_knobs.dart';
import '../../../../../support/use_case_frame.dart';

final examPenaltyNoticeComponent = WidgetbookComponent(
  name: 'ExamPenaltyNotice',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final scoring = examScoringKnobs(context);
        return UseCaseFrame(
          builder: (_) => ExamPenaltyNotice(scoring: scoring),
        );
      },
    ),
  ],
);
