import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/plan_deudas.dart';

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

  Future<String> prestamo(
    String nombre, {
    int saldo = 100000,
    int pago = 10000,
    int tasa = 0,
  }) => repo.crearPrestamo(
    nombre: nombre,
    saldoActual: saldo,
    pagoMensual: pago,
    diaLimite: 10,
    tasaAnualBp: tasa,
  );

  Future<Deuda> deudaDeCuenta(String cuentaId) => (db.select(
    db.deudas,
  )..where((d) => d.cuentaId.equals(cuentaId))).getSingle();

  group('ajustes', () {
    test('sin guardar nada: avalancha y todo en 0', () async {
      final a = await repo.ajustesPlan();
      expect(a.estrategia, EstrategiaDeuda.avalancha);
      expect(a.paraVivir, 0);
      expect(a.metaFondo, 0);
      expect(a.cuentaFondoId, isNull);
      // Leer no escribe.
      expect(await db.select(db.ajustes).get(), isEmpty);
    });

    test('se guardan y se actualizan en una sola fila', () async {
      await repo.guardarAjustesPlan(
        AjustesPlan(
          estrategia: EstrategiaDeuda.bolaDeNieve,
          paraVivir: 350000,
          metaFondo: 2000000,
          cuentaFondoId: debito,
        ),
      );
      var a = await repo.ajustesPlan();
      expect(a.estrategia, EstrategiaDeuda.bolaDeNieve);
      expect(a.paraVivir, 350000);
      expect(a.metaFondo, 2000000);
      expect(a.cuentaFondoId, debito);
      final id = (await db.select(db.ajustes).getSingle()).id;

      await repo.guardarAjustesPlan(const AjustesPlan(paraVivir: 400000));
      a = await repo.ajustesPlan();
      expect(a.estrategia, EstrategiaDeuda.avalancha);
      expect(a.paraVivir, 400000);
      expect(a.metaFondo, 0);
      expect(a.cuentaFondoId, isNull);
      expect((await db.select(db.ajustes).getSingle()).id, id);
    });

    test('rechaza montos negativos', () async {
      await expectLater(
        repo.guardarAjustesPlan(const AjustesPlan(paraVivir: -1)),
        throwsArgumentError,
      );
      await expectLater(
        repo.guardarAjustesPlan(
          AjustesPlan(metaFondo: -1, cuentaFondoId: debito),
        ),
        throwsArgumentError,
      );
      expect(await db.select(db.ajustes).get(), isEmpty);
    });

    test('una meta de fondo necesita una cuenta', () async {
      await expectLater(
        repo.guardarAjustesPlan(const AjustesPlan(metaFondo: 100)),
        throwsArgumentError,
      );
    });

    test('la cuenta del fondo existe y no es tarjeta', () async {
      final visa = await repo.crearTarjeta(
        nombre: 'Visa',
        saldoActual: 0,
        pagoMinimo: 0,
        diaLimite: 20,
      );
      final borrada = await repo.crearCuenta(
        nombre: 'Vieja',
        tipo: TipoCuenta.efectivo,
      );
      await repo.borrarCuenta(borrada);
      for (final id in [visa, borrada, 'no-existe']) {
        await expectLater(
          repo.guardarAjustesPlan(
            AjustesPlan(metaFondo: 100, cuentaFondoId: id),
          ),
          throwsArgumentError,
          reason: id,
        );
      }
    });

    test('si se borra la cuenta del fondo, se lee como null', () async {
      await repo.guardarAjustesPlan(
        AjustesPlan(metaFondo: 100, cuentaFondoId: debito),
      );
      await repo.borrarCuenta(debito);
      final a = await repo.ajustesPlan();
      expect(a.cuentaFondoId, isNull);
      expect(a.metaFondo, 100);
    });
  });

  group('prioridad', () {
    test('se guarda y se quita', () async {
      final id = await prestamo('Coche');
      expect((await repo.deudasPlan()).single.prioridad, isNull);
      await repo.guardarPrioridadDeuda(id, 2);
      expect((await repo.deudasPlan()).single.prioridad, 2);
      await repo.guardarPrioridadDeuda(id, null);
      expect((await repo.deudasPlan()).single.prioridad, isNull);
    });

    test('rechaza menores a 1 y deudas que no existen', () async {
      final id = await prestamo('Coche');
      await expectLater(repo.guardarPrioridadDeuda(id, 0), throwsArgumentError);
      await expectLater(
        repo.guardarPrioridadDeuda('no-existe', 1),
        throwsStateError,
      );
      await repo.borrarDeuda(id);
      await expectLater(repo.guardarPrioridadDeuda(id, 1), throwsStateError);
    });
  });

  group('deudasPlan', () {
    test('usa el saldo real de préstamos y tarjetas', () async {
      final coche = await prestamo(
        'Coche',
        saldo: 900000,
        pago: 45000,
        tasa: 1899,
      );
      final visa = await repo.crearTarjeta(
        nombre: 'Visa',
        saldoActual: 300000,
        pagoMinimo: 50000,
        diaLimite: 20,
        tasaAnualBp: 4550,
      );
      final deudaVisa = await deudaDeCuenta(visa);
      await repo.registrarGasto(
        monto: 20000,
        cuentaId: visa,
        fecha: DateTime(2026, 12, 1),
      );
      await repo.registrarGasto(
        monto: 45000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 2),
        deudaId: coche,
      );

      final porId = {for (final d in await repo.deudasPlan()) d.id: d};
      expect(porId.keys, unorderedEquals([coche, deudaVisa.id]));
      expect(porId[coche]!.nombre, 'Coche');
      expect(porId[coche]!.saldo, 855000);
      expect(porId[coche]!.tasaAnualBp, 1899);
      expect(porId[coche]!.pagoMinimo, 45000);
      expect(porId[deudaVisa.id]!.saldo, 320000);
      expect(porId[deudaVisa.id]!.tasaAnualBp, 4550);
    });

    test('no incluye liquidadas ni borradas', () async {
      final pagada = await prestamo('Pagada', saldo: 5000);
      final borrada = await prestamo('Borrada');
      final viva = await prestamo('Viva');
      await repo.registrarGasto(
        monto: 5000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 2),
        deudaId: pagada,
      );
      await repo.borrarDeuda(borrada);
      expect([for (final d in await repo.deudasPlan()) d.id], [viva]);
    });
  });

  group('planDeDeudas', () {
    test('sin deudas: 0 meses', () async {
      final c = await repo.planDeDeudas(pagoMensual: 0);
      expect(c.plan.meses, 0);
      expect(c.soloMinimos.meses, 0);
    });

    test('compara el plan contra solo mínimos', () async {
      await prestamo('A', saldo: 100000, pago: 10000);
      final c = await repo.planDeDeudas(pagoMensual: 50000);
      expect(c.plan.meses, 2);
      expect(c.soloMinimos.meses, 10);
      expect(c.mesesAhorrados, 8);
    });

    test('respeta la estrategia guardada y la prioridad manual', () async {
      final cara = await prestamo('Cara', saldo: 200000, tasa: 6000);
      final chica = await prestamo('Chica', saldo: 50000, tasa: 1000);

      Future<Map<String, int>> primerMes() async =>
          (await repo.planDeDeudas(pagoMensual: 40000))
              .plan
              .calendario
              .first
              .pagos;

      // Avalancha: los 20,000 extra van a la de mayor tasa.
      expect(await primerMes(), {cara: 30000, chica: 10000});

      await repo.guardarAjustesPlan(
        const AjustesPlan(estrategia: EstrategiaDeuda.bolaDeNieve),
      );
      expect(await primerMes(), {cara: 10000, chica: 30000});

      await repo.guardarPrioridadDeuda(cara, 1);
      expect(await primerMes(), {cara: 30000, chica: 10000});
    });

    test('un pago mensual negativo se rechaza', () async {
      await expectLater(
        repo.planDeDeudas(pagoMensual: -1),
        throwsArgumentError,
      );
    });
  });
}
