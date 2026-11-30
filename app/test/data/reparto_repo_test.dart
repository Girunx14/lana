import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';

void main() {
  late AppDatabase db;
  late LanaRepositorio repo;
  late String debito;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LanaRepositorio(db);
    debito = await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
  });

  tearDown(() => db.close());

  group('proponerReparto y guardarIngreso', () {
    late String renta;
    late String internet;

    setUp(() async {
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
    });

    test(
      'propone lo mismo que repartirIngreso, con nombres y en orden',
      () async {
        final p = await repo.proponerReparto(
          monto: 1000000,
          fecha: DateTime(2026, 12, 15),
        );
        expect([for (final l in p.lineas) l.nombre], ['Internet', 'Renta']);
        expect(
          [for (final l in p.lineas) l.compromisoId],
          ['gastoFijo:$internet', 'gastoFijo:$renta'],
        );
        expect([for (final l in p.lineas) l.monto], [60000, 400000]);
        expect(
          [for (final l in p.lineas) l.vencimiento],
          [DateTime(2026, 12, 20), DateTime(2027, 1, 1)],
        );
        expect(p.libre, 540000);
        // Proponer no guarda nada.
        expect(await db.select(db.ingresosRecibidos).get(), isEmpty);
      },
    );

    test('incluye lo que no alcanzó, con su faltante y en 0', () async {
      final p = await repo.proponerReparto(
        monto: 50000,
        fecha: DateTime(2026, 12, 15),
      );
      expect([for (final l in p.lineas) l.monto], [50000, 0]);
      expect([for (final l in p.lineas) l.faltante], [10000, 0]);
      expect(p.libre, 0);
    });

    test('no incluye compromisos ya cubiertos', () async {
      await repo.registrarGasto(
        monto: 60000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 10),
        gastoFijoId: internet,
      );
      final p = await repo.proponerReparto(
        monto: 1000000,
        fecha: DateTime(2026, 12, 15),
      );
      expect([for (final l in p.lineas) l.nombre], ['Renta']);
    });

    test('guardar con montos editados: el libre es lo que sobra', () async {
      await repo.guardarIngreso(
        monto: 1000000,
        fecha: DateTime(2026, 12, 15),
        cuentaId: debito,
        nota: 'quincena',
        asignaciones: {
          'gastoFijo:$internet': 60000,
          'gastoFijo:$renta': 800000, // toda la renta de una vez
        },
      );
      final ingreso = await db.select(db.ingresosRecibidos).getSingle();
      expect(ingreso.nota, 'quincena');
      final asig = await db.select(db.asignaciones).get();
      expect(asig, hasLength(3));
      final aRenta = asig.firstWhere((a) => a.gastoFijoId == renta);
      expect(aRenta.monto, 800000);
      expect(aRenta.vencimiento, DateTime(2027, 1, 1));
      expect(aRenta.tipo, TipoAsignacion.gastoFijo);
      expect(
        asig.firstWhere((a) => a.tipo == TipoAsignacion.libre).monto,
        140000,
      );
      final n = await repo.numeroPrincipal(hoy: DateTime(2026, 12, 15));
      expect(n!.libre, 140000);
    });

    test('los montos en 0 no se guardan; el libre siempre sí', () async {
      await repo.guardarIngreso(
        monto: 500000,
        fecha: DateTime(2026, 12, 15),
        cuentaId: debito,
        asignaciones: {'gastoFijo:$internet': 0, 'gastoFijo:$renta': 0},
      );
      final asig = await db.select(db.asignaciones).get();
      expect(asig, hasLength(1));
      expect(asig.single.tipo, TipoAsignacion.libre);
      expect(asig.single.monto, 500000);
    });

    test('rechaza: más que el ingreso, negativos, compromiso desconocido, monto <= 0', () async {
      final f = DateTime(2026, 12, 15);
      expect(
        () => repo.guardarIngreso(
          monto: 100,
          fecha: f,
          cuentaId: debito,
          asignaciones: {'gastoFijo:$renta': 101},
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.guardarIngreso(
          monto: 100,
          fecha: f,
          cuentaId: debito,
          asignaciones: {'gastoFijo:$renta': -1},
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.guardarIngreso(
          monto: 100,
          fecha: f,
          cuentaId: debito,
          asignaciones: {'gastoFijo:no-existe': 1},
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.guardarIngreso(
          monto: 0,
          fecha: f,
          cuentaId: debito,
          asignaciones: const {},
        ),
        throwsArgumentError,
      );
      expect(await db.select(db.ingresosRecibidos).get(), isEmpty);
    });
  });
}
