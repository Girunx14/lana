import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 5);

Future<void> _irACuentas(WidgetTester tester) async {
  await tester.tap(find.text('Cuentas'));
  await asentar(tester);
}

Future<void> _elegirTipo(WidgetTester tester, String tipo) async {
  await tester.tap(find.byKey(const Key('tipo')));
  await asentar(tester);
  await tester.tap(find.text(tipo).last);
  await asentar(tester);
}

void main() {
  testWidgets('sin cuentas invita a agregar la primera', (tester) async {
    await abrirLana(tester, hoy: _hoy);
    await _irACuentas(tester);
    expect(find.text('Agrega tu primera cuenta'), findsOneWidget);
  });

  testWidgets('lista cuentas con tipo y saldo; tarjeta con lo que debes', (
    tester,
  ) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await repo.crearCuenta(
          nombre: 'Nómina',
          tipo: TipoCuenta.debito,
          saldoInicial: 123456,
        );
        await repo.crearTarjeta(
          nombre: 'Visa',
          saldoActual: 50000,
          pagoMinimo: 1000,
          diaLimite: 20,
        );
      },
    );
    await _irACuentas(tester);

    expect(find.text('Nómina'), findsOneWidget);
    expect(find.text('Débito'), findsOneWidget);
    expect(find.text(r'$1,234.56'), findsOneWidget);
    expect(find.text('Visa'), findsOneWidget);
    expect(find.text('Tarjeta de crédito'), findsOneWidget);
    expect(find.text(r'Debes $500.00'), findsOneWidget);
  });

  testWidgets('agregar una cuenta de efectivo', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy);
    await _irACuentas(tester);
    await tester.tap(find.byTooltip('Agregar cuenta'));
    await asentar(tester);

    await _elegirTipo(tester, 'Efectivo');
    await tester.enterText(find.byKey(const Key('nombre')), 'Cartera');
    await tester.enterText(find.byKey(const Key('saldo')), '350');
    expect(find.byKey(const Key('diaLimite')), findsNothing);
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final c = (await tester.runAsync(() => db.select(db.cuentas).getSingle()))!;
    expect(c.nombre, 'Cartera');
    expect(c.tipo, TipoCuenta.efectivo);
    expect(c.saldoInicial, 35000);
    expect(find.text('Cartera'), findsOneWidget);
    expect(find.text(r'$350.00'), findsOneWidget);
  });

  testWidgets('saldo vacío es 0; el tipo por defecto es Débito', (
    tester,
  ) async {
    final db = await abrirLana(tester, hoy: _hoy);
    await _irACuentas(tester);
    await tester.tap(find.byTooltip('Agregar cuenta'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('nombre')), 'BBVA');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final c = (await tester.runAsync(() => db.select(db.cuentas).getSingle()))!;
    expect(c.tipo, TipoCuenta.debito);
    expect(c.saldoInicial, 0);
  });

  testWidgets('agregar una tarjeta pide sus datos de deuda', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy);
    await _irACuentas(tester);
    await tester.tap(find.byTooltip('Agregar cuenta'));
    await asentar(tester);

    await _elegirTipo(tester, 'Tarjeta de crédito');
    await tester.enterText(find.byKey(const Key('nombre')), 'Visa');
    await tester.enterText(find.byKey(const Key('saldo')), '4,500');
    await tester.enterText(find.byKey(const Key('pagoMinimo')), '300');
    await tester.enterText(find.byKey(const Key('diaLimite')), '20');
    await tester.enterText(find.byKey(const Key('diaCorte')), '3');
    await tester.enterText(find.byKey(const Key('tasa')), '45.5');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final d = (await tester.runAsync(() => db.select(db.deudas).getSingle()))!;
    expect(d.saldoInicial, 450000);
    expect(d.pagoMinimo, 30000);
    expect(d.diaLimite, 20);
    expect(d.diaCorte, 3);
    expect(d.tasaAnualBp, 4550);
    expect(find.text(r'Debes $4,500.00'), findsOneWidget);
  });

  testWidgets('errores de captura', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy);
    await _irACuentas(tester);
    await tester.tap(find.byTooltip('Agregar cuenta'));
    await asentar(tester);

    await _elegirTipo(tester, 'Tarjeta de crédito');
    await tester.enterText(find.byKey(const Key('saldo')), 'abc');
    await tester.enterText(find.byKey(const Key('diaLimite')), '32');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    expect(find.text('Escribe un nombre'), findsOneWidget);
    expect(find.text('Monto inválido'), findsOneWidget);
    expect(find.text('Día inválido (1 a 31)'), findsOneWidget);
    expect(await tester.runAsync(() => db.select(db.cuentas).get()), isEmpty);
  });

  testWidgets('borrar una cuenta pide confirmación', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await repo.crearCuenta(nombre: 'Vieja', tipo: TipoCuenta.efectivo);
      },
    );
    await _irACuentas(tester);
    await tester.tap(find.byTooltip('Borrar Vieja'));
    await asentar(tester);
    await tester.tap(find.text('Borrar'));
    await asentar(tester);
    expect(find.text('Vieja'), findsNothing);
    expect(find.text('Agrega tu primera cuenta'), findsOneWidget);
  });

  group('categorías', () {
    testWidgets('agregar y borrar; "Otros" no tiene botón de borrar', (
      tester,
    ) async {
      final db = await abrirLana(tester, hoy: _hoy);
      await _irACuentas(tester);
      await tester.tap(find.byTooltip('Categorías'));
      await asentar(tester);

      for (final c in categoriasIniciales) {
        expect(find.text(c), findsOneWidget, reason: c);
      }
      expect(find.byTooltip('Borrar Otros'), findsNothing);

      await tester.tap(find.byTooltip('Agregar categoría'));
      await asentar(tester);
      await tester.enterText(find.byKey(const Key('nombreCategoria')), 'Gatos');
      await tester.tap(find.text('Agregar'));
      await asentar(tester);
      expect(find.text('Gatos'), findsOneWidget);

      await tester.tap(find.byTooltip('Borrar Ropa'));
      await asentar(tester);
      expect(find.text('Ropa'), findsNothing);

      final activas = (await tester.runAsync(
        () => (db.select(
          db.categorias,
        )..where((c) => c.deletedAt.isNull())).get(),
      ))!;
      expect(activas.map((c) => c.nombre), contains('Gatos'));
      expect(activas.map((c) => c.nombre), isNot(contains('Ropa')));
    });
  });
}
