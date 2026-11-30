import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/features/movimientos/transferencia_pantalla.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 5, 10);

Future<void> _irAMovimientos(WidgetTester tester) async {
  await tester.tap(find.text('Movimientos'));
  await asentar(tester);
}

void main() {
  testWidgets('sin movimientos lo dice', (tester) async {
    await abrirLana(tester, hoy: _hoy);
    await _irAMovimientos(tester);
    expect(find.text('Sin movimientos'), findsOneWidget);
  });

  testWidgets('lista con signo, cuenta y fecha corta', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        final deb = await crearCuenta(db, 'Débito', TipoCuenta.debito);
        final efe = await crearCuenta(db, 'Efectivo', TipoCuenta.efectivo);
        await repo.registrarIngreso(
          monto: 500000,
          fecha: DateTime(2026, 11, 30),
          cuentaId: deb,
          nota: 'quincena',
        );
        await repo.registrarTransferencia(
          monto: 100000,
          origenId: deb,
          destinoId: efe,
          fecha: DateTime(2026, 12, 1),
        );
        await repo.registrarGasto(
          monto: 12050,
          cuentaId: efe,
          fecha: DateTime(2026, 12, 2),
          nota: 'tacos',
        );
      },
    );
    await _irAMovimientos(tester);

    expect(find.text('tacos'), findsOneWidget);
    expect(find.text('Efectivo · 2/12'), findsOneWidget);
    expect(find.text(r'-$120.50'), findsOneWidget);
    expect(find.text('Transferencia'), findsOneWidget);
    expect(find.text('Débito → Efectivo · 1/12'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsOneWidget);
    expect(find.text('quincena'), findsOneWidget);
    expect(find.text(r'+$5,000.00'), findsOneWidget);
    // Del más reciente al más viejo.
    final y = [
      for (final t in ['tacos', 'Transferencia', 'quincena'])
        tester.getTopLeft(find.text(t)).dy,
    ];
    expect(y[0] < y[1] && y[1] < y[2], isTrue);
  });

  testWidgets('borrar pide confirmación y actualiza la lista', (tester) async {
    final db = await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        final deb = await crearCuenta(db, 'Débito', TipoCuenta.debito);
        await repo.registrarGasto(
          monto: 100,
          cuentaId: deb,
          fecha: DateTime(2026, 12, 2),
          nota: 'chicle',
        );
      },
    );
    await _irAMovimientos(tester);

    await tester.tap(find.byTooltip('Borrar'));
    await asentar(tester);
    await tester.tap(find.text('Cancelar'));
    await asentar(tester);
    expect(find.text('chicle'), findsOneWidget);

    await tester.tap(find.byTooltip('Borrar'));
    await asentar(tester);
    await tester.tap(find.text('Borrar'));
    await asentar(tester);
    expect(find.text('chicle'), findsNothing);
    expect(find.text('Sin movimientos'), findsOneWidget);
    final g = (await tester.runAsync(() => db.select(db.gastos).getSingle()))!;
    expect(g.deletedAt, isNotNull);
  });

  testWidgets('un gasto rápido aparece en Movimientos', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await crearCuenta(db, 'Débito', TipoCuenta.debito);
      },
    );
    await _irAMovimientos(tester); // carga la lista vacía primero
    await tester.tap(find.text('Inicio'));
    await asentar(tester);
    await tester.tap(find.byTooltip('Registrar gasto'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('monto')), '45');
    await tester.enterText(find.byKey(const Key('nota')), 'café');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);
    await _irAMovimientos(tester);

    expect(find.text('café'), findsOneWidget);
    expect(find.text(r'-$45.00'), findsOneWidget);
  });

  group('transferencia', () {
    Future<AppDatabase> abrir(WidgetTester tester) => abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await crearCuenta(db, 'Débito', TipoCuenta.debito);
        await crearCuenta(db, 'Visa', TipoCuenta.tarjeta);
        await crearCuenta(db, 'Efectivo', TipoCuenta.efectivo);
      },
    );

    testWidgets('de la primera a la segunda cuenta (sin tarjetas)', (
      tester,
    ) async {
      final db = await abrir(tester);
      await _irAMovimientos(tester);
      await tester.tap(find.byTooltip('Nueva transferencia'));
      await asentar(tester);
      expect(find.byType(TransferenciaPantalla), findsOneWidget);

      await tester.tap(find.byKey(const Key('destino')));
      await asentar(tester);
      expect(find.text('Visa'), findsNothing);
      await tester.tap(find.text('Efectivo').last);
      await asentar(tester);

      await tester.enterText(find.byKey(const Key('monto')), '500');
      await tester.enterText(find.byKey(const Key('nota')), 'cajero');
      await tester.tap(find.text('Guardar'));
      await asentar(tester);

      final t = (await tester.runAsync(
        () => db.select(db.transferencias).getSingle(),
      ))!;
      expect(t.monto, 50000);
      expect(t.fecha, _hoy);
      expect(t.nota, 'cajero');
      final repo = LanaRepositorio(db);
      final cuentas = (await tester.runAsync(
        () => db.select(db.cuentas).get(),
      ))!;
      final deb = cuentas.firstWhere((c) => c.nombre == 'Débito');
      expect(t.origenId, deb.id);
      expect(await tester.runAsync(() => repo.saldoCuenta(deb.id)), -50000);
      expect(find.text('cajero'), findsOneWidget);
    });

    testWidgets('errores: monto inválido y misma cuenta', (tester) async {
      final db = await abrir(tester);
      await _irAMovimientos(tester);
      await tester.tap(find.byTooltip('Nueva transferencia'));
      await asentar(tester);

      await tester.enterText(find.byKey(const Key('monto')), 'x');
      await tester.tap(find.byKey(const Key('destino')));
      await asentar(tester);
      await tester.tap(find.text('Débito').last);
      await asentar(tester);
      await tester.tap(find.text('Guardar'));
      await asentar(tester);

      expect(find.text('Escribe un monto válido'), findsOneWidget);
      expect(find.text('Elige cuentas distintas'), findsOneWidget);
      expect(
        await tester.runAsync(() => db.select(db.transferencias).get()),
        isEmpty,
      );
    });

    testWidgets('con menos de dos cuentas sin tarjeta, lo explica', (
      tester,
    ) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          await crearCuenta(db, 'Débito', TipoCuenta.debito);
          await crearCuenta(db, 'Visa', TipoCuenta.tarjeta);
        },
      );
      await _irAMovimientos(tester);
      await tester.tap(find.byTooltip('Nueva transferencia'));
      await asentar(tester);
      expect(
        find.text('Necesitas dos cuentas (efectivo o débito) para transferir'),
        findsOneWidget,
      );
      expect(find.text('Guardar'), findsNothing);
    });
  });
}
