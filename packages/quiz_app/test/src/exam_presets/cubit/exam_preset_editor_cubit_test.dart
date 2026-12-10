import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/shared/state/action_cubit.dart';
import 'package:quiz_app/src/exam_presets/cubit/exam_preset_editor_cubit.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

const _long = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

void main() {
  late FakeExamPresetRepository store;

  setUp(() {
    store = FakeExamPresetRepository.closedAfterTest(
      defaultPresets: const [_long],
    );
  });

  ExamPresetEditorCubit build({ExamPreset? preset}) {
    final cubit = ExamPresetEditorCubit(
      examPresetRepository: store,
      preset: preset,
      now: () => DateTime.fromMicrosecondsSinceEpoch(42),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('creates a preset with a custom id', () async {
    final cubit = build();

    final saved = await cubit.save(
      name: 'Mía',
      questionCount: 15,
      feedback: const ImmediateExamFeedback(),
    );

    const created = ExamPreset(
      id: 'custom-42',
      name: 'Mía',
      questionCount: 15,
      feedback: ImmediateExamFeedback(),
    );
    expect(saved, created);
    expect(cubit.state, ActionStatus.success);
    expect(store.presets, [_long, created]);
  });

  test('edits a preset in place, with its id', () async {
    final cubit = build(preset: _long);

    await cubit.save(
      name: 'Largo',
      questionCount: 80,
      feedback: const EndOfExamFeedback(),
    );

    expect(store.presets, [_long.copyWith(questionCount: 80)]);
  });

  test('deletes the preset being edited', () async {
    final cubit = build(preset: _long);

    expect(await cubit.delete(), isTrue);
    expect(store.presets, isEmpty);
  });

  test('a new preset has nothing to delete', () async {
    final cubit = build();

    expect(await cubit.delete(), isFalse);
    expect(cubit.state, ActionStatus.idle);
    expect(store.presets, [_long]);
  });

  test('reports a failed save and lets the user try again', () async {
    final cubit = build(preset: _long);
    store.writeError = StateError('Write failed.');

    final saved = await cubit.save(
      name: 'Largo',
      questionCount: 80,
      feedback: const EndOfExamFeedback(),
    );

    expect(saved, isNull);
    expect(cubit.state, ActionStatus.failure);
    expect(store.presets, [_long]);
  });
}
