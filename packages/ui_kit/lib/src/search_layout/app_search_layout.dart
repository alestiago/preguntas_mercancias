import 'package:flutter/material.dart' as material;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../content_frame/app_content_frame.dart';
import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// Where an [AppSearchLayout] puts its search field.
enum AppSearchLocation {
  /// [bottom] when the screen's shortest side is under
  /// [AppLayout.compactWidth] (a phone, even in landscape), [top] otherwise.
  adaptive,

  /// Above the results, inside the content width.
  top,

  /// Below the results, where a thumb reaches it: right above the keyboard
  /// while it is open, and above the system's gesture area while it is closed.
  bottom,
}

/// Results under, or over, the search field that filters them.
///
/// It lays out content, not a screen, so it works as a `Scaffold`'s body or
/// inside a tab. It follows the keyboard because the `Scaffold` above it
/// shrinks its body when the keyboard opens, so leave the scaffold's
/// `resizeToAvoidBottomInset` on.
///
/// A hairline separates the field from the results. While [isSearching], a
/// progress bar runs along it, and the previous results stay.
class AppSearchLayout extends StatelessWidget {
  const AppSearchLayout({
    super.key,
    required this.field,
    required this.child,
    this.isSearching = false,
    this.location = AppSearchLocation.adaptive,
    this.style,
  });

  /// Usually an [AppTextField] with a search icon and a button that clears it.
  final Widget field;

  /// The results. They end at the field's bar, never behind it.
  final Widget child;

  /// Whether a search runs, which shows the progress bar.
  final bool isSearching;

  final AppSearchLocation location;
  final AppSearchLayoutStyle? style;

  /// The location [location] resolves to on this screen.
  static AppSearchLocation resolve(
    BuildContext context,
    AppSearchLocation location,
  ) {
    return switch (location) {
      AppSearchLocation.adaptive =>
        MediaQuery.sizeOf(context).shortestSide < AppLayout.compactWidth
            ? AppSearchLocation.bottom
            : AppSearchLocation.top,
      AppSearchLocation.top || AppSearchLocation.bottom => location,
    };
  }

  @override
  Widget build(BuildContext context) {
    final style = AppSearchLayoutStyle.of(context).merge(this.style);
    final edge = _Edge(style: style, isSearching: isSearching);

    switch (resolve(context, location)) {
      case AppSearchLocation.top:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Bar(style: style, field: field),
            edge,
            Expanded(child: child),
          ],
        );
      case AppSearchLocation.bottom || AppSearchLocation.adaptive:
        // Below the results on screen, but read first: a screen reader
        // reaches the field without going through every result.
        return Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  sortKey: const OrdinalSortKey(1),
                  // The bar under the results keeps them clear of the
                  // system's gesture area.
                  child: MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    child: child,
                  ),
                ),
              ),
              edge,
              Semantics(
                container: true,
                sortKey: const OrdinalSortKey(0),
                child: SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  child: _Bar(style: style, field: field),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.style, required this.field});

  final AppSearchLayoutStyle style;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: style.barBackgroundColor!,
      child: AppContentFrame(
        heightFactor: 1,
        style: AppContentFrameStyle(padding: style.barPadding),
        child: field,
      ),
    );
  }
}

/// The hairline between the field's bar and the results, and the progress
/// bar that runs along it.
class _Edge extends StatelessWidget {
  const _Edge({required this.style, required this.isSearching});

  final AppSearchLayoutStyle style;
  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppLayout.hairline,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: ColoredBox(color: style.dividerColor!)),
          if (isSearching)
            // Thicker than the hairline, so it grows over the widget painted
            // before it: the bar above, or the results above.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: style.progressHeight,
              child: material.LinearProgressIndicator(
                minHeight: style.progressHeight,
                color: style.progressColor,
                backgroundColor: const Color(0x00000000),
              ),
            ),
        ],
      ),
    );
  }
}

@immutable
class AppSearchLayoutStyle {
  const AppSearchLayoutStyle({
    this.barBackgroundColor,
    this.barPadding,
    this.dividerColor,
    this.progressColor,
    this.progressHeight,
  });

  /// The style that the theme gives to every [AppSearchLayout].
  static AppSearchLayoutStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).searchLayoutStyle);
  }

  static AppSearchLayoutStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppSearchLayoutStyle(
      barBackgroundColor: colors.background,
      barPadding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
        vertical: AppSpacing.space8,
      ),
      dividerColor: colors.outline,
      progressColor: colors.accent,
      progressHeight: 2,
    );
  }

  /// Behind the field.
  final Color? barBackgroundColor;

  /// Around the field.
  final EdgeInsetsGeometry? barPadding;

  /// The hairline between the field's bar and the results.
  final Color? dividerColor;
  final Color? progressColor;
  final double? progressHeight;

  AppSearchLayoutStyle merge(AppSearchLayoutStyle? other) {
    return AppSearchLayoutStyle(
      barBackgroundColor: other?.barBackgroundColor ?? barBackgroundColor,
      barPadding: other?.barPadding ?? barPadding,
      dividerColor: other?.dividerColor ?? dividerColor,
      progressColor: other?.progressColor ?? progressColor,
      progressHeight: other?.progressHeight ?? progressHeight,
    );
  }
}
