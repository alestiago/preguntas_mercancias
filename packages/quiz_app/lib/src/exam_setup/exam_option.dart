import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../shared/feature_availability.dart';

/// One choice of the simulacro setup screen.
@immutable
sealed class ExamOption extends Equatable {
  const ExamOption({required this.isAvailable});

  /// Identifies the choice, and is saved as the last one used.
  String get id;

  /// The rules of a simulacro of this choice.
  ExamSpecification get exam;

  /// The preset name to save with the result, or null for none.
  String? get presetName;

  /// Whether there are enough questions to draw it.
  final bool isAvailable;

  /// Whether the app's policy lets the user start it (ADR 0012). Only the
  /// official exam is limited.
  FeatureAvailability get availability => const FeatureAvailable();

  /// Whether it can start: enough questions, and allowed. One with enough
  /// questions can be chosen even when locked.
  bool get canStart => isAvailable && availability is FeatureAvailable;

  /// Whether the next setup should select it again when it was last used.
  bool get isRemembered;
}

/// The bank's own exam, which users can't change.
final class OfficialExamOption extends ExamOption {
  const OfficialExamOption(
    this.exam, {
    required super.isAvailable,
    this.availability = const FeatureAvailable(),
  });

  @override
  final ExamSpecification exam;

  /// Starting it is `Feature.officialExam`, which an app may limit.
  @override
  final FeatureAvailability availability;

  @override
  String get id => exam.id;

  @override
  String? get presetName => null;

  @override
  bool get isRemembered => true;

  @override
  List<Object?> get props => [exam, isAvailable, availability];
}

/// A preset the user saved.
final class PresetOption extends ExamOption {
  const PresetOption(this.preset, {required super.isAvailable});

  final ExamPreset preset;

  @override
  String get id => preset.id;

  @override
  ExamSpecification get exam => preset.toExamSpecification();

  @override
  String? get presetName => preset.name;

  @override
  bool get isRemembered => true;

  @override
  List<Object?> get props => [preset, isAvailable];
}

/// Every question a search matched, in random order, with the other rules of
/// the bank's exam.
final class AllMatchesOption extends ExamOption {
  const AllMatchesOption({required this.officialExam, required this.matchCount})
    : super(isAvailable: matchCount > 0);

  /// Not a preset or exam id: it is never saved as the last one used.
  static const optionId = 'all-matches';

  final ExamSpecification officialExam;
  final int matchCount;

  @override
  String get id => optionId;

  @override
  ExamSpecification get exam => ExamSpecification(
    id: officialExam.id,
    questionCount: matchCount,
    draw: officialExam.draw,
    timeLimit: officialExam.timeLimit,
    scoring: officialExam.scoring,
    feedback: officialExam.feedback,
    termDefinitions: officialExam.termDefinitions,
  );

  @override
  String? get presetName => null;

  @override
  bool get isRemembered => false;

  @override
  List<Object?> get props => [officialExam, matchCount];
}
