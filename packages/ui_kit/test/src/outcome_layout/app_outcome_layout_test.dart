import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('keeps actions fixed while long details scroll', (tester) async {
    await tester.pumpUiKit(
      const SizedBox(
        width: 320,
        height: 400,
        child: AppOutcomeLayout(
          icon: Icon(Icons.check),
          title: Text('Listo'),
          message: Text('Resultado'),
          details: SizedBox(
            height: 720,
            child: Align(alignment: Alignment.bottomLeft, child: Text('Fin')),
          ),
          primaryAction: Text('Continuar'),
          secondaryAction: Text('Salir'),
        ),
      ),
    );
    final before = tester.getTopLeft(find.text('Continuar'));
    expect(find.text('Fin').hitTestable(), findsNothing);
    await tester.drag(find.text('Resultado'), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Fin').hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(find.text('Continuar')), before);
    expect(find.text('Salir').hitTestable(), findsOneWidget);
  });
  testWidgets('keeps large actions reachable on a short page', (tester) async {
    await tester.pumpUiKit(
      const SizedBox(
        width: 260,
        height: 160,
        child: AppOutcomeLayout(
          icon: Icon(Icons.mail),
          title: Text('Correo'),
          message: Text('Enviado'),
          primaryAction: SizedBox(height: 130, child: Text('Abrir')),
          secondaryAction: Text('Reenviar'),
          style: AppOutcomeLayoutStyle(iconColor: Colors.orange),
        ),
      ),
    );
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.mail))).color,
      Colors.orange,
    );
    await tester.drag(find.text('Abrir'), const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(find.text('Reenviar').hitTestable(), findsOneWidget);
  });
}
