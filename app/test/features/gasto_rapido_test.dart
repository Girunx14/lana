import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';
import 'package:lana/features/gasto/gasto_rapido_pantalla.dart';
import 'package:lana/features/inicio/inicio_pantalla.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 5, 13, 30);

/// Débito (primera cuenta), Visa y un ingreso de $3,000.00 a libre.
Future<void> _datos(
  AppDatabase db,
  LanaRepositorio repo, {
  int ingreso = 300000,
}) async {
  final debito = await crearCuenta(db, 'Débito', TipoCuenta.debito);
  await crearCuenta(db, 'Visa', TipoCuenta.tarjeta);
  await db
      .into(db.fuentesIngreso)
      .insert(
        FuentesIngresoCompanion.insert(
          nombre: 'Sueldo',
          frecuencia: FrecuenciaIngreso.quincenal,
        ),
      );
  await repo.registrarIngreso(
    monto: ingreso,
    fecha: DateTime(2026, 11, 30),
    cuentaId: debito,
  );
}

Future<void> _abrirGasto(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Registrar gasto'));
  await asentar(tester);
  expect(find.byType(GastoRapidoPantalla), findsOneWidget);
}

Future<void> _elegirCuenta(WidgetTester tester, String nombre) async {
  await tester.tap(find.byKey(const Key('cuenta')));
  await asentar(tester);
  await tester.tap(find.text(nombre).last);
  await asentar(tester);
}

Future<List<Gasto>> _gastos(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.gastos).get()))!;

void main() {
  testWidgets('guarda un gasto con la primera cuenta, hoy y "Otros"', (
    tester,
  ) async {
    final db = await abrirLana(tester, hoy: _hoy, preparar: _datos);
    await _abrirGasto(tester);

    await tester.enterText(find.byKey(const Key('monto')), '123.45');
    await tester.enterText(find.byKey(const Key('nota')), '  tacos  ');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final gastos = await _gastos(tester, db);
    expect(gastos, hasLength(1));
    final g = gastos.single;
    expect(g.monto, 12345);
    expect(g.fecha, _hoy);
    expect(g.nota, 'tacos');
    final otros = await tester.runAsync(
      () => LanaRepositorio(db).idCategoriaOtros(),
    );
    expect(g.categoriaId, otros);
    final debito = await tester.runAsync(
      () => (db.select(
        db.cuentas,
      )..where((c) => c.nombre.equals('Débito'))).getSingle(),
    );
    expect(g.cuentaId, debito!.id);

    // Regresa a Inicio con el número actualizado.
    expect(find.byType(InicioPantalla), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('libre'))).data,
      r'$2,876.55',
    );
  });

  testWidgets('nota vacía se guarda como null', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy, preparar: _datos);
    await _abrirGasto(tester);

    await tester.enterText(find.byKey(const Key('monto')), '50');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    expect((await _gastos(tester, db)).single.nota, isNull);
  });

  testWidgets('monto inválido muestra error y no guarda', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy, preparar: _datos);
    await _abrirGasto(tester);

    for (final texto in ['', 'abc', '0', '1.234', '-5']) {
      await tester.enterText(find.byKey(const Key('monto')), texto);
      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      expect(
        find.text('Escribe un monto válido'),
        findsOneWidget,
        reason: texto,
      );
    }
    expect(await _gastos(tester, db), isEmpty);
    expect(find.byType(GastoRapidoPantalla), findsOneWidget);
  });

  testWidgets('guarda con la categoría y la cuenta elegidas', (tester) async {
    final db = await abrirLana(tester, hoy: _hoy, preparar: _datos);
    await _abrirGasto(tester);

    await tester.enterText(find.byKey(const Key('monto')), r'$1,000');
    await _elegirCuenta(tester, 'Visa');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Comida'));
    await asentar(tester);
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final g = (await _gastos(tester, db)).single;
    expect(g.monto, 100000);
    final comida = await tester.runAsync(
      () => (db.select(
        db.categorias,
      )..where((c) => c.nombre.equals('Comida'))).getSingle(),
    );
    final visa = await tester.runAsync(
      () => (db.select(
        db.cuentas,
      )..where((c) => c.nombre.equals('Visa'))).getSingle(),
    );
    expect(g.categoriaId, comida!.id);
    expect(g.cuentaId, visa!.id);
  });

  testWidgets('con libre en 0 o menos, pagar con tarjeta avisa que es deuda', (
    tester,
  ) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await _datos(db, repo);
        final debito = await (db.select(
          db.cuentas,
        )..where((c) => c.nombre.equals('Débito'))).getSingle();
        await repo.registrarGasto(
          monto: 300000,
          cuentaId: debito.id,
          fecha: DateTime(2026, 12, 1),
        );
      },
    );
    await _abrirGasto(tester);

    expect(find.byKey(const Key('avisoDeuda')), findsNothing);
    await _elegirCuenta(tester, 'Visa');
    expect(
      find.text('Ya no tienes libre: esto se va a deuda.'),
      findsOneWidget,
    );

    // Es solo un aviso: sí deja guardar.
    await tester.enterText(find.byKey(const Key('monto')), '10');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);
    expect(find.byType(InicioPantalla), findsOneWidget);
  });

  testWidgets('con libre positivo no hay aviso aunque sea tarjeta', (
    tester,
  ) async {
    await abrirLana(tester, hoy: _hoy, preparar: _datos);
    await _abrirGasto(tester);

    await _elegirCuenta(tester, 'Visa');
    expect(find.byKey(const Key('avisoDeuda')), findsNothing);
  });

  testWidgets('sin cuentas pide agregar una', (tester) async {
    await abrirLana(tester, hoy: _hoy);
    await _abrirGasto(tester);

    expect(find.text('Primero agrega una cuenta'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
  });
}
