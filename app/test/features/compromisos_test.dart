import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 5, 9);

Future<void> _irACompromisos(WidgetTester tester) async {
  await tester.tap(find.text('Compromisos'));
  await asentar(tester);
}

void main() {
  testWidgets('sin compromisos lo dice', (tester) async {
    await abrirLana(tester, hoy: _hoy);
    await _irACompromisos(tester);
    expect(find.text('Sin compromisos'), findsOneWidget);
  });

  testWidgets('secciones y detalle de cada compromiso', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await repo.crearGastoFijo(nombre: 'Renta', monto: 800000, diaPago: 1);
        await repo.crearTarjeta(
          nombre: 'Visa',
          saldoActual: 300000,
          pagoMinimo: 50000,
          diaLimite: 20,
        );
        await repo.crearPrestamo(
          nombre: 'Coche',
          saldoActual: 900000,
          pagoMensual: 45000,
          diaLimite: 10,
        );
      },
    );
    await _irACompromisos(tester);

    expect(find.text('Gastos fijos'), findsOneWidget);
    expect(find.text('Deudas'), findsOneWidget);
    expect(find.text(r'Vence 1/1 · $8,000.00'), findsOneWidget);
    expect(
      find.text(r'Vence 20/12 · Debes $3,000.00 · mínimo $500.00'),
      findsOneWidget,
    );
    expect(find.text(r'Vence 10/12 · $450.00'), findsOneWidget);
    // La tarjeta no se borra desde aquí.
    expect(find.byTooltip('Borrar Visa'), findsNothing);
    expect(find.byTooltip('Borrar Renta'), findsOneWidget);
    expect(find.byTooltip('Borrar Coche'), findsOneWidget);
  });

  testWidgets('agregar un gasto fijo', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy);
    await _irACompromisos(tester);
    await tester.tap(find.byTooltip('Agregar gasto fijo'));
    await asentar(tester);

    await tester.enterText(find.byKey(const Key('nombre')), 'Internet');
    await tester.enterText(find.byKey(const Key('monto')), '599');
    await tester.enterText(find.byKey(const Key('dia')), '15');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final g = (await tester.runAsync(
      () => db.select(db.gastosFijos).getSingle(),
    ))!;
    expect(g.nombre, 'Internet');
    expect(g.monto, 59900);
    expect(g.diaPago, 15);
    expect(find.text(r'Vence 15/12 · $599.00'), findsOneWidget);
  });

  testWidgets('agregar un préstamo', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy);
    await _irACompromisos(tester);
    await tester.tap(find.byTooltip('Agregar préstamo'));
    await asentar(tester);

    await tester.enterText(find.byKey(const Key('nombre')), 'Coche');
    await tester.enterText(find.byKey(const Key('saldo')), '90,000');
    await tester.enterText(find.byKey(const Key('monto')), '4500');
    await tester.enterText(find.byKey(const Key('dia')), '10');
    await tester.enterText(find.byKey(const Key('tasa')), '18.99');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final d = (await tester.runAsync(() => db.select(db.deudas).getSingle()))!;
    expect(d.cuentaId, isNull);
    expect(d.saldoInicial, 9000000);
    expect(d.pagoMinimo, 450000);
    expect(d.diaLimite, 10);
    expect(d.tasaAnualBp, 1899);
    expect(find.text(r'Vence 10/12 · $4,500.00'), findsOneWidget);
  });

  testWidgets('errores de captura', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy);
    await _irACompromisos(tester);
    await tester.tap(find.byTooltip('Agregar gasto fijo'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('monto')), '0');
    await tester.enterText(find.byKey(const Key('dia')), 'x');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    expect(find.text('Escribe un nombre'), findsOneWidget);
    expect(find.text('Monto inválido'), findsOneWidget);
    expect(find.text('Día inválido (1 a 31)'), findsOneWidget);
    expect(
      await tester.runAsync(() => db.select(db.gastosFijos).get()),
      isEmpty,
    );
  });

  testWidgets('pagar un gasto fijo lo marca como pagado', (tester) async {
    final db = await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await crearCuenta(db, 'Visa', TipoCuenta.tarjeta);
        await crearCuenta(db, 'Débito', TipoCuenta.debito);
        await repo.crearGastoFijo(nombre: 'Luz', monto: 40000, diaPago: 10);
      },
    );
    await _irACompromisos(tester);

    await tester.tap(find.text('Pagar'));
    await asentar(tester);
    // El monto viene prellenado y solo ofrece cuentas que no son tarjeta.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('montoPago')))
          .controller!
          .text,
      r'$400.00',
    );
    await tester.tap(find.text('Pagar').last);
    await asentar(tester);

    final g = (await tester.runAsync(() => db.select(db.gastos).getSingle()))!;
    final luz = (await tester.runAsync(
      () => db.select(db.gastosFijos).getSingle(),
    ))!;
    final deb = (await tester.runAsync(
      () => (db.select(
        db.cuentas,
      )..where((c) => c.nombre.equals('Débito'))).getSingle(),
    ))!;
    expect(g.monto, 40000);
    expect(g.gastoFijoId, luz.id);
    expect(g.cuentaId, deb.id);
    expect(g.fecha, _hoy);
    expect(find.text('Vence 10/12 · Pagado'), findsOneWidget);
    expect(find.text('Pagar'), findsNothing);
  });

  testWidgets('pagar la tarjeta baja lo que debes', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await crearCuenta(db, 'Débito', TipoCuenta.debito);
        await repo.crearTarjeta(
          nombre: 'Visa',
          saldoActual: 300000,
          pagoMinimo: 50000,
          diaLimite: 20,
        );
      },
    );
    await _irACompromisos(tester);

    await tester.tap(find.text('Pagar'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('montoPago')), '1000');
    await tester.tap(find.text('Pagar').last);
    await asentar(tester);

    expect(
      find.text(r'Vence 20/12 · Debes $2,000.00 · mínimo $0.00'),
      findsOneWidget,
    );
  });

  testWidgets('monto de pago inválido no paga', (tester) async {
    final db = await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await crearCuenta(db, 'Débito', TipoCuenta.debito);
        await repo.crearGastoFijo(nombre: 'Luz', monto: 40000, diaPago: 10);
      },
    );
    await _irACompromisos(tester);
    await tester.tap(find.text('Pagar'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('montoPago')), 'abc');
    await tester.tap(find.text('Pagar').last);
    await asentar(tester);

    expect(find.text('Escribe un monto válido'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await asentar(tester);
    expect(await tester.runAsync(() => db.select(db.gastos).get()), isEmpty);
  });

  testWidgets('borrar un gasto fijo', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await repo.crearGastoFijo(nombre: 'Gym', monto: 50000, diaPago: 5);
      },
    );
    await _irACompromisos(tester);
    await tester.tap(find.byTooltip('Borrar Gym'));
    await asentar(tester);
    await tester.tap(find.text('Borrar'));
    await asentar(tester);
    expect(find.text('Gym'), findsNothing);
    expect(find.text('Sin compromisos'), findsOneWidget);
  });
}
