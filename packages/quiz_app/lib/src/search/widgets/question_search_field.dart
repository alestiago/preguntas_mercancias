import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// The field of the question search, where the search is typed: an
/// [AppTextField] with a magnifying glass, like the glossary's.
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

  /// The key of the [AppTextField] inside, for tests.
  final Key? fieldKey;
  final TextEditingController controller;
  final FocusNode focusNode;

  /// Shown while the field is empty, and read as its name.
  final String hint;

  /// After the text, usually a button that clears it. The still drawings of
  /// the flight leave it out.
  final Widget? trailing;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _QuestionSearchHero(
      // What the field shows when the flight starts or ends.
      still: (context) => AppTextField.still(
        text: controller.text,
        focused: focusNode.hasFocus,
        hint: _Hint(hint),
        leading: const Icon(Icons.search),
      ),
      child: AppTextField(
        key: fieldKey,
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textInputAction: TextInputAction.search,
        semanticLabel: hint,
        hint: _Hint(hint),
        leading: const Icon(Icons.search),
        trailing: trailing,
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
    final style = AppTextFieldStyle.of(context);

    return _QuestionSearchHero(
      still: (context) => AppTextField.still(
        hint: _Hint(hint),
        leading: const Icon(Icons.search),
      ),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          // The field fills itself, which would hide the ink under it, so the
          // ink's material fills it instead.
          child: Material(
            color: style.backgroundColor,
            borderRadius: style.borderRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              borderRadius: style.borderRadius,
              child: AppTextField.still(
                hint: _Hint(hint),
                leading: const Icon(Icons.search),
                style: const AppTextFieldStyle(
                  backgroundColor: Color(0x00000000),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The hint on one line, so the field keeps its height on narrow screens.
class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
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
