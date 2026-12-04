import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 5, 10);

Future<void> _prestamo(AppDatabase db, LanaRepositorio repo) async {
  await crearCuenta(db, 'Débito', TipoCuenta.debito);
  await repo.crearPrestamo(
    nombre: 'Coche',
    saldoActual: 100000,
    pagoMensual: 50000,
    diaLimite: 10,
  );
}

Future<void> _pagar(WidgetTester tester, String monto) async {
  await tester.tap(find.text('Compromisos'));
  await asentar(tester);
  await tester.tap(find.text('Pagar'));
  await asentar(tester);
  await tester.enterText(find.byKey(const Key('montoPago')), monto);
  await tester.tap(find.text('Pagar').last);
  await asentar(tester);
}

void main() {
  testWidgets('programa el aviso del día de corte', (tester) async {
    final notificador = NotificadorDePrueba();
    await abrirLana(
      tester,
      hoy: _hoy,
      notificador: notificador,
      preparar: (db, repo) async {
        await repo.crearTarjeta(
          nombre: 'Visa',
          saldoActual: 0,
          pagoMinimo: 0,
          diaLimite: 28,
          diaCorte: 12,
        );
      },
    );
    final corte = notificador.ultimo.singleWhere(
      (r) => r.titulo == 'Hoy es el corte de Visa',
    );
    expect(corte.cuando, DateTime(2026, 12, 12, 9));
  });

  testWidgets('liquidar un préstamo te felicita', (tester) async {
    await abrirLana(tester, hoy: _hoy, preparar: _prestamo);
    await _pagar(tester, '1000');

    expect(find.text('¡Liquidaste Coche!'), findsOneWidget);
    expect(find.text('Ya no debes nada de esta deuda.'), findsOneWidget);

    await tester.tap(find.text('Listo'));
    await asentar(tester);
    expect(find.text('¡Liquidaste Coche!'), findsNothing);
    // La lista ya se actualizó.
    expect(find.text('Sin compromisos'), findsOneWidget);
  });

  testWidgets('pagar de más también la liquida', (tester) async {
    await abrirLana(tester, hoy: _hoy, preparar: _prestamo);
    await _pagar(tester, '1200');
    expect(find.text('¡Liquidaste Coche!'), findsOneWidget);
  });

  testWidgets('liquidar una tarjeta también te felicita', (tester) async {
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
    await _pagar(tester, '3000');
    expect(find.text('¡Liquidaste Visa!'), findsOneWidget);
  });

  testWidgets('un pago parcial no felicita', (tester) async {
    await abrirLana(tester, hoy: _hoy, preparar: _prestamo);
    await _pagar(tester, '999.99');
    expect(find.textContaining('Liquidaste'), findsNothing);
  });

  testWidgets('pagar un gasto fijo no felicita', (tester) async {
    await abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await crearCuenta(db, 'Débito', TipoCuenta.debito);
        await repo.crearGastoFijo(nombre: 'Luz', monto: 40000, diaPago: 10);
      },
    );
    await _pagar(tester, '400');
    expect(find.textContaining('Liquidaste'), findsNothing);
  });
}
