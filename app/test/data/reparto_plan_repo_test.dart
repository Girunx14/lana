import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/ingresos.dart';
import 'package:lana/domain/plan_deudas.dart';

final _dic15 = DateTime(2026, 12, 15);

void main() {
  late AppDatabase db;
  late LanaRepositorio repo;
  late String debito;
  late String ahorro;
  late String visa;
  late String coche;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LanaRepositorio(db);
    debito = await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
    ahorro = await repo.crearCuenta(
      nombre: 'Ahorro',
      tipo: TipoCuenta.debito,
      saldoInicial: 40000,
    );
    await repo.crearFuenteIngreso(
      nombre: 'Sueldo',
      frecuencia: FrecuenciaIngreso.quincenal,
    );
    final cuentaVisa = await repo.crearTarjeta(
      nombre: 'Visa',
      saldoActual: 300000,
      pagoMinimo: 50000,
      diaLimite: 20,
      tasaAnualBp: 6000,
    );
    visa = (await (db.select(
      db.deudas,
    )..where((d) => d.cuentaId.equals(cuentaVisa))).getSingle()).id;
    coche = await repo.crearPrestamo(
      nombre: 'Coche',
      saldoActual: 200000,
      pagoMensual: 45000,
      diaLimite: 18,
      tasaAnualBp: 1899,
    );
  });

  tearDown(() => db.close());

  Future<void> activarPlan({
    EstrategiaDeuda estrategia = EstrategiaDeuda.avalancha,
    int metaFondo = 0,
  }) => repo.guardarAjustesPlan(
    AjustesPlan(
      estrategia: estrategia,
      paraVivir: 300000,
      metaFondo: metaFondo,
      cuentaFondoId: metaFondo > 0 ? ahorro : null,
    ),
  );

  Map<String, int> montos(PropuestaReparto p) => {
    for (final l in p.lineas) l.nombre: l.monto,
  };

  test('sin monto para vivir el plan está apagado', () async {
    await repo.guardarAjustesPlan(
      AjustesPlan(metaFondo: 100000, cuentaFondoId: ahorro),
    );
    final p = await repo.proponerReparto(monto: 500000, fecha: _dic15);
    expect(montos(p), {'Coche': 45000, 'Visa': 300000});
    expect(p.fondo, 0);
    expect(p.libre, 155000);
  });

  test('propone vivir, fondo hasta su meta y extra a la más cara', () async {
    await activarPlan(metaFondo: 100000);
    final p = await repo.proponerReparto(monto: 500000, fecha: _dic15);
    // 500,000 - 95,000 de mínimos - 300,000 - 60,000 = 45,000 de extra.
    expect(montos(p), {'Coche': 45000, 'Visa': 95000});
    expect(
      {for (final l in p.lineas) l.nombre: l.extra},
      {'Coche': 0, 'Visa': 45000},
    );
    expect(p.fondo, 60000);
    expect(p.libre, 300000);
  });

  test('con la meta del fondo cumplida no se aparta más', () async {
    await activarPlan(metaFondo: 40000);
    final p = await repo.proponerReparto(monto: 500000, fecha: _dic15);
    expect(p.fondo, 0);
    expect(montos(p), {'Coche': 45000, 'Visa': 155000});
  });

  test('respeta la estrategia y la prioridad', () async {
    await activarPlan(estrategia: EstrategiaDeuda.bolaDeNieve);
    var p = await repo.proponerReparto(monto: 500000, fecha: _dic15);
    expect(montos(p), {'Coche': 150000, 'Visa': 50000});
    await repo.guardarPrioridadDeuda(visa, 1);
    p = await repo.proponerReparto(monto: 500000, fecha: _dic15);
    expect(montos(p), {'Coche': 45000, 'Visa': 155000});
  });

  test('registrarIngreso guarda el mismo reparto, con el fondo', () async {
    await activarPlan(metaFondo: 100000);
    final r = await repo.registrarIngreso(
      monto: 500000,
      fecha: _dic15,
      cuentaId: debito,
    );
    expect(r.fondo, 60000);
    final asig = await db.select(db.asignaciones).get();
    expect(asig, hasLength(4));
    expect(asig.fold<int>(0, (s, a) => s + a.monto), 500000);
    expect(asig.firstWhere((a) => a.deudaId == visa).monto, 95000);
    final fondo = asig.firstWhere((a) => a.tipo == TipoAsignacion.fondo);
    expect(fondo.monto, 60000);
    expect(fondo.vencimiento, isNull);
    expect((await repo.numeroPrincipal(hoy: _dic15))!.libre, 300000);
  });

  test('el siguiente ingreso descuenta el extra ya apartado', () async {
    await activarPlan();
    await repo.registrarIngreso(monto: 500000, fecha: _dic15, cuentaId: debito);
    final p = await repo.proponerReparto(
      monto: 500000,
      fecha: DateTime(2026, 12, 16),
    );
    // A la Visa le faltan 145,000 de saldo; el resto va al coche.
    expect(montos(p), {'Visa': 145000, 'Coche': 55000});
    expect(p.libre, 300000);
  });

  group('guardarIngreso', () {
    test('guarda el fondo y lo resta del libre', () async {
      await repo.guardarIngreso(
        monto: 500000,
        fecha: _dic15,
        cuentaId: debito,
        asignaciones: {'deuda:$coche': 45000},
        fondo: 60000,
      );
      final asig = await db.select(db.asignaciones).get();
      expect(
        {for (final a in asig) a.tipo: a.monto},
        {
          TipoAsignacion.deuda: 45000,
          TipoAsignacion.fondo: 60000,
          TipoAsignacion.libre: 395000,
        },
      );
    });

    test('rechaza un fondo negativo o que no cabe en el ingreso', () async {
      for (final fondo in [-1, 100001]) {
        await expectLater(
          repo.guardarIngreso(
            monto: 100000,
            fecha: _dic15,
            cuentaId: debito,
            asignaciones: const {},
            fondo: fondo,
          ),
          throwsArgumentError,
        );
      }
      expect(await db.select(db.ingresosRecibidos).get(), isEmpty);
    });
  });
}
