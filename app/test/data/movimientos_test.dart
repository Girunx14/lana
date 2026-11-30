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

  Future<String> cuenta(String nombre, TipoCuenta tipo) async =>
      (await db
              .into(db.cuentas)
              .insertReturning(
                CuentasCompanion.insert(nombre: nombre, tipo: tipo),
              ))
          .id;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LanaRepositorio(db);
    debito = await cuenta('Débito', TipoCuenta.debito);
    efectivo = await cuenta('Efectivo', TipoCuenta.efectivo);
    visa = await cuenta('Visa', TipoCuenta.tarjeta);
  });

  tearDown(() => db.close());

  group('movimientos', () {
    test(
      'junta gastos, ingresos y transferencias, del más reciente al más viejo',
      () async {
        final fuente = await db
            .into(db.fuentesIngreso)
            .insertReturning(
              FuentesIngresoCompanion.insert(
                nombre: 'Sueldo',
                frecuencia: FrecuenciaIngreso.quincenal,
              ),
            );
        await db
            .into(db.ingresosRecibidos)
            .insert(
              IngresosRecibidosCompanion.insert(
                monto: 500000,
                fecha: DateTime(2026, 11, 30),
                cuentaId: debito,
                fuenteId: Value(fuente.id),
              ),
            );
        final comida = await (db.select(
          db.categorias,
        )..where((c) => c.nombre.equals('Comida'))).getSingle();
        await repo.registrarGasto(
          monto: 12000,
          cuentaId: visa,
          categoriaId: comida.id,
          fecha: DateTime(2026, 12, 2, 14),
        );
        await repo.registrarGasto(
          monto: 3000,
          cuentaId: efectivo,
          fecha: DateTime(2026, 12, 3),
          nota: 'tacos',
        );
        await repo.registrarTransferencia(
          monto: 100000,
          origenId: debito,
          destinoId: efectivo,
          fecha: DateTime(2026, 12, 1),
        );

        final m = await repo.movimientos();
        expect(
          [for (final x in m) x.tipo],
          [
            TipoMovimiento.gasto,
            TipoMovimiento.gasto,
            TipoMovimiento.transferencia,
            TipoMovimiento.ingreso,
          ],
        );
        expect(
          [for (final x in m) x.titulo],
          [
            'tacos', // la nota manda
            'Comida', // sin nota: la categoría
            'Transferencia',
            'Sueldo', // ingreso sin nota: la fuente
          ],
        );
        expect(
          [for (final x in m) x.subtitulo],
          ['Efectivo', 'Visa', 'Débito → Efectivo', 'Débito'],
        );
        expect([for (final x in m) x.monto], [3000, 12000, 100000, 500000]);
        expect(m[1].fecha, DateTime(2026, 12, 2, 14));
      },
    );

    test('ingreso sin nota ni fuente se llama "Ingreso"; misma fecha: el último registrado primero', () async {
      await db
          .into(db.ingresosRecibidos)
          .insert(
            IngresosRecibidosCompanion.insert(
              monto: 1,
              fecha: DateTime(2026, 12, 1),
              cuentaId: debito,
              createdAt: Value(DateTime(2026, 12, 1, 8)),
            ),
          );
      await db
          .into(db.ingresosRecibidos)
          .insert(
            IngresosRecibidosCompanion.insert(
              monto: 2,
              fecha: DateTime(2026, 12, 1),
              cuentaId: debito,
              nota: const Value('aguinaldo'),
              createdAt: Value(DateTime(2026, 12, 1, 9)),
            ),
          );
      final m = await repo.movimientos();
      expect([for (final x in m) x.titulo], ['aguinaldo', 'Ingreso']);
    });

    test('no incluye borrados', () async {
      final id = await repo.registrarGasto(
        monto: 100,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 1),
      );
      await repo.borrarGasto(id);
      expect(await repo.movimientos(), isEmpty);
    });
  });

  group('borrarMovimiento', () {
    test('gasto y transferencia: borrado lógico y dejan de contar', () async {
      final g = await repo.registrarGasto(
        monto: 100,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 1),
      );
      final t = await repo.registrarTransferencia(
        monto: 500,
        origenId: debito,
        destinoId: efectivo,
        fecha: DateTime(2026, 12, 1),
      );
      await repo.borrarMovimiento(TipoMovimiento.gasto, g);
      await repo.borrarMovimiento(TipoMovimiento.transferencia, t);
      expect(await repo.movimientos(), isEmpty);
      expect(await repo.saldoCuenta(debito), 0);
      final filaT = await (db.select(
        db.transferencias,
      )..where((x) => x.id.equals(t))).getSingle();
      expect(filaT.deletedAt, isNotNull);
    });

    test(
      'ingreso: borra también sus asignaciones y el número vuelve al anterior',
      () async {
        await db
            .into(db.fuentesIngreso)
            .insert(
              FuentesIngresoCompanion.insert(
                nombre: 'Sueldo',
                frecuencia: FrecuenciaIngreso.quincenal,
              ),
            );
        await repo.registrarIngreso(
          monto: 300000,
          fecha: DateTime(2026, 11, 30),
          cuentaId: debito,
        );
        await repo.registrarIngreso(
          monto: 999999,
          fecha: DateTime(2026, 12, 15),
          cuentaId: debito,
        );
        final ultimo = await repo.ultimoIngreso();
        await repo.borrarMovimiento(TipoMovimiento.ingreso, ultimo!.id);

        final asig = await (db.select(
          db.asignaciones,
        )..where((a) => a.ingresoId.equals(ultimo.id))).get();
        expect(asig, isNotEmpty);
        expect(asig.every((a) => a.deletedAt != null), isTrue);
        final n = await repo.numeroPrincipal(hoy: DateTime(2026, 12, 5));
        expect(n!.libre, 300000);
        expect(await repo.saldoCuenta(debito), 300000);
      },
    );
  });

  group('registrarTransferencia', () {
    test('mueve dinero entre cuentas', () async {
      final id = await repo.registrarTransferencia(
        monto: 20000,
        origenId: debito,
        destinoId: efectivo,
        fecha: DateTime(2026, 12, 1),
        nota: 'cajero',
      );
      expect(id, isNotEmpty);
      expect(await repo.saldoCuenta(debito), -20000);
      expect(await repo.saldoCuenta(efectivo), 20000);
      expect((await repo.movimientos()).single.titulo, 'cajero');
    });

    test('rechaza monto <= 0, la misma cuenta y tarjetas', () async {
      final f = DateTime(2026, 12, 1);
      expect(
        () => repo.registrarTransferencia(
          monto: 0,
          origenId: debito,
          destinoId: efectivo,
          fecha: f,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.registrarTransferencia(
          monto: 10,
          origenId: debito,
          destinoId: debito,
          fecha: f,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.registrarTransferencia(
          monto: 10,
          origenId: debito,
          destinoId: visa,
          fecha: f,
        ),
        throwsArgumentError,
      );
    });
  });
}
