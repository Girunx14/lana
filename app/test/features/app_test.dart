import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/features/gasto/gasto_rapido_pantalla.dart';
import 'package:lana/features/inicio/inicio_pantalla.dart';

import 'lana_de_prueba.dart';

void main() {
  testWidgets('arranca en Inicio con la barra inferior de 4 secciones', (
    tester,
  ) async {
    await abrirLana(tester, hoy: DateTime(2026, 12, 5));

    expect(find.byType(InicioPantalla), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final etiqueta in [
      'Inicio',
      'Movimientos',
      'Compromisos',
      'Cuentas',
    ]) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(etiqueta),
        ),
        findsOneWidget,
        reason: etiqueta,
      );
    }
  });

  testWidgets('las pestañas cambian de sección', (tester) async {
    await abrirLana(tester, hoy: DateTime(2026, 12, 5));

    await tester.tap(find.text('Cuentas'));
    await asentar(tester);
    expect(find.byTooltip('Agregar cuenta'), findsOneWidget);
    expect(find.byType(InicioPantalla), findsNothing);

    await tester.tap(find.text('Inicio'));
    await asentar(tester);
    expect(find.byType(InicioPantalla), findsOneWidget);
  });

  testWidgets('el botón + abre el gasto rápido', (tester) async {
    await abrirLana(tester, hoy: DateTime(2026, 12, 5));

    await tester.tap(find.byTooltip('Registrar gasto'));
    await asentar(tester);
    expect(find.byType(GastoRapidoPantalla), findsOneWidget);
  });

  testWidgets('tema Material 3 verde, claro y oscuro', (tester) async {
    await abrirLana(tester, hoy: DateTime(2026, 12, 5));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'lana');
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(app.theme!.useMaterial3, isTrue);
    expect(app.theme!.colorScheme.brightness, Brightness.light);
    expect(app.darkTheme!.colorScheme.brightness, Brightness.dark);
  });
}
