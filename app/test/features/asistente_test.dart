import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/features/asistente/asistente_pantalla.dart';
import 'package:go_router/go_router.dart';
import 'package:lana/features/inicio/inicio_pantalla.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 15, 12);

FilledButton _boton(WidgetTester tester, String texto) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, texto));

void main() {
  testWidgets('sin cuentas, Inicio da la bienvenida', (tester) async {
    await abrirLana(tester, hoy: _hoy);
    expect(find.text('Bienvenido a lana'), findsOneWidget);
    expect(find.text('Empezar'), findsOneWidget);
    expect(
      find.text('Registra tu primer ingreso para ver cuánto puedes gastar.'),
      findsNothing,
    );
  });

  testWidgets('con cuentas no hay bienvenida', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
      },
    );
    expect(find.text('Bienvenido a lana'), findsNothing);
  });

  testWidgets('recorrido completo: cuenta, fuente, gasto fijo e ingreso', (
    tester,
  ) async {
    await abrirLana(tester, hoy: _hoy);
    await tester.tap(find.text('Empezar'));
    await asentar(tester);
    expect(find.byType(AsistentePantalla), findsOneWidget);

    // Paso 1: no deja seguir sin una cuenta de efectivo o débito.
    expect(find.text('Paso 1 de 4 · Tus cuentas'), findsOneWidget);
    expect(find.text('Todavía no tienes cuentas.'), findsOneWidget);
    expect(_boton(tester, 'Siguiente').onPressed, isNull);
    await tester.tap(find.text('Agregar cuenta'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('nombre')), 'Nómina');
    await tester.enterText(find.byKey(const Key('saldo')), '500');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);
    expect(find.text('Nómina'), findsOneWidget);
    expect(_boton(tester, 'Siguiente').onPressed, isNotNull);
    await tester.tap(find.text('Siguiente'));
    await asentar(tester);

    // Paso 2: fuentes (opcional).
    expect(find.text('Paso 2 de 4 · Tus ingresos'), findsOneWidget);
    expect(
      find.text('Sin fuentes: se supone un ingreso cada 15 días.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Agregar fuente'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('nombre')), 'Sueldo');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);
    expect(find.text('Sueldo · Quincenal (15 y último)'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await asentar(tester);

    // Paso 3: compromisos.
    expect(find.text('Paso 3 de 4 · Tus compromisos'), findsOneWidget);
    await tester.tap(find.text('Agregar gasto fijo'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('nombre')), 'Internet');
    await tester.enterText(find.byKey(const Key('monto')), '600');
    await tester.enterText(find.byKey(const Key('dia')), '20');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);
    expect(find.text('Internet'), findsOneWidget);

    // Atrás y adelante conservan lo capturado.
    await tester.tap(find.text('Atrás'));
    await asentar(tester);
    expect(find.text('Paso 2 de 4 · Tus ingresos'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await asentar(tester);
    await tester.tap(find.text('Siguiente'));
    await asentar(tester);

    // Paso 4: registrar el último ingreso termina en Inicio con el número.
    expect(find.text('Paso 4 de 4 · Tu último ingreso'), findsOneWidget);
    await tester.tap(find.text('Registrar mi último ingreso'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('monto')), '3000');
    await tester.tap(find.text('Ver reparto'));
    await asentar(tester);
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    expect(find.byType(InicioPantalla), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('libre'))).data,
      r'$2,400.00',
    );
  });

  testWidgets('"Terminar" en el último paso regresa a Inicio', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await repo.crearCuenta(nombre: 'Efectivo', tipo: TipoCuenta.efectivo);
      },
    );
    // Con cuentas no hay botón Empezar, pero la ruta sigue existiendo.
    await tester.tap(find.text('Cuentas'));
    await asentar(tester);
    await tester.tap(find.text('Inicio'));
    await asentar(tester);
    final contexto = tester.element(find.byType(InicioPantalla));
    // Abrir el asistente directamente.
    GoRouterHelper(contexto).push('/bienvenida');
    await asentar(tester);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Siguiente'));
      await asentar(tester);
    }
    await tester.tap(find.text('Terminar'));
    await asentar(tester);
    expect(find.byType(InicioPantalla), findsOneWidget);
    expect(find.byType(AsistentePantalla), findsNothing);
  });
}
