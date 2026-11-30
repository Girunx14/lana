import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';

import 'lana_de_prueba.dart';

/// Sueldo quincenal y un ingreso de $3,000.00 el 30 de nov, todo a libre.
Future<String> _quincena(AppDatabase db, LanaRepositorio repo) async {
  final debito = await crearCuenta(db, 'Débito', TipoCuenta.debito);
  await db
      .into(db.fuentesIngreso)
      .insert(
        FuentesIngresoCompanion.insert(
          nombre: 'Sueldo',
          frecuencia: FrecuenciaIngreso.quincenal,
          cuentaId: Value(debito),
        ),
      );
  await repo.registrarIngreso(
    monto: 300000,
    fecha: DateTime(2026, 11, 30),
    cuentaId: debito,
  );
  return debito;
}

String _texto(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  testWidgets('sin ingresos invita a registrar el primero', (tester) async {
    await abrirLana(
      tester,
      hoy: DateTime(2026, 12, 5),
      preparar: (db, repo) async {
        await crearCuenta(db, 'Débito', TipoCuenta.debito);
      },
    );

    expect(
      find.text('Registra tu primer ingreso para ver cuánto puedes gastar.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('libre')), findsNothing);
  });

  testWidgets('muestra libre, al día y días que faltan', (tester) async {
    await abrirLana(
      tester,
      hoy: DateTime(2026, 12, 5, 18),
      preparar: (db, repo) async {
        final debito = await _quincena(db, repo);
        await repo.registrarGasto(
          monto: 60000,
          cuentaId: debito,
          fecha: DateTime(2026, 12, 2),
        );
      },
    );

    expect(find.text('Libre hasta tu próximo ingreso'), findsOneWidget);
    expect(_texto(tester, 'libre'), r'$2,400.00');
    expect(find.text('Puedes gastar al día'), findsOneWidget);
    expect(_texto(tester, 'alDia'), r'$240.00');
    expect(_texto(tester, 'dias'), 'Quedan 10 días');
    expect(find.text('Esperando tu ingreso'), findsNothing);
    expect(find.textContaining('Te pasaste'), findsNothing);
  });

  testWidgets('libre negativo: muestra el exceso y cero al día', (
    tester,
  ) async {
    await abrirLana(
      tester,
      hoy: DateTime(2026, 12, 10),
      preparar: (db, repo) async {
        await _quincena(db, repo);
        final visa = await crearCuenta(db, 'Visa', TipoCuenta.tarjeta);
        await repo.registrarGasto(
          monto: 335000,
          cuentaId: visa,
          fecha: DateTime(2026, 12, 9),
        );
      },
    );

    expect(_texto(tester, 'libre'), r'-$350.00');
    expect(find.text(r'Te pasaste $350.00'), findsOneWidget);
    expect(_texto(tester, 'alDia'), r'$0.00');
  });

  testWidgets('el último día dice "Queda 1 día"', (tester) async {
    await abrirLana(
      tester,
      hoy: DateTime(2026, 12, 14),
      preparar: (db, repo) async {
        await _quincena(db, repo);
      },
    );

    expect(_texto(tester, 'dias'), 'Queda 1 día');
    expect(_texto(tester, 'alDia'), r'$3,000.00');
  });

  testWidgets('si el ingreso no llega, avisa que lo está esperando', (
    tester,
  ) async {
    await abrirLana(
      tester,
      hoy: DateTime(2026, 12, 16),
      preparar: (db, repo) async {
        await _quincena(db, repo);
      },
    );

    expect(find.text('Esperando tu ingreso'), findsOneWidget);
    expect(_texto(tester, 'dias'), 'Quedan 15 días');
    expect(_texto(tester, 'alDia'), r'$200.00');
  });
}
