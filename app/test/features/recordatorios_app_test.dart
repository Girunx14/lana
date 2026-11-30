import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/domain/ingresos.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 5, 10);

void main() {
  testWidgets('al abrir la app programa los recordatorios', (tester) async {
    final notificador = NotificadorDePrueba();
    await abrirLana(
      tester,
      hoy: _hoy,
      notificador: notificador,
      preparar: (db, repo) async {
        await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
        await repo.crearGastoFijo(nombre: 'Luz', monto: 40000, diaPago: 10);
        await repo.crearFuenteIngreso(
          nombre: 'Sueldo',
          frecuencia: FrecuenciaIngreso.quincenal,
        );
      },
    );

    expect(notificador.programados, isNotEmpty);
    final titulos = [for (final r in notificador.ultimo) r.titulo];
    expect(titulos, contains('Vence en 3 días: Luz'));
    expect(titulos, contains('Vence mañana: Luz'));
    expect(titulos, contains('Vence hoy: Luz'));
    expect(titulos, contains('Hoy esperas tu ingreso'));
    expect(
      titulos.where((t) => t == '¿Registraste tus gastos de hoy?'),
      hasLength(7),
    );
    expect(notificador.ultimo.first.cuando, DateTime(2026, 12, 5, 21));
  });

  testWidgets('agregar un gasto fijo vuelve a programar', (tester) async {
    final notificador = NotificadorDePrueba();
    await abrirLana(tester, hoy: _hoy, notificador: notificador);
    expect(
      notificador.ultimo.any((r) => r.titulo.contains('Internet')),
      isFalse,
    );

    await tester.tap(find.text('Compromisos'));
    await asentar(tester);
    await tester.tap(find.byTooltip('Agregar gasto fijo'));
    await asentar(tester);
    await tester.enterText(find.byKey(const Key('nombre')), 'Internet');
    await tester.enterText(find.byKey(const Key('monto')), '599');
    await tester.enterText(find.byKey(const Key('dia')), '20');
    await tester.tap(find.text('Guardar'));
    await asentar(tester);

    final titulos = [for (final r in notificador.ultimo) r.titulo];
    expect(titulos, contains('Vence hoy: Internet'));
  });

  testWidgets('pagar un compromiso quita sus avisos', (tester) async {
    final notificador = NotificadorDePrueba();
    await abrirLana(
      tester,
      hoy: _hoy,
      notificador: notificador,
      preparar: (db, repo) async {
        await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
        await repo.crearGastoFijo(nombre: 'Luz', monto: 40000, diaPago: 10);
      },
    );
    expect(notificador.ultimo.any((r) => r.titulo.contains('Luz')), isTrue);

    await tester.tap(find.text('Compromisos'));
    await asentar(tester);
    await tester.tap(find.text('Pagar'));
    await asentar(tester);
    await tester.tap(find.text('Pagar').last);
    await asentar(tester);

    expect(notificador.ultimo.any((r) => r.titulo.contains('Luz')), isFalse);
  });
}
