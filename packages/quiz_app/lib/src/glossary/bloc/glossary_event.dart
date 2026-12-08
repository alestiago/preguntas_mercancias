part of 'glossary_bloc.dart';

@immutable
sealed class GlossaryEvent {
  const GlossaryEvent();
}

/// The user typed in the search field. The search runs after a short pause;
/// an empty field shows every term again.
final class GlossaryTextChanged extends GlossaryEvent {
  const GlossaryTextChanged(this.text);

  final String text;
}

final class GlossaryMoreRequested extends GlossaryEvent {
  const GlossaryMoreRequested();
}

/// Repeats a failed search.
final class GlossaryRetried extends GlossaryEvent {
  const GlossaryRetried();
}

final class _GlossarySearchRequested extends GlossaryEvent {
  const _GlossarySearchRequested({this.afterPause = false, this.more = false});

  /// Whether to wait [GlossaryBloc.typingPause] first, so that typing a word
  /// searches once.
  final bool afterPause;

  /// Whether to load the next page after the shown results.
  final bool more;
}
