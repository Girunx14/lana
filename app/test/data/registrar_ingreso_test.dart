import 'package:drift/drift.dart' hide isNull, isNotNull;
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
  late String visa;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LanaRepositorio(db);
    debito =
        (await db
                .into(db.cuentas)
                .insertReturning(
                  CuentasCompanion.insert(
                    nombre: 'Débito',
                    tipo: TipoCuenta.debito,
                  ),
                ))
            .id;
    visa =
        (await db
                .into(db.cuentas)
                .insertReturning(
                  CuentasCompanion.insert(
                    nombre: 'Visa',
                    tipo: TipoCuenta.tarjeta,
                  ),
                ))
            .id;
  });

  tearDown(() => db.close());

  Future<void> sueldoQuincenal() => db
      .into(db.fuentesIngreso)
      .insert(
        FuentesIngresoCompanion.insert(
          nombre: 'Sueldo',
          frecuencia: FrecuenciaIngreso.quincenal,
          cuentaId: Value(debito),
        ),
      );

  Future<GastoFijo> renta({int monto = 800000, int dia = 1}) => db
      .into(db.gastosFijos)
      .insertReturning(
        GastosFijosCompanion.insert(
          nombre: 'Renta',
          monto: monto,
          diaPago: dia,
        ),
      );

  Future<Deuda> tarjeta({
    int saldo = 300000,
    int minimo = 50000,
    int dia = 20,
  }) => db
      .into(db.deudas)
      .insertReturning(
        DeudasCompanion.insert(
          nombre: 'Visa',
          diaLimite: dia,
          saldoInicial: Value(saldo),
          pagoMinimo: Value(minimo),
          cuentaId: Value(visa),
        ),
      );

  Future<List<Asignacion>> asignacionesDe(String ingresoId) => (db.select(
    db.asignaciones,
  )..where((a) => a.ingresoId.equals(ingresoId))).get();

  group('proximosIngresos', () {
    test('mezcla todas las fuentes en orden, sin repetir', () async {
      await sueldoQuincenal();
      await db
          .into(db.fuentesIngreso)
          .insert(
            FuentesIngresoCompanion.insert(
              nombre: 'Freelance',
              frecuencia: FrecuenciaIngreso.mensual,
              diaPago: const Value(15),
            ),
          );
      expect(
        await repo.proximosIngresos(desde: DateTime(2026, 12, 1), cantidad: 4),
        [
          DateTime(2026, 12, 15),
          DateTime(2026, 12, 31),
          DateTime(2027, 1, 15),
          DateTime(2027, 1, 31),
        ],
      );
    });

    test('sin fuentes con fecha: cada 15 días', () async {
      expect(
        await repo.proximosIngresos(desde: DateTime(2026, 12, 1), cantidad: 2),
        [DateTime(2026, 12, 16), DateTime(2026, 12, 31)],
      );
    });

    test('por defecto regresa 6 fechas', () async {
      await sueldoQuincenal();
      expect(
        await repo.proximosIngresos(desde: DateTime(2026, 12, 1)),
        hasLength(6),
      );
    });
  });

  group('compromisosAl', () {
    test(
      'gasto fijo: el siguiente vencimiento desde la fecha (incluida)',
      () async {
        final r = await renta(dia: 15);
        final cs = await repo.compromisosAl(DateTime(2026, 12, 15));
        expect(cs, hasLength(1));
        expect(cs.single.id, 'gastoFijo:${r.id}');
        expect(cs.single.tipo, TipoCompromiso.gastoFijo);
        expect(cs.single.vencimiento, DateTime(2026, 12, 15));
        expect(cs.single.monto, 800000);
        expect(cs.single.yaApartado, 0);
      },
    );

    test('tarjeta: monto es el saldo actual y lleva su mínimo', () async {
      final t = await tarjeta();
      await repo.registrarGasto(
        monto: 20000,
        cuentaId: visa,
        fecha: DateTime(2026, 12, 2),
      );
      final c = (await repo.compromisosAl(DateTime(2026, 12, 5))).single;
      expect(c.id, 'deuda:${t.id}');
      expect(c.tipo, TipoCompromiso.tarjeta);
      expect(c.vencimiento, DateTime(2026, 12, 20));
      expect(c.monto, 320000);
      expect(c.pagoMinimo, 50000);
    });

    test('préstamo: el pago del periodo, sin pasar del saldo', () async {
      await db
          .into(db.deudas)
          .insert(
            DeudasCompanion.insert(
              nombre: 'Préstamo',
              diaLimite: 10,
              saldoInicial: const Value(30000),
              pagoMinimo: const Value(50000),
            ),
          );
      final c = (await repo.compromisosAl(DateTime(2026, 12, 1))).single;
      expect(c.tipo, TipoCompromiso.deuda);
      expect(c.monto, 30000);
    });

    test('deudas en cero y registros borrados no aparecen', () async {
      await tarjeta(saldo: 0);
      await db
          .into(db.gastosFijos)
          .insert(
            GastosFijosCompanion.insert(
              nombre: 'Gym viejo',
              monto: 50000,
              diaPago: 5,
              deletedAt: Value(DateTime(2026, 1, 1)),
            ),
          );
      expect(await repo.compromisosAl(DateTime(2026, 12, 1)), isEmpty);
    });

    test('descuenta lo ya apartado para el mismo vencimiento', () async {
      final r = await renta();
      final ingreso = await db
          .into(db.ingresosRecibidos)
          .insertReturning(
            IngresosRecibidosCompanion.insert(
              monto: 400000,
              fecha: DateTime(2026, 12, 15),
              cuentaId: debito,
            ),
          );
      await db
          .into(db.asignaciones)
          .insert(
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.gastoFijo,
              gastoFijoId: Value(r.id),
              vencimiento: Value(DateTime(2027, 1, 1)),
              monto: 400000,
            ),
          );
      final c = (await repo.compromisosAl(DateTime(2026, 12, 31))).single;
      expect(c.vencimiento, DateTime(2027, 1, 1));
      expect(c.monto, 800000);
      expect(c.yaApartado, 400000);
    });

    test('lo ya pagado en el periodo reduce el monto y lo apartado', () async {
      final r = await renta();
      final ingreso = await db
          .into(db.ingresosRecibidos)
          .insertReturning(
            IngresosRecibidosCompanion.insert(
              monto: 800000,
              fecha: DateTime(2026, 12, 15),
              cuentaId: debito,
            ),
          );
      await db
          .into(db.asignaciones)
          .insert(
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.gastoFijo,
              gastoFijoId: Value(r.id),
              vencimiento: Value(DateTime(2027, 1, 1)),
              monto: 500000,
            ),
          );
      // Pagó 300000 por adelantado (después del vencimiento anterior, 1 de dic).
      await repo.registrarGasto(
        monto: 300000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 20),
        gastoFijoId: r.id,
      );
      final c = (await repo.compromisosAl(DateTime(2026, 12, 31))).single;
      expect(c.monto, 500000);
      expect(c.yaApartado, 200000);
    });

    test('el pago del periodo anterior no cuenta', () async {
      final r = await renta();
      await repo.registrarGasto(
        monto: 800000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 1), // pago del vencimiento del 1 de dic
        gastoFijoId: r.id,
      );
      final c = (await repo.compromisosAl(DateTime(2026, 12, 15))).single;
      expect(c.vencimiento, DateTime(2027, 1, 1));
      expect(c.monto, 800000);
    });
  });

  group('registrarIngreso', () {
    test(
      'guarda el ingreso, las asignaciones con su vencimiento y el libre',
      () async {
        await sueldoQuincenal();
        final r = await renta();
        final t = await tarjeta();

        final reparto = await repo.registrarIngreso(
          monto: 1200000,
          fecha: DateTime(2026, 12, 15),
          cuentaId: debito,
          nota: 'quincena',
        );

        // Tarjeta vence el 20 (obligatoria, saldo completo); renta el 1 de ene
        // (después del 31 de dic: la mitad).
        expect(reparto.libre, 1200000 - 300000 - 400000);

        final ingreso = await db.select(db.ingresosRecibidos).getSingle();
        expect(ingreso.monto, 1200000);
        expect(ingreso.nota, 'quincena');

        final asig = await asignacionesDe(ingreso.id);
        expect(asig, hasLength(3));
        final aTarjeta = asig.firstWhere((a) => a.deudaId == t.id);
        expect(aTarjeta.tipo, TipoAsignacion.deuda);
        expect(aTarjeta.monto, 300000);
        expect(aTarjeta.vencimiento, DateTime(2026, 12, 20));
        final aRenta = asig.firstWhere((a) => a.gastoFijoId == r.id);
        expect(aRenta.tipo, TipoAsignacion.gastoFijo);
        expect(aRenta.monto, 400000);
        expect(aRenta.vencimiento, DateTime(2027, 1, 1));
        final aLibre = asig.firstWhere((a) => a.tipo == TipoAsignacion.libre);
        expect(aLibre.monto, 500000);
        expect(aLibre.vencimiento, isNull);
        expect(asig.fold<int>(0, (s, a) => s + a.monto), 1200000);

        expect(await repo.saldoCuenta(debito), 1200000);
      },
    );

    test('siempre guarda la fila de libre, aunque sea 0', () async {
      await sueldoQuincenal();
      await renta(monto: 900000, dia: 20);
      await repo.registrarIngreso(
        monto: 500000,
        fecha: DateTime(2026, 12, 15),
        cuentaId: debito,
      );
      final libre = await (db.select(
        db.asignaciones,
      )..where((a) => a.tipo.equalsValue(TipoAsignacion.libre))).getSingle();
      expect(libre.monto, 0);
    });

    test('el siguiente ingreso completa lo que el anterior apartó', () async {
      await sueldoQuincenal();
      await renta();
      await repo.registrarIngreso(
        monto: 1000000,
        fecha: DateTime(2026, 12, 15),
        cuentaId: debito,
      );
      final segundo = await repo.registrarIngreso(
        monto: 1000000,
        fecha: DateTime(2026, 12, 31),
        cuentaId: debito,
      );
      // Renta del 1 de ene: ya se apartaron 400000, faltan 400000.
      expect(segundo.libre, 600000);
    });

    test('el número principal usa el libre recién guardado', () async {
      await sueldoQuincenal();
      await renta();
      await repo.registrarIngreso(
        monto: 1000000,
        fecha: DateTime(2026, 12, 15),
        cuentaId: debito,
      );
      final n = await repo.numeroPrincipal(hoy: DateTime(2026, 12, 15));
      expect(n!.libre, 600000);
      expect(n.dias, 16); // del 15 al 30 de dic
      expect(n.alDia, 37500);
    });

    test('si algo falla no se guarda nada', () async {
      await expectLater(
        repo.registrarIngreso(
          monto: 1000,
          fecha: DateTime(2026, 12, 15),
          cuentaId: 'no-existe',
        ),
        throwsA(anything),
      );
      expect(await db.select(db.ingresosRecibidos).get(), isEmpty);
      expect(await db.select(db.asignaciones).get(), isEmpty);
    });
  });
}
