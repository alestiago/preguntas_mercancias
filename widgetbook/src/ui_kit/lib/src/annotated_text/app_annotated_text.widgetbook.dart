import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

const _text =
    'Según las recomendaciones de la ERC (European Resuscitation Council), '
    'durante las maniobras de RCP, ¿qué frecuencia de '
    'compresiones/ventilaciones debemos aplicar? Selecciona la correcta';

TextRange _rangeOf(String words) {
  final start = _text.indexOf(words);
  return TextRange(start: start, end: start + words.length);
}

final appAnnotatedTextComponent = WidgetbookComponent(
  name: 'AppAnnotatedText',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => const UseCaseFrame(builder: _definitionsDemo),
    ),
    WidgetbookUseCase(
      name: 'Selected',
      builder: (context) => UseCaseFrame(
        builder: (context) => _Prompt(
          child: AppAnnotatedText(
            text: _text,
            annotations: [
              AppTextAnnotation(
                range: _rangeOf('ERC'),
                onTap: () => showCallbackNotification(context, 'onTap', 'ERC'),
              ),
              AppTextAnnotation(
                range: _rangeOf('RCP'),
                onTap: () => showCallbackNotification(context, 'onTap', 'RCP'),
                selected: true,
              ),
            ],
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final spacingKind = context.knobs.object.segmented(
          label: 'Style: dot spacing',
          options: _SpacingKind.values,
          labelBuilder: (kind) => kind.name,
        );
        final spacing = switch (spacingKind) {
          _SpacingKind.gap => AppDotSpacing.gap(
            context.knobs.double.slider(
              label: 'Style: gap between dots',
              initialValue: 2,
              max: 8,
            ),
          ),
          _SpacingKind.count => AppDotSpacing.count(
            context.knobs.int.slider(
              label: 'Style: dots per line',
              initialValue: 6,
              min: 1,
              max: 20,
            ),
          ),
        };
        final underline = AppDottedUnderline(
          color: context.knobs.color(
            label: 'Style: dot color',
            initialValue: Colors.deepOrange,
          ),
          dotDiameter: context.knobs.double.slider(
            label: 'Style: dot diameter',
            initialValue: 2,
            min: 1,
            max: 6,
          ),
          spacing: spacing,
          offset: context.knobs.double.slider(
            label: 'Style: offset below the baseline',
            initialValue: 3,
            max: 8,
          ),
        );
        final style = AppAnnotatedTextStyle(
          annotationTextStyle: TextStyle(
            color: context.knobs.colorOrNull(
              label: 'Style: annotation text color',
            ),
          ),
          annotationDecoration: underline,
          selectedAnnotationDecoration: AppTextDecoration.combine([
            AppTextHighlight(
              color: context.knobs.color(
                label: 'Style: selected background color',
                initialValue: const Color(0xFFFFE0CC),
              ),
              radius: const Radius.circular(4),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            ),
            underline,
          ]),
        );

        return UseCaseFrame(
          builder: (context) => _Prompt(
            child: AppAnnotatedText(
              text: _text,
              style: style,
              annotations: [
                AppTextAnnotation(
                  range: _rangeOf('ERC'),
                  onTap: () =>
                      showCallbackNotification(context, 'onTap', 'ERC'),
                ),
                AppTextAnnotation(
                  range: _rangeOf('RCP'),
                  onTap: () =>
                      showCallbackNotification(context, 'onTap', 'RCP'),
                  selected: true,
                ),
              ],
            ),
          ),
        );
      },
    ),
  ],
);

Widget _definitionsDemo(BuildContext context) => const _DefinitionsDemo();

/// Tapping an annotation selects it and shows its definition in a sheet, as a
/// question would.
class _DefinitionsDemo extends StatefulWidget {
  const _DefinitionsDemo();

  @override
  State<_DefinitionsDemo> createState() => _DefinitionsDemoState();
}

class _DefinitionsDemoState extends State<_DefinitionsDemo> {
  static const _definitions = {
    'ERC':
        'European Resuscitation Council. Organización científica europea que '
        'publica las guías de reanimación cardiopulmonar.',
    'RCP':
        'Reanimación cardiopulmonar. Maniobras que sustituyen la respiración '
        'y la circulación de una persona en parada cardiorrespiratoria.',
  };

  String? _selected;

  Future<void> _show(String words) async {
    setState(() => _selected = words);
    await AppSheet.show<void>(
      context,
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(words, style: UiKitTheme.of(context).typography.heading),
            const SizedBox(height: AppSpacing.space8),
            Text(_definitions[words]!),
          ],
        ),
      ),
    );
    if (mounted) {
      setState(() => _selected = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Prompt(
      child: AppAnnotatedText(
        text: _text,
        annotations: [
          for (final words in _definitions.keys)
            AppTextAnnotation(
              range: _rangeOf(words),
              onTap: () => _show(words),
              selected: _selected == words,
              semanticLabel: '$words, ver definición',
            ),
        ],
      ),
    );
  }
}

/// The text style of a question's prompt.
class _Prompt extends StatelessWidget {
  const _Prompt({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return DefaultTextStyle.merge(
      style: theme.typography.heading.copyWith(color: theme.colors.onSurface),
      child: child,
    );
  }
}

enum _SpacingKind { gap, count }
