import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';
import 'package:lana/domain/recordatorios.dart';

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

  group('fuentes de ingreso', () {
    test('crear y listar en orden de creación', () async {
      await repo.crearFuenteIngreso(
        nombre: ' Sueldo ',
        frecuencia: FrecuenciaIngreso.quincenal,
        montoEstimado: 1200000,
        cuentaId: debito,
      );
      await repo.crearFuenteIngreso(
        nombre: 'Renta del cuarto',
        frecuencia: FrecuenciaIngreso.mensual,
        diaPago: 5,
      );
      await repo.crearFuenteIngreso(
        nombre: 'Ventas',
        frecuencia: FrecuenciaIngreso.irregular,
        proximaFecha: DateTime(2026, 12, 9, 15),
      );
      final f = await repo.fuentes();
      expect(
        [for (final x in f) x.nombre],
        ['Sueldo', 'Renta del cuarto', 'Ventas'],
      );
      expect(f[0].montoEstimado, 1200000);
      expect(f[0].cuentaId, debito);
      expect(f[0].diaPago, isNull);
      expect(f[1].diaPago, 5);
      expect(f[2].proximaFecha, DateTime(2026, 12, 9));
    });

    test('mensual exige día 1..31; nombre vacío y monto negativo no', () async {
      expect(
        () => repo.crearFuenteIngreso(
          nombre: 'x',
          frecuencia: FrecuenciaIngreso.mensual,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.crearFuenteIngreso(
          nombre: 'x',
          frecuencia: FrecuenciaIngreso.mensual,
          diaPago: 32,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.crearFuenteIngreso(
          nombre: ' ',
          frecuencia: FrecuenciaIngreso.quincenal,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.crearFuenteIngreso(
          nombre: 'x',
          frecuencia: FrecuenciaIngreso.quincenal,
          montoEstimado: -1,
        ),
        throwsArgumentError,
      );
    });

    test(
      'quincenal ignora diaPago; solo la irregular guarda proximaFecha',
      () async {
        await repo.crearFuenteIngreso(
          nombre: 'Q',
          frecuencia: FrecuenciaIngreso.quincenal,
          diaPago: 9,
          proximaFecha: DateTime(2026, 12, 9),
        );
        final f = (await repo.fuentes()).single;
        expect(f.diaPago, isNull);
        expect(f.proximaFecha, isNull);
      },
    );

    test('borrar es lógico', () async {
      final id = await repo.crearFuenteIngreso(
        nombre: 'Vieja',
        frecuencia: FrecuenciaIngreso.quincenal,
      );
      await repo.borrarFuenteIngreso(id);
      expect(await repo.fuentes(), isEmpty);
      expect(
        (await db.select(db.fuentesIngreso).getSingle()).deletedAt,
        isNotNull,
      );
    });
  });

  group('datos para recordatorios', () {
    test(
      'ingresosEsperados: las 2 siguientes por fuente desde hoy (incluido)',
      () async {
        await repo.crearFuenteIngreso(
          nombre: 'Sueldo',
          frecuencia: FrecuenciaIngreso.quincenal,
        );
        await repo.crearFuenteIngreso(
          nombre: 'Freelance',
          frecuencia: FrecuenciaIngreso.mensual,
          diaPago: 20,
        );
        await repo.crearFuenteIngreso(
          nombre: 'Ventas',
          frecuencia: FrecuenciaIngreso.irregular,
          proximaFecha: DateTime(2026, 12, 15),
        );
        await repo.crearFuenteIngreso(
          nombre: 'Sin fecha',
          frecuencia: FrecuenciaIngreso.irregular,
        );
        final r = await repo.ingresosEsperados(hoy: DateTime(2026, 12, 15, 8));
        expect(
          [for (final x in r) '${x.nombre} ${x.fecha.day}/${x.fecha.month}'],
          [
            'Sueldo 15/12',
            'Ventas 15/12',
            'Freelance 20/12',
            'Sueldo 31/12',
            'Freelance 20/1',
          ],
        );
      },
    );

    test('ingresosEsperados: omite fechas hasta el día del último ingreso registrado', () async {
      await repo.crearFuenteIngreso(
        nombre: 'Sueldo',
        frecuencia: FrecuenciaIngreso.quincenal,
      );
      await repo.crearFuenteIngreso(
        nombre: 'Ventas',
        frecuencia: FrecuenciaIngreso.irregular,
        proximaFecha: DateTime(2026, 11, 30),
      );
      // Ya llegó el de hoy (30 nov, quincena): no hay que esperarlo.
      await repo.registrarIngreso(
        monto: 500000,
        fecha: DateTime(2026, 11, 30, 6, 45),
        cuentaId: debito,
      );
      final r = await repo.ingresosEsperados(hoy: DateTime(2026, 11, 30, 7));
      expect(
        [for (final x in r) '${x.nombre} ${x.fecha.day}/${x.fecha.month}'],
        ['Sueldo 15/12'],
      );

      // Un ingreso de días anteriores no quita los de hoy.
      final otro = AppDatabase(NativeDatabase.memory());
      addTearDown(otro.close);
      final repo2 = LanaRepositorio(otro);
      final d2 = await repo2.crearCuenta(
        nombre: 'Débito',
        tipo: TipoCuenta.debito,
      );
      await repo2.crearFuenteIngreso(
        nombre: 'Sueldo',
        frecuencia: FrecuenciaIngreso.quincenal,
      );
      await repo2.registrarIngreso(
        monto: 500000,
        fecha: DateTime(2026, 11, 15),
        cuentaId: d2,
      );
      final r2 = await repo2.ingresosEsperados(hoy: DateTime(2026, 11, 30));
      expect(
        [for (final x in r2) '${x.nombre} ${x.fecha.day}/${x.fecha.month}'],
        ['Sueldo 30/11', 'Sueldo 15/12'],
      );
    });

    test('avisosCompromisos: los pendientes con su monto', () async {
      final luz = await repo.crearGastoFijo(
        nombre: 'Luz',
        monto: 40000,
        diaPago: 10,
      );
      await repo.crearGastoFijo(nombre: 'Gym', monto: 50000, diaPago: 8);
      await repo.registrarGasto(
        monto: 40000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 5),
        gastoFijoId: luz,
      );
      final a = await repo.avisosCompromisos(hoy: DateTime(2026, 12, 6));
      expect(a, hasLength(1));
      expect(a.single, isA<AvisoCompromiso>());
      expect(a.single.nombre, 'Gym');
      expect(a.single.vencimiento, DateTime(2026, 12, 8));
      expect(a.single.monto, 50000);
    });
  });
}
