import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// At the end of a list: a button that loads more, or a loading indicator
/// while more load.
class LoadMoreButton extends StatelessWidget {
  const LoadMoreButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
    required this.label,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  /// Usually a short [Text], such as "Cargar más".
  final Widget label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Center(
        child: isLoading
            ? const AppLoadingIndicator()
            : AppButton(
                kind: AppButtonKind.secondary,
                onPressed: onPressed,
                child: label,
              ),
      ),
    );
  }
}
