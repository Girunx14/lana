import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/ingresos.dart';
import '../domain/plan_deudas.dart';
import 'tablas.dart';

export 'tablas.dart';

part 'database.g.dart';

const categoriasIniciales = [
  'Comida',
  'Súper',
  'Transporte',
  'Servicios',
  'Salud',
  'Entretenimiento',
  'Ropa',
  'Otros',
];

@DriftDatabase(
  tables: [
    Cuentas,
    Categorias,
    Deudas,
    GastosFijos,
    FuentesIngreso,
    IngresosRecibidos,
    Gastos,
    Asignaciones,
    Transferencias,
    Ajustes,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'lana'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await batch((b) {
        b.insertAll(categorias, [
          for (var i = 0; i < categoriasIniciales.length; i++)
            CategoriasCompanion.insert(
              nombre: categoriasIniciales[i],
              orden: Value(i),
            ),
        ]);
      });
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(deudas, deudas.prioridad);
        await m.createTable(ajustes);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
