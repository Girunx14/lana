import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/app.dart';
import 'package:lana/core/notificaciones.dart';
import 'package:lana/core/providers.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/recordatorios.dart';

/// Guarda lo que la app pidió programar, en lugar de notificar de verdad.
class NotificadorDePrueba implements Notificador {
  final programados = <List<Recordatorio>>[];

  /// Lo último que se programó (o vacío si nada).
  List<Recordatorio> get ultimo => programados.isEmpty ? [] : programados.last;

  @override
  Future<void> programar(List<Recordatorio> recordatorios) async {
    programados.add(recordatorios);
  }
}

/// Levanta la app completa con una base en memoria y una fecha fija.
/// `preparar` corre antes de mostrar la app, para cargar datos.
Future<AppDatabase> abrirLana(
  WidgetTester tester, {
  required DateTime hoy,
  Future<void> Function(AppDatabase db, LanaRepositorio repo)? preparar,
  NotificadorDePrueba? notificador,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(() => tester.runAsync(db.close));
  if (preparar != null) {
    await tester.runAsync(() => preparar(db, LanaRepositorio(db)));
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        relojProvider.overrideWithValue(() => hoy),
        notificadorProvider.overrideWithValue(
          notificador ?? NotificadorDePrueba(),
        ),
      ],
      child: const LanaApp(),
    ),
  );
  await asentar(tester);
  return db;
}

/// Deja que terminen las consultas a la base y las animaciones.
Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }
}

Future<String> crearCuenta(
  AppDatabase db,
  String nombre,
  TipoCuenta tipo,
) async {
  final c = await db
      .into(db.cuentas)
      .insertReturning(CuentasCompanion.insert(nombre: nombre, tipo: tipo));
  return c.id;
}
