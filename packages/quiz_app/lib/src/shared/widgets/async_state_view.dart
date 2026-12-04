import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

import 'load_failure_panel.dart';

/// Shows an [AsyncState]: a loading indicator, a failure the user can retry,
/// or what [builder] makes of the value.
class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.state,
    required this.failureMessage,
    required this.onRetry,
    required this.builder,
  });

  final AsyncState<T> state;

  /// Says what failed to load, such as "No se pudo cargar el historial".
  final Widget failureMessage;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      AsyncLoading() => const AppLoadingIndicator(),
      AsyncFailure() => LoadFailurePanel(
        message: failureMessage,
        onRetry: onRetry,
      ),
      AsyncData(:final value) => builder(context, value),
    };
  }
}
