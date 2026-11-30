import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';

void main() {
  late AppDatabase db;
  late LanaRepositorio repo;
  late String debito;
  late String efectivo;
  late String visa;

  Future<String> cuenta(String nombre, TipoCuenta tipo, [int saldo = 0]) async {
    final c = await db
        .into(db.cuentas)
        .insertReturning(
          CuentasCompanion.insert(
            nombre: nombre,
            tipo: tipo,
            saldoInicial: Value(saldo),
          ),
        );
    return c.id;
  }

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LanaRepositorio(db);
    debito = await cuenta('Débito', TipoCuenta.debito, 100000);
    efectivo = await cuenta('Efectivo', TipoCuenta.efectivo, 5000);
    visa = await cuenta('Visa', TipoCuenta.tarjeta);
  });

  tearDown(() => db.close());

  group('registrarGasto', () {
    test('guarda el gasto y regresa su id', () async {
      final cats = await db.select(db.categorias).get();
      final comida = cats.firstWhere((c) => c.nombre == 'Comida');
      final id = await repo.registrarGasto(
        monto: 12050,
        cuentaId: debito,
        categoriaId: comida.id,
        fecha: DateTime(2026, 12, 2, 14),
        nota: 'tacos',
      );
      final g = await (db.select(
        db.gastos,
      )..where((g) => g.id.equals(id))).getSingle();
      expect(g.monto, 12050);
      expect(g.categoriaId, comida.id);
      expect(g.nota, 'tacos');
      expect(g.fecha, DateTime(2026, 12, 2, 14));
    });

    test('sin categoría cae en "Otros"', () async {
      final id = await repo.registrarGasto(
        monto: 100,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 2),
      );
      final g = await (db.select(
        db.gastos,
      )..where((g) => g.id.equals(id))).getSingle();
      expect(g.categoriaId, await repo.idCategoriaOtros());
    });

    test('monto en cero o negativo lanza ArgumentError', () async {
      expect(
        () => repo.registrarGasto(
          monto: 0,
          cuentaId: debito,
          fecha: DateTime(2026, 12, 2),
        ),
        throwsArgumentError,
      );
    });
  });

  group('saldoCuenta', () {
    test('saldo inicial + ingresos - gastos ± transferencias', () async {
      await db
          .into(db.ingresosRecibidos)
          .insert(
            IngresosRecibidosCompanion.insert(
              monto: 200000,
              fecha: DateTime(2026, 11, 30),
              cuentaId: debito,
            ),
          );
      await repo.registrarGasto(
        monto: 30000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 1),
      );
      await db
          .into(db.transferencias)
          .insert(
            TransferenciasCompanion.insert(
              origenId: debito,
              destinoId: efectivo,
              monto: 50000,
              fecha: DateTime(2026, 12, 1),
            ),
          );
      await repo.registrarGasto(
        monto: 2000,
        cuentaId: efectivo,
        fecha: DateTime(2026, 12, 1),
      );
      expect(await repo.saldoCuenta(debito), 100000 + 200000 - 30000 - 50000);
      expect(await repo.saldoCuenta(efectivo), 5000 + 50000 - 2000);
    });

    test('gastos con tarjeta no cambian el saldo del débito', () async {
      await repo.registrarGasto(
        monto: 9900,
        cuentaId: visa,
        fecha: DateTime(2026, 12, 1),
      );
      expect(await repo.saldoCuenta(debito), 100000);
    });

    test('pedir el saldo de una tarjeta lanza ArgumentError', () async {
      expect(() => repo.saldoCuenta(visa), throwsArgumentError);
    });
  });

  group('saldoDeuda', () {
    test('tarjeta: saldo inicial + compras con la tarjeta - pagos', () async {
      final d = await db
          .into(db.deudas)
          .insertReturning(
            DeudasCompanion.insert(
              nombre: 'Visa',
              diaLimite: 20,
              saldoInicial: const Value(100000),
              cuentaId: Value(visa),
            ),
          );
      await repo.registrarGasto(
        monto: 35000,
        cuentaId: visa,
        fecha: DateTime(2026, 12, 1),
      );
      await repo.registrarGasto(
        monto: 50000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 5),
        deudaId: d.id, // pago de la tarjeta desde el débito
      );
      expect(await repo.saldoDeuda(d.id), 100000 + 35000 - 50000);
      expect(await repo.saldoCuenta(debito), 100000 - 50000);
    });

    test('préstamo sin cuenta: saldo inicial - pagos', () async {
      final d = await db
          .into(db.deudas)
          .insertReturning(
            DeudasCompanion.insert(
              nombre: 'Préstamo',
              diaLimite: 10,
              saldoInicial: const Value(500000),
              pagoMinimo: const Value(25000),
            ),
          );
      await repo.registrarGasto(
        monto: 25000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 10),
        deudaId: d.id,
      );
      expect(await repo.saldoDeuda(d.id), 475000);
    });
  });

  test('borrarGasto es lógico y deja de contar', () async {
    final id = await repo.registrarGasto(
      monto: 30000,
      cuentaId: debito,
      fecha: DateTime(2026, 12, 1),
    );
    await repo.borrarGasto(id);
    final g = await (db.select(
      db.gastos,
    )..where((g) => g.id.equals(id))).getSingle();
    expect(g.deletedAt, isNotNull);
    expect(g.updatedAt.isBefore(g.deletedAt!), isFalse);
    expect(await repo.saldoCuenta(debito), 100000);
  });

  group('proximoIngresoEsperado', () {
    test('sin fuentes es null', () async {
      expect(
        await repo.proximoIngresoEsperado(desde: DateTime(2026, 12, 1)),
        isNull,
      );
    });

    test(
      'la fecha más cercana de todas las fuentes, después de "desde"',
      () async {
        await db
            .into(db.fuentesIngreso)
            .insert(
              FuentesIngresoCompanion.insert(
                nombre: 'Sueldo',
                frecuencia: FrecuenciaIngreso.quincenal,
              ),
            );
        await db
            .into(db.fuentesIngreso)
            .insert(
              FuentesIngresoCompanion.insert(
                nombre: 'Freelance',
                frecuencia: FrecuenciaIngreso.mensual,
                diaPago: const Value(10),
              ),
            );
        expect(
          await repo.proximoIngresoEsperado(desde: DateTime(2026, 12, 1)),
          DateTime(2026, 12, 10),
        );
        expect(
          await repo.proximoIngresoEsperado(desde: DateTime(2026, 12, 10)),
          DateTime(2026, 12, 15),
        );
      },
    );

    test(
      'irregular: solo cuenta si tiene próxima fecha después de "desde"',
      () async {
        await db
            .into(db.fuentesIngreso)
            .insert(
              FuentesIngresoCompanion.insert(
                nombre: 'Ventas',
                frecuencia: FrecuenciaIngreso.irregular,
                proximaFecha: Value(DateTime(2026, 12, 7)),
              ),
            );
        await db
            .into(db.fuentesIngreso)
            .insert(
              FuentesIngresoCompanion.insert(
                nombre: 'Sin fecha',
                frecuencia: FrecuenciaIngreso.irregular,
              ),
            );
        expect(
          await repo.proximoIngresoEsperado(desde: DateTime(2026, 12, 1)),
          DateTime(2026, 12, 7),
        );
        expect(
          await repo.proximoIngresoEsperado(desde: DateTime(2026, 12, 7)),
          isNull,
        );
      },
    );

    test('ignora fuentes borradas', () async {
      await db
          .into(db.fuentesIngreso)
          .insert(
            FuentesIngresoCompanion.insert(
              nombre: 'Vieja',
              frecuencia: FrecuenciaIngreso.quincenal,
              deletedAt: Value(DateTime(2026, 1, 1)),
            ),
          );
      expect(
        await repo.proximoIngresoEsperado(desde: DateTime(2026, 12, 1)),
        isNull,
      );
    });
  });

  group('numeroPrincipal', () {
    test('sin ingresos es null', () async {
      expect(await repo.numeroPrincipal(hoy: DateTime(2026, 12, 5)), isNull);
    });

    test(
      'usa el último ingreso, su libre y los gastos desde ese día',
      () async {
        await db
            .into(db.fuentesIngreso)
            .insert(
              FuentesIngresoCompanion.insert(
                nombre: 'Sueldo',
                frecuencia: FrecuenciaIngreso.quincenal,
              ),
            );
        final viejo = await db
            .into(db.ingresosRecibidos)
            .insertReturning(
              IngresosRecibidosCompanion.insert(
                monto: 999999,
                fecha: DateTime(2026, 11, 15),
                cuentaId: debito,
              ),
            );
        await db
            .into(db.asignaciones)
            .insert(
              AsignacionesCompanion.insert(
                ingresoId: viejo.id,
                tipo: TipoAsignacion.libre,
                monto: 999999,
              ),
            );
        final ingreso = await db
            .into(db.ingresosRecibidos)
            .insertReturning(
              IngresosRecibidosCompanion.insert(
                monto: 1000000,
                fecha: DateTime(2026, 11, 30),
                cuentaId: debito,
              ),
            );
        final renta = await db
            .into(db.gastosFijos)
            .insertReturning(
              GastosFijosCompanion.insert(
                nombre: 'Renta',
                monto: 700000,
                diaPago: 1,
              ),
            );
        await db.batch(
          (b) => b.insertAll(db.asignaciones, [
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.gastoFijo,
              gastoFijoId: Value(renta.id),
              vencimiento: Value(DateTime(2026, 12, 1)),
              monto: 700000,
            ),
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.libre,
              monto: 300000,
            ),
          ]),
        );
        // Antes del ingreso: no cuenta.
        await repo.registrarGasto(
          monto: 11111,
          cuentaId: debito,
          fecha: DateTime(2026, 11, 29),
        );
        // Pago de compromiso: no cuenta.
        await repo.registrarGasto(
          monto: 700000,
          cuentaId: debito,
          fecha: DateTime(2026, 12, 1),
          gastoFijoId: renta.id,
        );
        // Con tarjeta: sí cuenta.
        await repo.registrarGasto(
          monto: 40000,
          cuentaId: visa,
          fecha: DateTime(2026, 12, 2),
        );
        // Borrado: no cuenta.
        final borrado = await repo.registrarGasto(
          monto: 50000,
          cuentaId: debito,
          fecha: DateTime(2026, 12, 3),
        );
        await repo.borrarGasto(borrado);
        await repo.registrarGasto(
          monto: 20000,
          cuentaId: efectivo,
          fecha: DateTime(2026, 12, 4),
        );

        final n = await repo.numeroPrincipal(hoy: DateTime(2026, 12, 5));
        expect(n, isNotNull);
        expect(n!.libre, 300000 - 40000 - 20000);
        expect(n.dias, 10); // del 5 al 14 de dic
        expect(n.alDia, 24000);
        expect(n.esperandoIngreso, isFalse);
      },
    );

    test('irregular sin fuentes usa el horizonte de 15 días', () async {
      final ingreso = await db
          .into(db.ingresosRecibidos)
          .insertReturning(
            IngresosRecibidosCompanion.insert(
              monto: 150000,
              fecha: DateTime(2026, 12, 1),
              cuentaId: efectivo,
            ),
          );
      await db
          .into(db.asignaciones)
          .insert(
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.libre,
              monto: 150000,
            ),
          );
      final n = await repo.numeroPrincipal(hoy: DateTime(2026, 12, 1));
      expect(n!.dias, 15);
      expect(n.alDia, 10000);
    });
  });
}
