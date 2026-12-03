import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';
import 'package:lana/domain/plan_deudas.dart';

import 'lana_de_prueba.dart';

final _hoy = DateTime(2026, 12, 3, 12);

Future<void> _tocar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await asentar(tester);
}

Future<void> _escribir(WidgetTester tester, String key, String texto) =>
    tester.enterText(find.byKey(Key(key)), texto);

String _campo(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

Future<void> _irAMiPlan(WidgetTester tester) async {
  await tester.tap(find.text('Compromisos'));
  await asentar(tester);
  await tester.tap(find.byTooltip('Mi plan'));
  await asentar(tester);
}

/// $3,000.00 al mes para deudas: Coche ($3,000.00) y Moto ($6,000.00).
Future<void> _base(LanaRepositorio repo, {int paraVivir = 200000}) async {
  final debito = await repo.crearCuenta(
    nombre: 'Débito',
    tipo: TipoCuenta.debito,
  );
  await repo.crearFuenteIngreso(
    nombre: 'Sueldo',
    frecuencia: FrecuenciaIngreso.quincenal,
    montoEstimado: 500000,
  );
  await repo.crearGastoFijo(nombre: 'Renta', monto: 300000, diaPago: 1);
  await repo.crearPrestamo(
    nombre: 'Coche',
    saldoActual: 300000,
    pagoMensual: 50000,
    diaLimite: 10,
  );
  await repo.crearPrestamo(
    nombre: 'Moto',
    saldoActual: 600000,
    pagoMensual: 50000,
    diaLimite: 5,
  );
  if (paraVivir > 0) {
    await repo.guardarAjustesPlan(AjustesPlan(paraVivir: paraVivir));
  }
  await repo.registrarIngreso(
    monto: 500000,
    fecha: DateTime(2026, 12, 1),
    cuentaId: debito,
  );
}

/// Una sola deuda con 120 % anual y $3,000.00 al mes para pagarla.
Future<void> _cara(LanaRepositorio repo, {required int pagoMensual}) async {
  await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
  await repo.crearFuenteIngreso(
    nombre: 'Sueldo',
    frecuencia: FrecuenciaIngreso.mensual,
    diaPago: 1,
    montoEstimado: 500000,
  );
  await repo.crearPrestamo(
    nombre: 'Caro',
    saldoActual: 100000,
    pagoMensual: pagoMensual,
    diaLimite: 10,
    tasaAnualBp: 12000,
  );
  await repo.guardarAjustesPlan(const AjustesPlan(paraVivir: 200000));
}

void main() {
  group('Mi plan', () {
    testWidgets('fecha de salida, pago mensual y orden de ataque', (
      tester,
    ) async {
      await abrirLana(tester, hoy: _hoy, preparar: (db, repo) => _base(repo));
      await _irAMiPlan(tester);

      expect(find.text('Libre de deudas en febrero 2027'), findsOneWidget);
      expect(find.text(r'Pago mensual para deudas: $3,000.00'), findsOneWidget);
      expect(
        find.text('Terminas 9 meses antes que pagando solo mínimos'),
        findsOneWidget,
      );
      expect(find.textContaining('intereses'), findsNothing);
      expect(find.text('1. Coche'), findsOneWidget);
      expect(
        find.text(
          r'Debes $3,000.00 · este mes $2,500.00 · termina en enero 2027',
        ),
        findsOneWidget,
      );
      expect(find.text('2. Moto'), findsOneWidget);
    });

    testWidgets('intereses y ahorro contra solo mínimos', (tester) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) => _cara(repo, pagoMensual: 60000),
      );
      await _irAMiPlan(tester);
      expect(find.text(r'Pagarás $100.00 de intereses'), findsOneWidget);
      expect(find.text(r'Ahorras $50.00 de intereses'), findsOneWidget);
      expect(
        find.text('Terminas 1 mes antes que pagando solo mínimos'),
        findsOneWidget,
      );
    });

    testWidgets('si con los mínimos nunca terminas, lo dice', (tester) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) => _cara(repo, pagoMensual: 5000),
      );
      await _irAMiPlan(tester);
      expect(
        find.text('Pagando solo mínimos nunca terminarías'),
        findsOneWidget,
      );
      expect(find.textContaining('Ahorras'), findsNothing);
    });

    testWidgets('sin deudas lo dice', (tester) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
          await repo.guardarAjustesPlan(const AjustesPlan(paraVivir: 200000));
        },
      );
      await _irAMiPlan(tester);
      expect(find.text('No tienes deudas'), findsOneWidget);
    });

    testWidgets('pide el monto estimado que falta y recalcula', (tester) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
          await repo.crearFuenteIngreso(
            nombre: 'Sueldo',
            frecuencia: FrecuenciaIngreso.quincenal,
          );
          await repo.crearPrestamo(
            nombre: 'Coche',
            saldoActual: 300000,
            pagoMensual: 50000,
            diaLimite: 10,
          );
          await repo.guardarAjustesPlan(const AjustesPlan(paraVivir: 200000));
        },
      );
      await _irAMiPlan(tester);
      expect(
        find.text(r'Con $0.00 al mes no alcanzas a salir de deudas'),
        findsOneWidget,
      );
      expect(find.text('Sueldo no tiene monto estimado'), findsOneWidget);

      await _tocar(tester, find.text('Agregar monto'));
      await _escribir(tester, 'montoEstimado', 'x');
      await _tocar(tester, find.text('Guardar'));
      expect(find.text('Monto inválido'), findsOneWidget);
      await _escribir(tester, 'montoEstimado', '5000');
      await _tocar(tester, find.text('Guardar'));

      expect(find.text('Sueldo no tiene monto estimado'), findsNothing);
      expect(find.text('Libre de deudas en diciembre 2026'), findsOneWidget);
    });
  });

  group('Ajustes del plan', () {
    testWidgets('sin configurar invita a hacerlo y arma el plan', (
      tester,
    ) async {
      final db = await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) => _base(repo, paraVivir: 0),
      );
      expect(find.byKey(const Key('libreDeDeudas')), findsNothing);
      await _irAMiPlan(tester);
      expect(
        find.text('Define cuánto necesitas para vivir y lana arma tu plan'),
        findsOneWidget,
      );
      await _tocar(tester, find.text('Configurar'));

      await _escribir(tester, 'paraVivir', 'x');
      await _escribir(tester, 'metaFondo', '1000');
      await _tocar(tester, find.text('Guardar'));
      expect(find.text('Monto inválido'), findsOneWidget);
      expect(find.text('Elige la cuenta del fondo'), findsOneWidget);

      await _escribir(tester, 'paraVivir', '2000');
      await _tocar(tester, find.byKey(const Key('cuentaFondo')));
      await tester.tap(find.text('Débito').last);
      await asentar(tester);
      await _tocar(tester, find.byKey(const Key('estrategia')));
      await tester.tap(find.text('Bola de nieve').last);
      await asentar(tester);
      await _tocar(tester, find.text('Guardar'));

      expect(find.text('Libre de deudas en febrero 2027'), findsOneWidget);
      final a = (await tester.runAsync(
        () => LanaRepositorio(db).ajustesPlan(),
      ))!;
      expect(a.estrategia, EstrategiaDeuda.bolaDeNieve);
      expect(a.paraVivir, 200000);
      expect(a.metaFondo, 100000);
      expect(a.cuentaFondoId, isNotNull);

      // Al volver a abrir, todo viene precargado.
      await _tocar(tester, find.byTooltip('Ajustes del plan'));
      expect(_campo(tester, 'paraVivir'), r'$2,000.00');
      expect(_campo(tester, 'metaFondo'), r'$1,000.00');
      expect(find.text('Bola de nieve'), findsOneWidget);
    });

    testWidgets('mientras falta el fondo, Mi plan lo avisa', (tester) async {
      await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          await _base(repo);
          final ahorro = await repo.crearCuenta(
            nombre: 'Ahorro',
            tipo: TipoCuenta.debito,
            saldoInicial: 40000,
          );
          await repo.guardarAjustesPlan(
            AjustesPlan(
              paraVivir: 200000,
              metaFondo: 100000,
              cuentaFondoId: ahorro,
            ),
          );
        },
      );
      await _irAMiPlan(tester);
      expect(
        find.text(r'Primero juntas tu fondo de emergencia: faltan $600.00'),
        findsOneWidget,
      );
    });
  });

  group('Editar deuda', () {
    testWidgets('desde Mi plan: la prioridad cambia el orden', (tester) async {
      await abrirLana(tester, hoy: _hoy, preparar: (db, repo) => _base(repo));
      await _irAMiPlan(tester);
      await _tocar(tester, find.text('2. Moto'));

      expect(find.text('Editar deuda'), findsOneWidget);
      expect(_campo(tester, 'nombre'), 'Moto');
      expect(_campo(tester, 'saldo'), r'$6,000.00');
      expect(_campo(tester, 'pagoMinimo'), r'$500.00');
      expect(_campo(tester, 'diaLimite'), '5');
      expect(_campo(tester, 'diaCorte'), '');
      expect(_campo(tester, 'tasa'), '');
      expect(_campo(tester, 'prioridad'), '');

      await _escribir(tester, 'prioridad', '1');
      await _tocar(tester, find.text('Guardar'));
      expect(find.text('1. Moto'), findsOneWidget);
      expect(find.text('2. Coche'), findsOneWidget);
    });

    testWidgets('desde Compromisos: guarda la tasa y la precarga', (
      tester,
    ) async {
      final db = await abrirLana(
        tester,
        hoy: _hoy,
        preparar: (db, repo) async {
          await repo.crearGastoFijo(nombre: 'Renta', monto: 100, diaPago: 1);
          await repo.crearTarjeta(
            nombre: 'Visa',
            saldoActual: 300000,
            pagoMinimo: 50000,
            diaLimite: 20,
          );
        },
      );
      await tester.tap(find.text('Compromisos'));
      await asentar(tester);
      // Los gastos fijos no se abren.
      await _tocar(tester, find.text('Renta'));
      expect(find.text('Editar deuda'), findsNothing);

      await _tocar(tester, find.text('Visa'));
      await _escribir(tester, 'tasa', '45.5');
      await _escribir(tester, 'diaCorte', '3');
      await _tocar(tester, find.text('Guardar'));
      final d = (await tester.runAsync(
        () => db.select(db.deudas).getSingle(),
      ))!;
      expect(d.tasaAnualBp, 4550);
      expect(d.diaCorte, 3);
      expect(d.saldoInicial, 300000);

      await _tocar(tester, find.text('Visa'));
      expect(_campo(tester, 'tasa'), '45.50');
      expect(_campo(tester, 'diaCorte'), '3');
    });

    testWidgets('errores de captura', (tester) async {
      await abrirLana(tester, hoy: _hoy, preparar: (db, repo) => _base(repo));
      await tester.tap(find.text('Compromisos'));
      await asentar(tester);
      await _tocar(tester, find.text('Coche'));
      await _escribir(tester, 'nombre', '');
      await _escribir(tester, 'saldo', 'x');
      await _escribir(tester, 'pagoMinimo', '0'); // es un préstamo
      await _escribir(tester, 'tasa', 'x');
      await _escribir(tester, 'diaLimite', '40');
      await _escribir(tester, 'diaCorte', '0');
      await _escribir(tester, 'prioridad', '0');
      await _tocar(tester, find.text('Guardar'));
      expect(find.text('Escribe un nombre'), findsOneWidget);
      expect(find.text('Monto inválido'), findsNWidgets(2));
      expect(find.text('Tasa inválida'), findsOneWidget);
      expect(find.text('Día inválido (1 a 31)'), findsNWidgets(2));
      expect(find.text('Prioridad inválida'), findsOneWidget);
    });
  });

  testWidgets('Inicio muestra la fecha de salida y abre Mi plan', (
    tester,
  ) async {
    await abrirLana(tester, hoy: _hoy, preparar: (db, repo) => _base(repo));
    expect(
      tester.widget<Text>(find.byKey(const Key('libreDeDeudas'))).data,
      'Libre de deudas en febrero 2027',
    );
    await _tocar(tester, find.byKey(const Key('libreDeDeudas')));
    expect(find.text('1. Coche'), findsOneWidget);
  });
}
