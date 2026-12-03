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

  Future<String> coche() => repo.crearPrestamo(
    nombre: 'Coche',
    saldoActual: 300000,
    pagoMensual: 50000,
    diaLimite: 10,
  );

  Future<Deuda> deuda(String id) async => (await repo.deudaPorId(id))!;

  group('miPlan', () {
    test('es null mientras no definas cuánto necesitas para vivir', () async {
      await coche();
      expect(await repo.miPlan(), isNull);
    });

    test('calcula el pago, ordena las deudas y arma el plan', () async {
      final idCoche = await coche();
      final idMoto = await repo.crearPrestamo(
        nombre: 'Moto',
        saldoActual: 600000,
        pagoMensual: 50000,
        diaLimite: 5,
      );
      await repo.crearGastoFijo(nombre: 'Renta', monto: 300000, diaPago: 1);
      final gym = await repo.crearGastoFijo(
        nombre: 'Gym',
        monto: 90000,
        diaPago: 1,
      );
      await repo.borrarGastoFijo(gym);
      await repo.crearFuenteIngreso(
        nombre: 'Sueldo',
        frecuencia: FrecuenciaIngreso.quincenal,
        montoEstimado: 500000,
      );
      await repo.guardarAjustesPlan(
        AjustesPlan(
          paraVivir: 200000,
          metaFondo: 100000,
          cuentaFondoId: debito,
        ),
      );

      final p = (await repo.miPlan())!;
      expect(p.pagoMensual, 300000);
      expect([for (final d in p.deudas) d.id], [idCoche, idMoto]);
      expect(p.comparacion.plan.meses, 3);
      expect(p.comparacion.soloMinimos.meses, 12);
      expect(p.faltaFondo, 100000);
      expect(p.fuentesSinMonto, isEmpty);
    });

    test('avisa qué fuentes no tienen monto, y se les puede poner', () async {
      final id = await repo.crearFuenteIngreso(
        nombre: 'Sueldo',
        frecuencia: FrecuenciaIngreso.quincenal,
      );
      await repo.guardarAjustesPlan(const AjustesPlan(paraVivir: 100000));
      var p = (await repo.miPlan())!;
      expect([for (final f in p.fuentesSinMonto) f.id], [id]);
      expect(p.pagoMensual, 0);

      await repo.actualizarMontoFuente(id, 500000);
      p = (await repo.miPlan())!;
      expect(p.fuentesSinMonto, isEmpty);
      expect(p.pagoMensual, 800000);
    });

    test('actualizarMontoFuente valida', () async {
      final id = await repo.crearFuenteIngreso(
        nombre: 'Sueldo',
        frecuencia: FrecuenciaIngreso.quincenal,
      );
      await expectLater(repo.actualizarMontoFuente(id, 0), throwsArgumentError);
      await repo.borrarFuenteIngreso(id);
      await expectLater(repo.actualizarMontoFuente(id, 1), throwsStateError);
    });
  });

  group('actualizarDeuda', () {
    Future<void> actualizar(
      String id, {
      String nombre = 'Coche',
      int saldo = 300000,
      int minimo = 50000,
      int tasa = 0,
      int limite = 10,
      int? corte,
      int? prioridad,
    }) => repo.actualizarDeuda(
      id: id,
      nombre: nombre,
      saldoActual: saldo,
      pagoMinimo: minimo,
      tasaAnualBp: tasa,
      diaLimite: limite,
      diaCorte: corte,
      prioridad: prioridad,
    );

    test('el saldo que escribes es el de hoy, con pagos ya hechos', () async {
      final id = await coche();
      await repo.registrarGasto(
        monto: 50000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 1),
        deudaId: id,
      );
      await actualizar(id, saldo: 260000);
      expect(await repo.saldoDeuda(id), 260000);
      // Guardar sin cambiar el saldo no lo mueve.
      await actualizar(id, saldo: 260000, nombre: ' Auto ');
      expect(await repo.saldoDeuda(id), 260000);
      expect((await deuda(id)).nombre, 'Auto');
    });

    test('guarda todos los campos y puede quitar los opcionales', () async {
      final id = await coche();
      await actualizar(
        id,
        minimo: 60000,
        tasa: 1899,
        limite: 12,
        corte: 2,
        prioridad: 1,
      );
      var d = await deuda(id);
      expect(d.pagoMinimo, 60000);
      expect(d.tasaAnualBp, 1899);
      expect(d.diaLimite, 12);
      expect(d.diaCorte, 2);
      expect(d.prioridad, 1);
      await actualizar(id);
      d = await deuda(id);
      expect(d.diaCorte, isNull);
      expect(d.prioridad, isNull);
    });

    test('en una tarjeta también cambia el nombre de la cuenta', () async {
      final cuenta = await repo.crearTarjeta(
        nombre: 'Visa',
        saldoActual: 1000,
        pagoMinimo: 0,
        diaLimite: 20,
      );
      final d = await (db.select(
        db.deudas,
      )..where((d) => d.cuentaId.equals(cuenta))).getSingle();
      await actualizar(d.id, nombre: 'Visa Oro', saldo: 0, minimo: 0);
      final c = await (db.select(
        db.cuentas,
      )..where((c) => c.id.equals(cuenta))).getSingle();
      expect(c.nombre, 'Visa Oro');
      expect(await repo.saldoDeuda(d.id), 0);
    });

    test('valida', () async {
      final id = await coche();
      for (final f in [
        () => actualizar(id, nombre: ' '),
        () => actualizar(id, saldo: -1),
        () => actualizar(id, minimo: -1),
        () => actualizar(id, minimo: 0), // un préstamo siempre tiene pago
        () => actualizar(id, tasa: -1),
        () => actualizar(id, limite: 32),
        () => actualizar(id, corte: 0),
        () => actualizar(id, prioridad: 0),
      ]) {
        await expectLater(f(), throwsArgumentError);
      }
      expect((await deuda(id)).nombre, 'Coche');
      await repo.borrarDeuda(id);
      expect(await repo.deudaPorId(id), isNull);
      await expectLater(actualizar(id), throwsStateError);
    });
  });
}
