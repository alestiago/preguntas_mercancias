import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'quiz_app_configuration.dart';

/// Pictures an app shows in calm moments, never while answering.
///
/// Each one is optional: without it, the screen shows its icon or nothing.
/// Usually an `Image.asset` of the app's own assets.
@immutable
final class QuizAppIllustrations {
  const QuizAppIllustrations({
    this.home,
    this.emptyExamHistory,
    this.search,
    this.loadFailure,
  });

  /// Next to the progress on home.
  final Widget? home;

  /// When no simulacro has been finished yet.
  final Widget? emptyExamHistory;

  /// Before searching, and when nothing matches.
  final Widget? search;

  /// When something could not be loaded.
  final Widget? loadFailure;

  /// The app's illustrations, or none outside an app (such as a widget test
  /// that pumps one screen).
  static QuizAppIllustrations of(BuildContext context) {
    try {
      return context.read<QuizAppConfiguration>().illustrations;
    } on ProviderNotFoundException {
      return const QuizAppIllustrations();
    }
  }
}
