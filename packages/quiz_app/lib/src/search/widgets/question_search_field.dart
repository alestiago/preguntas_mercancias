import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// The field of the question search, where the search is typed.
///
/// It flies from home's [QuestionSearchBar] as the search opens, and back as
/// it closes: both are one [Hero].
class QuestionSearchField extends StatelessWidget {
  const QuestionSearchField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.focusNode,
    required this.hint,
    this.trailing,
    this.onChanged,
  });

  /// The key of the [TextField] inside, for tests.
  final Key? fieldKey;
  final TextEditingController controller;
  final FocusNode focusNode;

  /// Shown while the field is empty.
  final String hint;

  /// After the text, usually a button that clears it. The still drawings of
  /// the flight leave it out.
  final Widget? trailing;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _QuestionSearchHero(
      // What the field shows when the flight starts or ends.
      still: (context) => _StillField(
        hint: hint,
        text: controller.text,
        focused: focusNode.hasFocus,
      ),
      child: TextField(
        key: fieldKey,
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textInputAction: TextInputAction.search,
        style: _textStyle(context),
        strutStyle: _strutStyle(context),
        decoration: _decoration(context, hint).copyWith(suffixIcon: trailing),
        onChanged: onChanged,
      ),
    );
  }
}

/// Home's bar that opens the question search: an empty
/// [QuestionSearchField], which turns into the field as the search opens.
class QuestionSearchBar extends StatelessWidget {
  const QuestionSearchBar({
    super.key,
    required this.hint,
    required this.onPressed,
  });

  /// Shown in the empty bar, such as "Buscar preguntas".
  final String hint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppLayout.controlRadius);

    return _QuestionSearchHero(
      still: (context) => _StillField(hint: hint),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          // The field fills itself, which would hide the ink under it, so the
          // ink's material fills it instead.
          child: Material(
            color: UiKitTheme.of(context).colors.surface,
            borderRadius: borderRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              borderRadius: borderRadius,
              child: _StillField(hint: hint, filled: false),
            ),
          ),
        ),
      ),
    );
  }
}

/// The field drawn without a text field: home's bar, and both ends of the
/// flight between it and the search.
class _StillField extends StatelessWidget {
  const _StillField({
    required this.hint,
    this.text = '',
    this.focused = false,
    this.filled = true,
  });

  final String hint;
  final String text;
  final bool focused;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final style = _textStyle(context);
    return InputDecorator(
      decoration: _decoration(context, hint).copyWith(filled: filled),
      isFocused: focused,
      isEmpty: text.isEmpty,
      baseStyle: style,
      child: Text(
        text,
        style: style,
        strutStyle: _strutStyle(context),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}

/// The text style of the field and of its hint, with the leading split
/// evenly, as Material gives the hint, so that capitals sit in the middle.
TextStyle _textStyle(BuildContext context) {
  return UiKitTheme.of(context).typography.body
      .copyWith(leadingDistribution: TextLeadingDistribution.even);
}

/// Places the baseline of the field's text where its hint has it.
///
/// An empty line ignores an even leading and puts its baseline a pixel
/// lower. The field aligns its hint with that baseline, so the hint would sit
/// low; a forced strut gives empty and written lines the same baseline.
StrutStyle _strutStyle(BuildContext context) {
  return StrutStyle.fromTextStyle(_textStyle(context), forceStrutHeight: true);
}

InputDecoration _decoration(BuildContext context, String hint) {
  return InputDecoration(
    hintText: hint,
    isDense: true,
    prefixIcon: const Icon(Icons.search, size: 20),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.space12,
      vertical: AppSpacing.space8 + 2,
    ),
  );
}

/// The [Hero] that both the bar and the field are.
///
/// In flight it shows neither: the text field must not be built twice. It
/// shows a still drawing of each end instead, crossfading from the bar's to
/// the field's as the search opens, and back as it closes.
class _QuestionSearchHero extends StatelessWidget {
  const _QuestionSearchHero({required this.still, required this.child});

  final WidgetBuilder still;
  final Widget child;

  static const _tag = 'question-search-field';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: _tag,
      flightShuttleBuilder: _flight,
      // The hero is this widget, so a flight can read both ends' stills.
      child: _HeroChild(hero: this),
    );
  }

  static Widget _flight(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    // Each end draws its still in its own context, for its theme.
    Widget still(BuildContext heroContext) {
      final end = ((heroContext.widget as Hero).child as _HeroChild).hero;
      return end.still(heroContext);
    }

    // Opening, the bar is where the flight starts; closing, where it ends.
    final (barContext, fieldContext) = switch (direction) {
      HeroFlightDirection.push => (fromHeroContext, toHeroContext),
      HeroFlightDirection.pop => (toHeroContext, fromHeroContext),
    };

    // The animation is the search's route: 0 on home and 1 on the search, both
    // when it opens and when it closes.
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: ReverseAnimation(animation),
            child: Align(child: still(barContext)),
          ),
          FadeTransition(
            opacity: animation,
            child: Align(child: still(fieldContext)),
          ),
        ],
      ),
    );
  }
}

class _HeroChild extends StatelessWidget {
  const _HeroChild({required this.hero});

  final _QuestionSearchHero hero;

  @override
  Widget build(BuildContext context) => hero.child;
}
