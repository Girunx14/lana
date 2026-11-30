import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/domain/ingresos.dart';
import 'package:lana/features/ingresos/ingreso_pantalla.dart';
import 'package:lana/features/inicio/inicio_pantalla.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 15, 12);

String _texto(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

TextEditingController _campo(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).controller!;

void main() {
  group('fuentes de ingreso', () {
    testWidgets(
      'desde Cuentas: lista vacía, agregar quincenal y mensual, borrar',
      (tester) async {
        final db = await abrirLana(tester, hoy: _hoy);
        await tester.tap(find.text('Cuentas'));
        await asentar(tester);
        await tester.tap(find.byTooltip('Fuentes de ingreso'));
        await asentar(tester);
        expect(find.text('Agrega de dónde te llega dinero'), findsOneWidget);

        await tester.tap(find.byTooltip('Agregar fuente'));
        await asentar(tester);
        await tester.enterText(find.byKey(const Key('nombre')), 'Sueldo');
        await tester.enterText(find.byKey(const Key('monto')), '12,000');
        expect(
          find.byKey(const Key('dia')),
          findsNothing,
        ); // quincenal por defecto
        await tester.tap(find.text('Guardar'));
        await asentar(tester);
        expect(find.text('Sueldo'), findsOneWidget);
        expect(find.text('Quincenal (15 y último)'), findsOneWidget);

        await tester.tap(find.byTooltip('Agregar fuente'));
        await asentar(tester);
        await tester.tap(find.byKey(const Key('frecuencia')));
        await asentar(tester);
        await tester.tap(find.text('Mensual').last);
        await asentar(tester);
        await tester.enterText(find.byKey(const Key('nombre')), 'Renta cuarto');
        await tester.enterText(find.byKey(const Key('dia')), '5');
        await tester.tap(find.text('Guardar'));
        await asentar(tester);
        expect(find.text('Mensual, día 5'), findsOneWidget);

        final fuentes = (await tester.runAsync(
          () => db.select(db.fuentesIngreso).get(),
        ))!;
        expect(
          fuentes.firstWhere((f) => f.nombre == 'Sueldo').montoEstimado,
          1200000,
        );

        await tester.tap(find.byTooltip('Borrar Sueldo'));
        await asentar(tester);
        await tester.tap(find.text('Borrar'));
        await asentar(tester);
        expect(find.text('Sueldo'), findsNothing);
      },
    );

    testWidgets('irregular: "en cuántos días" se vuelve la próxima fecha', (
      tester,
    ) async {
      final db = await abrirLana(tester, hoy: _hoy);
      await tester.tap(find.text('Cuentas'));
      await asentar(tester);
      await tester.tap(find.byTooltip('Fuentes de ingreso'));
      await asentar(tester);
      await tester.tap(find.byTooltip('Agregar fuente'));
      await asentar(tester);
      await tester.tap(find.byKey(const Key('frecuencia')));
      await asentar(tester);
      await tester.tap(find.text('Irregular').last);
      await asentar(tester);
      await tester.enterText(find.byKey(const Key('nombre')), 'Ventas');
      await tester.enterText(find.byKey(const Key('dias')), '10');
      await tester.tap(find.text('Guardar'));
      await asentar(tester);

      final f = (await tester.runAsync(
        () => db.select(db.fuentesIngreso).getSingle(),
      ))!;
      expect(f.frecuencia, FrecuenciaIngreso.irregular);
      expect(f.proximaFecha, DateTime(2026, 12, 25));
      expect(find.text('Irregular, próximo 25/12'), findsOneWidget);
    });

    testWidgets('errores de captura', (tester) async {
      await abrirLana(tester, hoy: _hoy);
      await tester.tap(find.text('Cuentas'));
      await asentar(tester);
      await tester.tap(find.byTooltip('Fuentes de ingreso'));
      await asentar(tester);
      await tester.tap(find.byTooltip('Agregar fuente'));
      await asentar(tester);
      await tester.tap(find.byKey(const Key('frecuencia')));
      await asentar(tester);
      await tester.tap(find.text('Mensual').last);
      await asentar(tester);
      await tester.enterText(find.byKey(const Key('monto')), 'abc');
      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      expect(find.text('Escribe un nombre'), findsOneWidget);
      expect(find.text('Monto inválido'), findsOneWidget);
      expect(find.text('Día inválido (1 a 31)'), findsOneWidget);
    });
  });

  group('registrar ingreso', () {
    late String renta;
    late String internet;

    Future<AppDatabase> abrir(WidgetTester tester) => abrirLana(
      tester,
      hoy: _hoy,
      preparar: (db, repo) async {
        await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
        await repo.crearTarjeta(
          nombre: 'Visa',
          saldoActual: 0,
          pagoMinimo: 0,
          diaLimite: 20,
        );
        await repo.crearFuenteIngreso(
          nombre: 'Sueldo',
          frecuencia: FrecuenciaIngreso.quincenal,
        );
        renta = await repo.crearGastoFijo(
          nombre: 'Renta',
          monto: 800000,
          diaPago: 1,
        );
        internet = await repo.crearGastoFijo(
          nombre: 'Internet',
          monto: 60000,
          diaPago: 20,
        );
      },
    );

    Future<void> abrirIngreso(WidgetTester tester, String monto) async {
      await tester.tap(find.byTooltip('Registrar ingreso'));
      await asentar(tester);
      expect(find.byType(IngresoPantalla), findsOneWidget);
      await tester.enterText(find.byKey(const Key('monto')), monto);
      await tester.tap(find.text('Ver reparto'));
      await asentar(tester);
    }

    testWidgets('muestra el reparto propuesto y lo guarda tal cual', (
      tester,
    ) async {
      final db = await abrir(tester);
      await abrirIngreso(tester, '10,000');

      expect(find.text(r'Ingreso: $10,000.00'), findsOneWidget);
      expect(find.text('Internet · vence 20/12'), findsOneWidget);
      expect(find.text('Renta · vence 1/1'), findsOneWidget);
      expect(_campo(tester, 'asignacion-gastoFijo:$internet').text, r'$600.00');
      expect(_campo(tester, 'asignacion-gastoFijo:$renta').text, r'$4,000.00');
      expect(_texto(tester, 'libreReparto'), r'$5,400.00');

      await tester.tap(find.text('Guardar'));
      await asentar(tester);

      expect(find.byType(InicioPantalla), findsOneWidget);
      expect(_texto(tester, 'libre'), r'$5,400.00');
      final ingreso = (await tester.runAsync(
        () => db.select(db.ingresosRecibidos).getSingle(),
      ))!;
      expect(ingreso.monto, 1000000);
      expect(ingreso.fecha, _hoy);
      final debito = (await tester.runAsync(
        () => (db.select(
          db.cuentas,
        )..where((c) => c.nombre.equals('Débito'))).getSingle(),
      ))!;
      expect(ingreso.cuentaId, debito.id); // la tarjeta no se ofrece
    });

    testWidgets('editar un monto recalcula el libre y se guarda así', (
      tester,
    ) async {
      final db = await abrir(tester);
      await abrirIngreso(tester, '10000');

      await tester.enterText(
        find.byKey(Key('asignacion-gastoFijo:$renta')),
        '8000',
      );
      await asentar(tester);
      expect(_texto(tester, 'libreReparto'), r'$1,400.00');

      await tester.tap(find.text('Guardar'));
      await asentar(tester);
      final asig = (await tester.runAsync(
        () => db.select(db.asignaciones).get(),
      ))!;
      expect(asig.firstWhere((a) => a.gastoFijoId == renta).monto, 800000);
      expect(
        asig.firstWhere((a) => a.tipo == TipoAsignacion.libre).monto,
        140000,
      );
    });

    testWidgets(
      'si te pasas del ingreso o un monto es inválido, no deja guardar',
      (tester) async {
        final db = await abrir(tester);
        await abrirIngreso(tester, '1000');

        await tester.enterText(
          find.byKey(Key('asignacion-gastoFijo:$renta')),
          '2000',
        );
        await asentar(tester);
        expect(
          find.text(r'Te pasaste del ingreso por $1,600.00'),
          findsOneWidget,
        );
        expect(_texto(tester, 'libreReparto'), r'$0.00');
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Guardar'),
              )
              .onPressed,
          isNull,
        );

        await tester.enterText(
          find.byKey(Key('asignacion-gastoFijo:$renta')),
          'x',
        );
        await asentar(tester);
        expect(find.text('Monto inválido'), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Guardar'),
              )
              .onPressed,
          isNull,
        );
        expect(
          await tester.runAsync(() => db.select(db.ingresosRecibidos).get()),
          isEmpty,
        );
      },
    );

    testWidgets('muestra lo que falta cuando no alcanza', (tester) async {
      await abrir(tester);
      await abrirIngreso(tester, '500');
      expect(_campo(tester, 'asignacion-gastoFijo:$internet').text, r'$500.00');
      expect(find.text(r'Faltan $100.00'), findsOneWidget);
    });

    testWidgets('monto inválido no avanza al reparto', (tester) async {
      await abrir(tester);
      await abrirIngreso(tester, '0');
      expect(find.text('Escribe un monto válido'), findsOneWidget);
      expect(find.text('Ver reparto'), findsOneWidget);
    });

    testWidgets('elige la fuente y guarda la nota', (tester) async {
      final db = await abrir(tester);
      await tester.tap(find.byTooltip('Registrar ingreso'));
      await asentar(tester);
      await tester.enterText(find.byKey(const Key('monto')), '100');
      await tester.enterText(find.byKey(const Key('nota')), 'aguinaldo');
      await tester.tap(find.byKey(const Key('fuente')));
      await asentar(tester);
      await tester.tap(find.text('Sueldo').last);
      await asentar(tester);
      await tester.tap(find.text('Ver reparto'));
      await asentar(tester);
      await tester.tap(find.text('Guardar'));
      await asentar(tester);

      final i = (await tester.runAsync(
        () => db.select(db.ingresosRecibidos).getSingle(),
      ))!;
      final f = (await tester.runAsync(
        () => db.select(db.fuentesIngreso).getSingle(),
      ))!;
      expect(i.fuenteId, f.id);
      expect(i.nota, 'aguinaldo');
    });

    testWidgets('sin cuentas de efectivo o débito lo explica', (tester) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          await repo.crearTarjeta(
            nombre: 'Visa',
            saldoActual: 0,
            pagoMinimo: 0,
            diaLimite: 20,
          );
        },
      );
      await tester.tap(find.byTooltip('Registrar ingreso'));
      await asentar(tester);
      expect(
        find.text('Primero agrega una cuenta de efectivo o débito'),
        findsOneWidget,
      );
    });
  });
}
