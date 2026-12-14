import 'dart:math';

import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../shared/feature_availability.dart';
import '../../shared/state/stream_watching.dart';
import '../exam_option.dart';

/// The choices of the simulacro setup screen: the official exam, the user's
/// presets and, for a search, all its matches (ADR 0008).
///
/// Starting the official exam is `Feature.officialExam`: the app's policy
/// may limit it (ADR 0012). The choices show what is left, and [claimStart]
/// spends a use. A locked option can still be chosen: the screen then offers
/// what unlocks it instead of starting it.
final class ExamSetupCubit extends Cubit<AsyncState<ExamChoices>>
    with StreamWatching {
  ExamSetupCubit({
    required this.examPresetRepository,
    required this.entitlementRepository,
    required this.studyProgressRepository,
    required this.officialExam,
    this.matchCount,
  }) : super(const AsyncState.loading());

  final ExamPresetRepository examPresetRepository;

  /// Whether the official exam may start, and spends its uses.
  final EntitlementRepository entitlementRepository;

  /// Read by the draws that favor unanswered questions or mistakes.
  final StudyProgressRepository studyProgressRepository;
  final ExamSpecification officialExam;

  /// How many questions the search matched, or null when the simulacro draws
  /// from the whole bank. Choices that ask for more are disabled.
  final int? matchCount;

  /// The choice the user made, kept when the presets change. It may name a
  /// preset that isn't listed yet, such as one just created.
  String? _chosenId;

  /// Whether the policy lets the official exam start, or null to hide it.
  FeatureAvailability? _officialExamAvailability = const FeatureAvailable();

  /// Starts watching the presets, again after a failure.
  void watch() {
    if (state is! AsyncLoading<ExamChoices>) {
      emit(const AsyncState.loading());
    }
    listenTo(
      Rx.combineLatest2(
        examPresetRepository.watchPresets(),
        entitlementRepository.watchAccess(),
        (ExamPresetList list, FeatureAccess access) => (list, access),
      ),
      onData: (value) {
        final (list, access) = value;
        _officialExamAvailability = FeatureAvailability.of(
          access.decide(Feature.officialExam),
          feature: Feature.officialExam,
        );
        emit(
          AsyncState.data(_choices(list.presets, lastUsedId: list.lastUsedId)),
        );
      },
      onError: (error) => emit(AsyncState.failure(error)),
    );
  }

  /// Spends what starting [option] costs, and returns whether it may start.
  /// Only the official exam costs a use, when the app limits it; resuming a
  /// paused simulacro never comes here (ADR 0009). When it may not, the
  /// choices already show why.
  Future<bool> claimStart(ExamOption option) async {
    if (option is! OfficialExamOption) {
      return true;
    }
    final decision = await entitlementRepository.use(Feature.officialExam);
    return decision is AllowedFeatureDecision;
  }

  /// Chooses the option [id]. An option without enough questions is ignored;
  /// a locked one is chosen, so the screen can offer what unlocks it.
  void select(String id) {
    _chosenId = id;
    if (state.valueOrNull case final current?) {
      emit(
        AsyncState.data(
          _choices(current.presets, lastUsedId: current.lastUsedId),
        ),
      );
    }
  }

  /// The questions of a simulacro of [option], drawn from [catalog] with
  /// [random].
  ///
  /// A draw that favors unanswered questions or mistakes reads the progress
  /// first. Favoring is a preference: when the progress fails to load, the
  /// failure is reported and the exam is drawn as if nothing was answered.
  Future<List<Question>> drawQuestions(
    ExamOption option,
    QuestionCatalog catalog, {
    required Random random,
  }) async {
    final exam = option.exam;
    final history = await _drawHistory(exam.draw);
    return drawExamQuestions(
      exam,
      catalog,
      random: random,
      answeredCodes: history.answeredCodes,
      mistakeCodes: history.mistakeCodes,
    );
  }

  Future<QuestionProgressSnapshot> _drawHistory(ExamDraw draw) async {
    if (draw is BalancedBySectionExamDraw) {
      return const QuestionProgressSnapshot.empty();
    }
    try {
      return await studyProgressRepository.loadSnapshot();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return const QuestionProgressSnapshot.empty();
    }
  }

  /// Remembers [option] as the last one started, for the next setup. A
  /// failure is reported but doesn't stop the simulacro.
  Future<void> recordStarted(ExamOption option) async {
    if (!option.isRemembered) {
      return;
    }
    try {
      await examPresetRepository.setLastUsedId(option.id);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  ExamChoices _choices(
    List<ExamPreset> presets, {
    required String? lastUsedId,
  }) {
    bool fits(int questionCount) {
      final count = matchCount;
      return count == null || questionCount <= count;
    }

    final options = <ExamOption>[
      if (_officialExamAvailability case final availability?)
        OfficialExamOption(
          officialExam,
          isAvailable: fits(officialExam.questionCount),
          availability: availability,
        ),
      for (final preset in presets)
        PresetOption(preset, isAvailable: fits(preset.questionCount)),
      if (matchCount case final count?)
        AllMatchesOption(officialExam: officialExam, matchCount: count),
    ];
    final selectable = {
      for (final option in options)
        if (option.isAvailable) option.id,
    };
    final startable = {
      for (final option in options)
        if (option.canStart) option.id,
    };
    // The user's choice, even a locked one, then the last one started, then
    // the first that fits. A default is never locked: the screen opens ready
    // to start. From a search, all matches is the natural default.
    final selectedId = selectable.contains(_chosenId)
        ? _chosenId
        : [
            if (matchCount == null) lastUsedId,
            if (matchCount != null) AllMatchesOption.optionId,
            ...startable,
          ].firstWhere((id) => startable.contains(id), orElse: () => null);

    return ExamChoices(
      options: options,
      selectedId: selectedId,
      presets: presets,
      lastUsedId: lastUsedId,
    );
  }
}

/// The options of the setup, and the one chosen.
@immutable
final class ExamChoices extends Equatable {
  ExamChoices({
    required Iterable<ExamOption> options,
    required this.selectedId,
    required Iterable<ExamPreset> presets,
    required this.lastUsedId,
  }) : options = List.unmodifiable(options),
       presets = List.unmodifiable(presets);

  /// In the order they are shown: the official exam first, unless the app's
  /// policy hides it.
  final List<ExamOption> options;

  /// The chosen option, or null when none is available.
  final String? selectedId;

  /// The saved presets the options came from.
  final List<ExamPreset> presets;

  /// The saved id of the last exam or preset started.
  final String? lastUsedId;

  ExamOption? get selectedOption =>
      options.where((option) => option.id == selectedId).firstOrNull;

  @override
  List<Object?> get props => [options, selectedId, presets, lastUsedId];
}
