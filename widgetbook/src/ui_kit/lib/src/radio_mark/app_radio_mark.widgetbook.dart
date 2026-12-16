import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appRadioMarkComponent = WidgetbookComponent(
  name: 'AppRadioMark',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => UseCaseFrame(
        builder: (_) => const Wrap(
          spacing: 16,
          children: [
            AppRadioMark(selected: false),
            AppRadioMark(selected: true),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Device selection',
      builder: (context) {
        final enabled = context.knobs.boolean(
          label: 'Enabled',
          initialValue: true,
        );
        return UseCaseFrame(
          builder: (_) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: _DeviceChoices(enabled: enabled),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final size = context.knobs.double.slider(
          label: 'Style: size',
          initialValue: 28,
          min: 16,
          max: 44,
        );
        final color = context.knobs.color(
          label: 'Style: color',
          initialValue: Colors.indigo,
        );
        final selected = context.knobs.boolean(
          label: 'Selected',
          initialValue: true,
        );
        return UseCaseFrame(
          builder: (_) => AppRadioMark(
            selected: selected,
            style: AppRadioMarkStyle(
              size: size,
              color: color,
              selectedColor: color,
            ),
          ),
        );
      },
    ),
  ],
);

class _DeviceChoices extends StatefulWidget {
  const _DeviceChoices({required this.enabled});
  final bool enabled;
  @override
  State<_DeviceChoices> createState() => _DeviceChoicesState();
}

class _DeviceChoicesState extends State<_DeviceChoices> {
  int selected = 1;

  @override
  Widget build(BuildContext context) {
    const devices = ['Chrome · Mac', 'iPad · iPadOS'];
    return Column(
      spacing: 12,
      children: [
        for (final (index, device) in devices.indexed)
          AppChoiceTile(
            marker: AppRadioMark(selected: index == selected),
            state: index == selected
                ? AppChoiceState.selected
                : AppChoiceState.idle,
            onTap: widget.enabled
                ? () {
                    setState(() => selected = index);
                    showCallbackNotification(context, 'onTap', device);
                  }
                : null,
            child: Text(device),
          ),
      ],
    );
  }
}
