import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';
import 'package:lana/domain/reparto.dart';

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

  group('crearGastoFijo', () {
    test('lo guarda', () async {
      final id = await repo.crearGastoFijo(
        nombre: ' Renta ',
        monto: 800000,
        diaPago: 1,
      );
      final g = await (db.select(
        db.gastosFijos,
      )..where((g) => g.id.equals(id))).getSingle();
      expect(g.nombre, 'Renta');
      expect(g.monto, 800000);
      expect(g.diaPago, 1);
    });

    test('rechaza nombre vacío, monto <= 0 y día inválido', () async {
      expect(
        () => repo.crearGastoFijo(nombre: '', monto: 1, diaPago: 1),
        throwsArgumentError,
      );
      expect(
        () => repo.crearGastoFijo(nombre: 'x', monto: 0, diaPago: 1),
        throwsArgumentError,
      );
      expect(
        () => repo.crearGastoFijo(nombre: 'x', monto: 1, diaPago: 0),
        throwsArgumentError,
      );
    });
  });

  group('crearPrestamo', () {
    test('es una deuda sin cuenta', () async {
      final id = await repo.crearPrestamo(
        nombre: 'Coche',
        saldoActual: 9000000,
        pagoMensual: 450000,
        diaLimite: 10,
        tasaAnualBp: 1899,
      );
      final d = await (db.select(
        db.deudas,
      )..where((d) => d.id.equals(id))).getSingle();
      expect(d.cuentaId, isNull);
      expect(d.saldoInicial, 9000000);
      expect(d.pagoMinimo, 450000);
      expect(d.diaLimite, 10);
      expect(d.tasaAnualBp, 1899);
    });

    test('rechaza saldo o pago <= 0 y día inválido', () async {
      expect(
        () => repo.crearPrestamo(
          nombre: 'x',
          saldoActual: 0,
          pagoMensual: 1,
          diaLimite: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.crearPrestamo(
          nombre: 'x',
          saldoActual: 1,
          pagoMensual: 0,
          diaLimite: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.crearPrestamo(
          nombre: 'x',
          saldoActual: 1,
          pagoMensual: 1,
          diaLimite: 40,
        ),
        throwsArgumentError,
      );
    });
  });

  group('borrar', () {
    test('gasto fijo y préstamo: lógico', () async {
      final g = await repo.crearGastoFijo(nombre: 'Gym', monto: 1, diaPago: 1);
      final p = await repo.crearPrestamo(
        nombre: 'P',
        saldoActual: 1,
        pagoMensual: 1,
        diaLimite: 1,
      );
      await repo.borrarGastoFijo(g);
      await repo.borrarDeuda(p);
      expect(
        await repo.resumenCompromisos(hoy: DateTime(2026, 12, 1)),
        isEmpty,
      );
      expect(
        (await db.select(db.gastosFijos).getSingle()).deletedAt,
        isNotNull,
      );
    });

    test('una tarjeta no se borra como deuda', () async {
      final visa = await repo.crearTarjeta(
        nombre: 'Visa',
        saldoActual: 1000,
        pagoMinimo: 100,
        diaLimite: 20,
      );
      final d = await (db.select(
        db.deudas,
      )..where((d) => d.cuentaId.equals(visa))).getSingle();
      expect(() => repo.borrarDeuda(d.id), throwsArgumentError);
    });
  });

  group('resumenCompromisos', () {
    test(
      'nombres, ids reales, tipos, orden por vencimiento y montos',
      () async {
        final renta = await repo.crearGastoFijo(
          nombre: 'Renta',
          monto: 800000,
          diaPago: 1,
        );
        final luz = await repo.crearGastoFijo(
          nombre: 'Luz',
          monto: 40000,
          diaPago: 31,
        );
        final visa = await repo.crearTarjeta(
          nombre: 'Visa',
          saldoActual: 300000,
          pagoMinimo: 50000,
          diaLimite: 20,
        );
        final coche = await repo.crearPrestamo(
          nombre: 'Coche',
          saldoActual: 900000,
          pagoMensual: 45000,
          diaLimite: 10,
        );

        final r = await repo.resumenCompromisos(hoy: DateTime(2026, 12, 5));
        expect(
          [for (final c in r) c.nombre],
          ['Coche', 'Visa', 'Luz', 'Renta'],
        );
        expect(
          [for (final c in r) c.vencimiento],
          [
            DateTime(2026, 12, 10),
            DateTime(2026, 12, 20),
            DateTime(2026, 12, 31),
            DateTime(2027, 1, 1),
          ],
        );
        expect(r[0].id, coche);
        expect(r[0].tipo, TipoCompromiso.deuda);
        expect(r[0].pendiente, 45000);
        expect(r[1].tipo, TipoCompromiso.tarjeta);
        expect(r[1].pendiente, 300000);
        expect(r[1].pagoMinimo, 50000);
        expect(r[2].id, luz);
        expect(r[3].id, renta);
        expect(r[3].tipo, TipoCompromiso.gastoFijo);
        final deudaVisa = await (db.select(
          db.deudas,
        )..where((d) => d.cuentaId.equals(visa))).getSingle();
        expect(r[1].id, deudaVisa.id);
      },
    );

    test('refleja lo pagado y lo apartado', () async {
      final renta = await repo.crearGastoFijo(
        nombre: 'Renta',
        monto: 800000,
        diaPago: 1,
      );
      await db
          .into(db.fuentesIngreso)
          .insert(
            FuentesIngresoCompanion.insert(
              nombre: 'Sueldo',
              frecuencia: FrecuenciaIngreso.quincenal,
            ),
          );
      await repo.registrarIngreso(
        monto: 1000000,
        fecha: DateTime(2026, 12, 15),
        cuentaId: debito,
      );
      var c = (await repo.resumenCompromisos(hoy: DateTime(2026, 12, 16)))
          .single;
      expect(c.pendiente, 800000);
      expect(c.apartado, 400000);

      await repo.registrarGasto(
        monto: 800000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 20),
        gastoFijoId: renta,
      );
      c = (await repo.resumenCompromisos(hoy: DateTime(2026, 12, 21))).single;
      expect(c.pendiente, 0);
      expect(c.apartado, 0);
    });
  });
}
