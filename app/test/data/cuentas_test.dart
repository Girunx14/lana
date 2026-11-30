import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';

void main() {
  late AppDatabase db;
  late LanaRepositorio repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LanaRepositorio(db);
  });

  tearDown(() => db.close());

  group('crearCuenta', () {
    test(
      'crea efectivo o débito con saldo inicial y nombre sin espacios',
      () async {
        final id = await repo.crearCuenta(
          nombre: '  Nómina  ',
          tipo: TipoCuenta.debito,
          saldoInicial: 150000,
        );
        final c = await (db.select(
          db.cuentas,
        )..where((c) => c.id.equals(id))).getSingle();
        expect(c.nombre, 'Nómina');
        expect(c.tipo, TipoCuenta.debito);
        expect(await repo.saldoCuenta(id), 150000);
      },
    );

    test('rechaza nombre vacío y tipo tarjeta', () async {
      expect(
        () => repo.crearCuenta(nombre: '  ', tipo: TipoCuenta.efectivo),
        throwsArgumentError,
      );
      expect(
        () => repo.crearCuenta(nombre: 'Visa', tipo: TipoCuenta.tarjeta),
        throwsArgumentError,
      );
    });
  });

  group('crearTarjeta', () {
    test('crea la cuenta y su deuda ligada', () async {
      final id = await repo.crearTarjeta(
        nombre: 'Visa',
        saldoActual: 450000,
        pagoMinimo: 30000,
        diaLimite: 20,
        diaCorte: 3,
        tasaAnualBp: 4550,
      );
      final c = await (db.select(
        db.cuentas,
      )..where((c) => c.id.equals(id))).getSingle();
      expect(c.tipo, TipoCuenta.tarjeta);
      final d = await (db.select(
        db.deudas,
      )..where((d) => d.cuentaId.equals(id))).getSingle();
      expect(d.nombre, 'Visa');
      expect(d.saldoInicial, 450000);
      expect(d.pagoMinimo, 30000);
      expect(d.diaLimite, 20);
      expect(d.diaCorte, 3);
      expect(d.tasaAnualBp, 4550);
    });

    test(
      'rechaza días fuera de 1..31 y montos negativos; no deja nada a medias',
      () async {
        expect(
          () => repo.crearTarjeta(
            nombre: 'X',
            saldoActual: 0,
            pagoMinimo: 0,
            diaLimite: 32,
          ),
          throwsArgumentError,
        );
        expect(
          () => repo.crearTarjeta(
            nombre: 'X',
            saldoActual: 0,
            pagoMinimo: 0,
            diaLimite: 5,
            diaCorte: 0,
          ),
          throwsArgumentError,
        );
        expect(
          () => repo.crearTarjeta(
            nombre: 'X',
            saldoActual: -1,
            pagoMinimo: 0,
            diaLimite: 5,
          ),
          throwsArgumentError,
        );
        expect(await db.select(db.cuentas).get(), isEmpty);
        expect(await db.select(db.deudas).get(), isEmpty);
      },
    );
  });

  group('resumenCuentas', () {
    test(
      'en orden de creación, con saldo; tarjetas con lo que debes',
      () async {
        final deb = await repo.crearCuenta(
          nombre: 'Débito',
          tipo: TipoCuenta.debito,
          saldoInicial: 100000,
        );
        final visa = await repo.crearTarjeta(
          nombre: 'Visa',
          saldoActual: 200000,
          pagoMinimo: 10000,
          diaLimite: 20,
        );
        await repo.registrarGasto(
          monto: 5000,
          cuentaId: visa,
          fecha: DateTime(2026, 12, 1),
        );
        await repo.registrarGasto(
          monto: 7000,
          cuentaId: deb,
          fecha: DateTime(2026, 12, 1),
        );

        final r = await repo.resumenCuentas();
        expect([for (final x in r) x.cuenta.nombre], ['Débito', 'Visa']);
        expect(r[0].saldo, 93000);
        expect(r[0].deudaId, isNull);
        expect(r[1].saldo, 205000);
        expect(r[1].deudaId, isNotNull);
      },
    );
  });

  test('borrarCuenta es lógico y en tarjetas borra también su deuda', () async {
    final visa = await repo.crearTarjeta(
      nombre: 'Visa',
      saldoActual: 1000,
      pagoMinimo: 100,
      diaLimite: 20,
    );
    await repo.crearCuenta(nombre: 'Efectivo', tipo: TipoCuenta.efectivo);
    await repo.borrarCuenta(visa);

    expect(
      [for (final x in await repo.resumenCuentas()) x.cuenta.nombre],
      ['Efectivo'],
    );
    final d = await db.select(db.deudas).getSingle();
    expect(d.deletedAt, isNotNull);
    expect(await repo.compromisosAl(DateTime(2026, 12, 1)), isEmpty);
  });

  group('categorías', () {
    test('crearCategoria la agrega al final', () async {
      await repo.crearCategoria('  Mascotas ');
      final cats = await (db.select(
        db.categorias,
      )..orderBy([(c) => OrderingTerm(expression: c.orden)])).get();
      expect(cats.last.nombre, 'Mascotas');
      expect(cats.last.orden, categoriasIniciales.length);
      expect(() => repo.crearCategoria(' '), throwsArgumentError);
    });

    test('borrarCategoria es lógico; "Otros" no se puede borrar', () async {
      final ropa = await (db.select(
        db.categorias,
      )..where((c) => c.nombre.equals('Ropa'))).getSingle();
      await repo.borrarCategoria(ropa.id);
      final fila = await (db.select(
        db.categorias,
      )..where((c) => c.id.equals(ropa.id))).getSingle();
      expect(fila.deletedAt, isNotNull);

      expect(
        () async => repo.borrarCategoria(await repo.idCategoriaOtros()),
        throwsArgumentError,
      );
    });
  });
}
