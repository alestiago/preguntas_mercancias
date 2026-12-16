import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appPillComponent = WidgetbookComponent(
  name: 'AppPill',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final text = context.knobs.string(
          label: 'Text',
          initialValue: '12/30 (40%)',
        );

        return UseCaseFrame(builder: (_) => AppPill(child: Text(text)));
      },
    ),
    WidgetbookUseCase(
      name: 'With icon',
      builder: (context) {
        return UseCaseFrame(
          builder: (_) => const AppPill(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline),
                SizedBox(width: 4),
                Text('12/30 (40%)'),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Tones',
      builder: (context) => UseCaseFrame(
        builder: (context) => Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const AppPill(child: Text('Sin cuenta')),
            AppPill(
              style: AppPillStyle.success(context),
              child: const Text('Este'),
            ),
            AppPill(
              style: AppPillStyle.premium(context),
              child: const Text('Premium'),
            ),
            AppPill(
              style: AppPillStyle.warning(context),
              child: const Text('UN ÚLTIMO PASO'),
            ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppPillStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: Colors.indigo,
          ),
          textStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: text color',
              initialValue: Colors.white,
            ),
          ),
          iconColor: context.knobs.color(
            label: 'Style: icon color',
            initialValue: Colors.amber,
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppPill(
            style: style,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(Icons.star), SizedBox(width: 4), Text('3')],
            ),
          ),
        );
      },
    ),
  ],
);
