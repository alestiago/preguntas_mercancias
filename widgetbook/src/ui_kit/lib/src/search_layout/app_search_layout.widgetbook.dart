import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appSearchLayoutComponent = WidgetbookComponent(
  name: 'AppSearchLayout',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final location = context.knobs.object.segmented(
          label: 'Location',
          options: AppSearchLocation.values,
          initialOption: AppSearchLocation.adaptive,
          labelBuilder: (location) => location.name,
        );
        final isSearching = context.knobs.boolean(label: 'Is searching');
        return _Frame(
          child: AppSearchLayout(
            location: location,
            isSearching: isSearching,
            field: const _Field(),
            child: const _Results(),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppSearchLayoutStyle(
          barBackgroundColor: context.knobs.color(
            label: 'Style: bar background color',
            initialValue: const Color(0xFFF7F6F2),
          ),
          dividerColor: context.knobs.color(
            label: 'Style: divider color',
            initialValue: const Color(0xFFE6E4DF),
          ),
          progressColor: context.knobs.color(
            label: 'Style: progress color',
            initialValue: Colors.indigo,
          ),
          progressHeight: context.knobs.double.slider(
            label: 'Style: progress height',
            initialValue: 2,
            min: 1,
            max: 6,
          ),
        );
        return _Frame(
          child: AppSearchLayout(
            isSearching: true,
            style: style,
            field: const _Field(),
            child: const _Results(),
          ),
        );
      },
    ),
  ],
);

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return UseCaseFrame(
      padding: EdgeInsets.zero,
      scrollable: false,
      builder: (_) => child,
    );
  }
}

class _Field extends StatelessWidget {
  const _Field();

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      semanticLabel: 'Buscar un término',
      hint: const Text('Buscar un término'),
      leading: const Icon(Icons.search),
      textInputAction: TextInputAction.search,
    );
  }
}

class _Results extends StatelessWidget {
  const _Results();

  static const _terms = [
    ('Accidente de tráfico', 'Suceso que ocurre en una vía abierta…'),
    ('Acción de regreso', 'Acción cambiaria que el tenedor de una letra…'),
    ('ACOTRAM', 'Aplicación informática gratuita del Ministerio…'),
    ('Activo no corriente', 'Parte del activo formada por los elementos…'),
    ('Acuerdo ADR', 'Acuerdo relativo al transporte internacional…'),
    ('Acuerdo ATP', 'Acuerdo sobre transportes internacionales…'),
    ('Administración concursal', 'Órgano del concurso de acreedores…'),
    ('Albarán', 'Documento que acompaña a la mercancía…'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        for (final (term, definition) in _terms)
          AppListRow(title: Text(term), subtitle: Text(definition)),
      ],
    );
  }
}
