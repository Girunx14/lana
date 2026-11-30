import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/features/gasto/gasto_rapido_pantalla.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 5, 13, 30);

Future<List<Gasto>> _gastos(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.gastos).get()))!;

bool _elegido(WidgetTester tester, String key) =>
    tester.widget<ChoiceChip>(find.byKey(Key(key))).selected;

Future<void> _abrirGasto(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Registrar gasto'));
  await asentar(tester);
  expect(find.byType(GastoRapidoPantalla), findsOneWidget);
}

void main() {
  group('fecha del gasto rápido', () {
    testWidgets('por defecto es hoy', (tester) async {
      final db = await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) => crearCuenta(db, 'Débito', TipoCuenta.debito),
      );
      await _abrirGasto(tester);
      expect(_elegido(tester, 'fecha-hoy'), isTrue);
      expect(_elegido(tester, 'fecha-ayer'), isFalse);
      await tester.enterText(find.byKey(const Key('monto')), '50');
      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      expect((await _gastos(tester, db)).single.fecha, _hoy);
    });

    testWidgets('"Ayer" guarda el día anterior a la misma hora', (
      tester,
    ) async {
      final db = await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) => crearCuenta(db, 'Débito', TipoCuenta.debito),
      );
      await _abrirGasto(tester);
      await tester.enterText(find.byKey(const Key('monto')), '50');
      await tester.tap(find.byKey(const Key('fecha-ayer')));
      await asentar(tester);
      expect(_elegido(tester, 'fecha-ayer'), isTrue);
      expect(_elegido(tester, 'fecha-hoy'), isFalse);
      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      expect(
        (await _gastos(tester, db)).single.fecha,
        DateTime(2026, 12, 4, 13, 30),
      );
    });

    testWidgets('"Otra fecha" abre el calendario en español', (tester) async {
      final db = await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) => crearCuenta(db, 'Débito', TipoCuenta.debito),
      );
      await _abrirGasto(tester);
      await tester.enterText(find.byKey(const Key('monto')), '50');
      await tester.tap(find.byKey(const Key('fecha-otra')));
      await asentar(tester);
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('2'));
      await tester.tap(find.text('Aceptar'));
      await asentar(tester);

      expect(find.text('2/12'), findsOneWidget); // la etiqueta del chip
      expect(_elegido(tester, 'fecha-otra'), isTrue);
      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      expect(
        (await _gastos(tester, db)).single.fecha,
        DateTime(2026, 12, 2, 13, 30),
      );
    });

    testWidgets('cancelar el calendario deja la fecha como estaba', (
      tester,
    ) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) => crearCuenta(db, 'Débito', TipoCuenta.debito),
      );
      await _abrirGasto(tester);
      await tester.tap(find.byKey(const Key('fecha-otra')));
      await asentar(tester);
      await tester.tap(find.text('Cancelar'));
      await asentar(tester);
      expect(_elegido(tester, 'fecha-hoy'), isTrue);
      expect(find.text('Otra fecha'), findsOneWidget);
    });
  });

  group('editar un gasto desde Movimientos', () {
    late String gastoId;
    late String comida;

    Future<AppDatabase> abrir(WidgetTester tester) => abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        final deb = await crearCuenta(db, 'Débito', TipoCuenta.debito);
        await crearCuenta(db, 'Efectivo', TipoCuenta.efectivo);
        comida = await repo.crearCategoria('Antojos');
        await repo.registrarIngreso(
          monto: 500000,
          fecha: DateTime(2026, 11, 30),
          cuentaId: deb,
          nota: 'quincena',
        );
        gastoId = await repo.registrarGasto(
          monto: 12345,
          cuentaId: deb,
          categoriaId: comida,
          fecha: DateTime(2026, 12, 2, 20),
          nota: 'tacos',
        );
      },
    );

    Future<void> abrirEdicion(WidgetTester tester) async {
      await tester.tap(find.text('Movimientos'));
      await asentar(tester);
      await tester.tap(find.text('tacos'));
      await asentar(tester);
    }

    testWidgets('abre con los datos del gasto', (tester) async {
      await abrir(tester);
      await abrirEdicion(tester);

      expect(find.text('Editar gasto'), findsOneWidget);
      final monto = tester.widget<TextField>(find.byKey(const Key('monto')));
      expect(monto.controller!.text, r'$123.45');
      final nota = tester.widget<TextField>(find.byKey(const Key('nota')));
      expect(nota.controller!.text, 'tacos');
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Antojos'))
            .selected,
        isTrue,
      );
      expect(_elegido(tester, 'fecha-otra'), isTrue);
      expect(find.text('2/12'), findsOneWidget);
    });

    testWidgets('guardar actualiza el mismo gasto y vuelve a la lista', (
      tester,
    ) async {
      final db = await abrir(tester);
      await abrirEdicion(tester);

      await tester.enterText(find.byKey(const Key('monto')), '200');
      await tester.tap(find.byKey(const Key('cuenta')));
      await asentar(tester);
      await tester.tap(find.text('Efectivo').last);
      await asentar(tester);
      await tester.tap(find.byKey(const Key('fecha-ayer')));
      await asentar(tester);
      await tester.tap(find.text('Guardar'));
      await asentar(tester);

      expect(find.text('Editar gasto'), findsNothing);
      expect(find.text(r'-$200.00'), findsOneWidget);
      expect(find.text('Efectivo · 4/12'), findsOneWidget);
      final gastos = await _gastos(tester, db);
      expect(gastos, hasLength(1));
      final g = gastos.single;
      expect(g.id, gastoId);
      expect(g.monto, 20000);
      expect(g.categoriaId, comida);
      expect(g.nota, 'tacos');
      expect(g.fecha, DateTime(2026, 12, 4, 13, 30));
    });

    testWidgets('si no tocas la fecha, se queda la original', (tester) async {
      final db = await abrir(tester);
      await abrirEdicion(tester);
      await tester.enterText(find.byKey(const Key('monto')), '99');
      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      final g = (await _gastos(tester, db)).single;
      expect(g.monto, 9900);
      expect(g.fecha, DateTime(2026, 12, 2, 20));
    });

    testWidgets('monto inválido no guarda', (tester) async {
      final db = await abrir(tester);
      await abrirEdicion(tester);
      await tester.enterText(find.byKey(const Key('monto')), '0');
      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      expect(find.text('Escribe un monto válido'), findsOneWidget);
      expect((await _gastos(tester, db)).single.monto, 12345);
    });

    testWidgets('los ingresos no se abren para editar', (tester) async {
      await abrir(tester);
      await tester.tap(find.text('Movimientos'));
      await asentar(tester);
      await tester.tap(find.text('quincena'));
      await asentar(tester);
      expect(find.byType(GastoRapidoPantalla), findsNothing);
    });
  });
}
