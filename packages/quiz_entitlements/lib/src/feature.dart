/// Something an app can limit.
///
/// [id] is stored user data (the uses of each feature are saved under it).
/// Never change it after a release.
enum Feature {
  /// Starting a new simulacro of the bank's official exam, not a preset's.
  /// Resuming a paused one (ADR 0009) or retaking a finished one is not a
  /// use.
  officialExam('official_exam'),

  /// Starting a simulacro.
  simulacro('simulacro'),

  /// Creating a simulacro preset of one's own.
  customPreset('custom_preset'),

  /// Seeing every result of a question search.
  fullSearch('full_search');

  const Feature(this.id);

  final String id;
}
