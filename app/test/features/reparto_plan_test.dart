import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 15, 12);

String _campo(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

String _libre(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('libreReparto'))).data!;

Future<String> _base(LanaRepositorio repo, {int metaFondo = 0}) async {
  final debito = await repo.crearCuenta(
    nombre: 'Débito',
    tipo: TipoCuenta.debito,
  );
  final ahorro = await repo.crearCuenta(
    nombre: 'Ahorro',
    tipo: TipoCuenta.debito,
  );
  await repo.crearFuenteIngreso(
    nombre: 'Sueldo',
    frecuencia: FrecuenciaIngreso.quincenal,
  );
  await repo.guardarAjustesPlan(
    AjustesPlan(
      paraVivir: 300000,
      metaFondo: metaFondo,
      cuentaFondoId: metaFondo > 0 ? ahorro : null,
    ),
  );
  return debito;
}

void main() {
  testWidgets('el reparto muestra el extra y el fondo, y se pueden editar', (
    tester,
  ) async {
    late String coche;
    final db = await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await _base(repo, metaFondo: 60000);
        coche = await repo.crearPrestamo(
          nombre: 'Coche',
          saldoActual: 900000,
          pagoMensual: 45000,
          diaLimite: 20,
        );
      },
    );
    await tester.tap(find.byTooltip('Registrar ingreso'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('monto')), '5000');
    await tester.tap(find.text('Ver reparto'));
    await asentar(tester);

    // 450 de pago + 950 de extra.
    expect(_campo(tester, 'asignacion-deuda:$coche'), r'$1,400.00');
    expect(find.text(r'Incluye $950.00 de pago extra'), findsOneWidget);
    expect(find.text('Fondo de emergencia'), findsOneWidget);
    expect(_campo(tester, 'asignacion-fondo'), r'$600.00');
    expect(_libre(tester), r'$3,000.00');

    await tester.enterText(find.byKey(const Key('asignacion-fondo')), 'x');
    await asentar(tester);
    expect(find.text('Monto inválido'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('asignacion-fondo')), '100');
    await asentar(tester);
    expect(_libre(tester), r'$3,500.00');

    await tester.tap(find.text('Guardar'));
    await asentar(tester);
    final asig = (await tester.runAsync(
      () => db.select(db.asignaciones).get(),
    ))!;
    expect(
      {for (final a in asig) a.tipo: a.monto},
      {
        TipoAsignacion.deuda: 140000,
        TipoAsignacion.fondo: 10000,
        TipoAsignacion.libre: 350000,
      },
    );
  });

  testWidgets('sin fondo por apartar no aparece el campo', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await _base(repo);
      },
    );
    await tester.tap(find.byTooltip('Registrar ingreso'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('monto')), '5000');
    await tester.tap(find.text('Ver reparto'));
    await asentar(tester);
    expect(find.byKey(const Key('asignacion-fondo')), findsNothing);
    expect(_libre(tester), r'$5,000.00');
  });

  group('Pagar sugiere lo apartado', () {
    Future<void> abrirPago(WidgetTester tester) async {
      await tester.tap(find.text('Pagar'));
      await asentar(tester);
    }

    testWidgets('préstamo: con extra, y lo que falte si pagas menos', (
      tester,
    ) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          final debito = await _base(repo);
          await repo.crearPrestamo(
            nombre: 'Coche',
            saldoActual: 900000,
            pagoMensual: 45000,
            diaLimite: 20,
          );
          await repo.registrarIngreso(
            monto: 500000,
            fecha: _hoy,
            cuentaId: debito,
          );
        },
      );
      await tester.tap(find.text('Compromisos'));
      await asentar(tester);
      await abrirPago(tester);
      expect(_campo(tester, 'montoPago'), r'$2,000.00');

      // Paga solo el mínimo: el extra apartado se puede seguir pagando.
      await tester.enterText(find.byKey(const Key('montoPago')), '450');
      await tester.tap(find.text('Pagar').last);
      await asentar(tester);
      await abrirPago(tester);
      expect(_campo(tester, 'montoPago'), r'$1,550.00');
      await tester.tap(find.text('Pagar').last);
      await asentar(tester);
      expect(find.text('Pagar'), findsNothing);
    });

    testWidgets('préstamo apartado a medias: sugiere el pago completo', (
      tester,
    ) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          final debito = await _base(repo);
          await repo.crearPrestamo(
            nombre: 'Coche',
            saldoActual: 900000,
            pagoMensual: 45000,
            diaLimite: 10,
          );
          await repo.registrarIngreso(
            monto: 300000,
            fecha: _hoy,
            cuentaId: debito,
          );
        },
      );
      await tester.tap(find.text('Compromisos'));
      await asentar(tester);
      await abrirPago(tester);
      expect(_campo(tester, 'montoPago'), r'$450.00');
    });

    testWidgets('tarjeta: lo apartado, no todo el saldo', (tester) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          final debito = await _base(repo);
          await repo.crearTarjeta(
            nombre: 'Visa',
            saldoActual: 300000,
            pagoMinimo: 50000,
            diaLimite: 20,
          );
          await repo.registrarIngreso(
            monto: 500000,
            fecha: _hoy,
            cuentaId: debito,
          );
        },
      );
      await tester.tap(find.text('Compromisos'));
      await asentar(tester);
      await abrirPago(tester);
      expect(_campo(tester, 'montoPago'), r'$2,000.00');
    });
  });
}
