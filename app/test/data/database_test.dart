import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/domain/ingresos.dart';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<String> crearCuenta({
    String nombre = 'Débito',
    TipoCuenta tipo = TipoCuenta.debito,
  }) async {
    final c = await db
        .into(db.cuentas)
        .insertReturning(CuentasCompanion.insert(nombre: nombre, tipo: tipo));
    return c.id;
  }

  test('crea todas las tablas', () async {
    final filas = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
        )
        .get();
    expect(
      [for (final f in filas) f.read<String>('name')],
      [
        'ajustes',
        'asignaciones',
        'categorias',
        'cuentas',
        'deudas',
        'fuentes_ingreso',
        'gastos',
        'gastos_fijos',
        'ingresos_recibidos',
        'transferencias',
      ],
    );
  });

  test('cada tabla tiene id, created_at, updated_at y deleted_at', () async {
    for (final tabla in db.allTables) {
      final columnas = {for (final c in tabla.$columns) c.name};
      expect(
        columnas,
        containsAll(['id', 'created_at', 'updated_at', 'deleted_at']),
        reason: tabla.actualTableName,
      );
      expect(
        [for (final c in tabla.$primaryKey) c.name],
        ['id'],
        reason: tabla.actualTableName,
      );
    }
  });

  test('los montos son enteros (centavos), nunca reales', () async {
    for (final tabla in db.allTables) {
      for (final c in tabla.$columns) {
        expect(
          c.type,
          isNot(DriftSqlType.double),
          reason: '${tabla.actualTableName}.${c.name}',
        );
      }
    }
    expect(db.gastos.monto.type, DriftSqlType.int);
    expect(db.cuentas.saldoInicial.type, DriftSqlType.int);
    expect(db.deudas.tasaAnualBp.type, DriftSqlType.int);
  });

  test('categorías iniciales en orden', () async {
    final cats = await (db.select(
      db.categorias,
    )..orderBy([(c) => OrderingTerm(expression: c.orden)])).get();
    expect(
      [for (final c in cats) c.nombre],
      [
        'Comida',
        'Súper',
        'Transporte',
        'Servicios',
        'Salud',
        'Entretenimiento',
        'Ropa',
        'Otros',
      ],
    );
    expect(categoriasIniciales.last, 'Otros');
  });

  test('id UUID v4 y fechas de auditoría generadas en la app', () async {
    final antes = DateTime.now().subtract(const Duration(seconds: 2));
    final c = await db
        .into(db.cuentas)
        .insertReturning(
          CuentasCompanion.insert(
            nombre: 'Efectivo',
            tipo: TipoCuenta.efectivo,
          ),
        );
    expect(c.id, matches(_uuid));
    expect(nuevoId(), matches(_uuid));
    expect(nuevoId(), isNot(nuevoId()));
    expect(c.createdAt.isAfter(antes), isTrue);
    expect(c.updatedAt.isAfter(antes), isTrue);
    expect(c.deletedAt, isNull);
    expect(c.saldoInicial, 0);
  });

  test('enums se guardan como texto', () async {
    await crearCuenta(nombre: 'Visa', tipo: TipoCuenta.tarjeta);
    final fila = await db
        .customSelect("SELECT tipo FROM cuentas WHERE nombre = 'Visa'")
        .getSingle();
    expect(fila.read<String>('tipo'), 'tarjeta');

    final f = await db
        .into(db.fuentesIngreso)
        .insertReturning(
          FuentesIngresoCompanion.insert(
            nombre: 'Sueldo',
            frecuencia: FrecuenciaIngreso.quincenal,
          ),
        );
    expect(f.frecuencia, FrecuenciaIngreso.quincenal);
  });

  test('flujo completo: deuda de tarjeta, ingreso, asignación, gasto y transferencia', () async {
    final debito = await crearCuenta();
    final efectivo = await crearCuenta(
      nombre: 'Efectivo',
      tipo: TipoCuenta.efectivo,
    );
    final visa = await crearCuenta(nombre: 'Visa', tipo: TipoCuenta.tarjeta);

    final deuda = await db
        .into(db.deudas)
        .insertReturning(
          DeudasCompanion.insert(
            nombre: 'Visa',
            diaLimite: 20,
            saldoInicial: const Value(1500000),
            tasaAnualBp: const Value(4550),
            pagoMinimo: const Value(75000),
            diaCorte: const Value(3),
            cuentaId: Value(visa),
          ),
        );
    final renta = await db
        .into(db.gastosFijos)
        .insertReturning(
          GastosFijosCompanion.insert(
            nombre: 'Renta',
            monto: 800000,
            diaPago: 1,
          ),
        );
    final fuente = await db
        .into(db.fuentesIngreso)
        .insertReturning(
          FuentesIngresoCompanion.insert(
            nombre: 'Sueldo',
            frecuencia: FrecuenciaIngreso.mensual,
            diaPago: const Value(30),
            montoEstimado: const Value(2000000),
            cuentaId: Value(debito),
          ),
        );
    final ingreso = await db
        .into(db.ingresosRecibidos)
        .insertReturning(
          IngresosRecibidosCompanion.insert(
            monto: 2000000,
            fecha: DateTime(2026, 11, 30),
            cuentaId: debito,
            fuenteId: Value(fuente.id),
          ),
        );
    await db.batch((b) {
      b.insertAll(db.asignaciones, [
        AsignacionesCompanion.insert(
          ingresoId: ingreso.id,
          tipo: TipoAsignacion.gastoFijo,
          gastoFijoId: Value(renta.id),
          vencimiento: Value(DateTime(2026, 12, 1)),
          monto: 800000,
        ),
        AsignacionesCompanion.insert(
          ingresoId: ingreso.id,
          tipo: TipoAsignacion.deuda,
          deudaId: Value(deuda.id),
          vencimiento: Value(DateTime(2026, 12, 20)),
          monto: 500000,
        ),
        AsignacionesCompanion.insert(
          ingresoId: ingreso.id,
          tipo: TipoAsignacion.libre,
          monto: 700000,
        ),
      ]);
    });
    await db
        .into(db.gastos)
        .insert(
          GastosCompanion.insert(
            monto: 800000,
            fecha: DateTime(2026, 12, 1),
            cuentaId: debito,
            gastoFijoId: Value(renta.id),
          ),
        );
    await db
        .into(db.gastos)
        .insert(
          GastosCompanion.insert(
            monto: 35000,
            fecha: DateTime(2026, 12, 2),
            cuentaId: visa,
            nota: const Value('tacos'),
          ),
        );
    await db
        .into(db.transferencias)
        .insert(
          TransferenciasCompanion.insert(
            origenId: debito,
            destinoId: efectivo,
            monto: 100000,
            fecha: DateTime(2026, 12, 2),
          ),
        );

    final asignaciones = await db.select(db.asignaciones).get();
    expect(asignaciones.fold<int>(0, (s, a) => s + a.monto), 2000000);
    final gastos = await db.select(db.gastos).get();
    expect(gastos, hasLength(2));
    expect(gastos.firstWhere((g) => g.nota == 'tacos').categoriaId, isNull);
    final d = await db.select(db.deudas).getSingle();
    expect(d.tasaAnualBp, 4550);
    expect(d.cuentaId, visa);
  });

  test('las llaves foráneas se respetan', () async {
    expect(
      () => db
          .into(db.gastos)
          .insert(
            GastosCompanion.insert(
              monto: 100,
              fecha: DateTime(2026, 12, 1),
              cuentaId: 'no-existe',
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('no se aceptan montos negativos', () async {
    final cuenta = await crearCuenta();
    expect(
      () => db
          .into(db.gastos)
          .insert(
            GastosCompanion.insert(
              monto: -1,
              fecha: DateTime(2026, 12, 1),
              cuentaId: cuenta,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
    expect(
      () => db
          .into(db.gastosFijos)
          .insert(
            GastosFijosCompanion.insert(nombre: 'x', monto: -5, diaPago: 1),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('las fechas se leen igual que se guardaron', () async {
    final cuenta = await crearCuenta();
    final fecha = DateTime(2026, 12, 15, 13, 45);
    await db
        .into(db.gastos)
        .insert(
          GastosCompanion.insert(monto: 1, fecha: fecha, cuentaId: cuenta),
        );
    final g = await db.select(db.gastos).getSingle();
    expect(g.fecha, fecha);
  });
}
