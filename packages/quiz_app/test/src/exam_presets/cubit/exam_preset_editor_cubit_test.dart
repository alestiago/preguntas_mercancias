import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/exam_presets/cubit/exam_preset_editor_cubit.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

const _long = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

void main() {
  late FakeExamPresetStore store;

  setUp(() {
    store = FakeExamPresetStore.closedAfterTest(defaultPresets: const [_long]);
  });

  ExamPresetEditorCubit build({ExamPreset? preset}) {
    final cubit = ExamPresetEditorCubit(
      examPresetStore: store,
      preset: preset,
      now: () => DateTime.fromMicrosecondsSinceEpoch(42),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('creates a preset with a custom id', () async {
    final cubit = build();

    await cubit.save(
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
    expect(cubit.state.status, ExamPresetEditorStatus.saved);
    expect(cubit.state.savedPreset, created);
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

    await cubit.delete();

    expect(cubit.state.status, ExamPresetEditorStatus.deleted);
    expect(store.presets, isEmpty);
  });

  test('a new preset has nothing to delete', () async {
    final cubit = build();

    await cubit.delete();

    expect(cubit.state.status, ExamPresetEditorStatus.editing);
    expect(store.presets, [_long]);
  });

  test('reports a failed save and lets the user try again', () async {
    final cubit = build(preset: _long);
    store.writeError = StateError('Write failed.');

    await cubit.save(
      name: 'Largo',
      questionCount: 80,
      feedback: const EndOfExamFeedback(),
    );

    expect(cubit.state.status, ExamPresetEditorStatus.failure);
    expect(store.presets, [_long]);
  });
}
