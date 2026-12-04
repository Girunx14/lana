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

  Future<String> tarjeta(String nombre, {int? corte, int saldo = 100000}) {
    return repo.crearTarjeta(
      nombre: nombre,
      saldoActual: saldo,
      pagoMinimo: 10000,
      diaLimite: 28,
      diaCorte: corte,
    );
  }

  Future<List<String>> cortes(DateTime hoy) async => [
    for (final c in await repo.cortesTarjetas(hoy: hoy))
      '${c.nombre} ${c.fecha.day}/${c.fecha.month}/${c.fecha.year}',
  ];

  test(
    'el siguiente corte de cada tarjeta desde hoy (incluido), por fecha',
    () async {
      await tarjeta('Ayer', corte: 11);
      await tarjeta('Fin', corte: 31);
      await tarjeta('Hoy', corte: 12);
      expect(await cortes(DateTime(2026, 12, 12, 15)), [
        'Hoy 12/12/2026',
        'Fin 31/12/2026',
        'Ayer 11/1/2027',
      ]);
    },
  );

  test('un corte el 31 se recorre al último día del mes', () async {
    await tarjeta('Fin', corte: 31);
    expect(await cortes(DateTime(2027, 2, 5)), ['Fin 28/2/2027']);
  });

  test('una tarjeta sin saldo también avisa', () async {
    await tarjeta('Nueva', corte: 20, saldo: 0);
    expect(await cortes(DateTime(2026, 12, 5)), ['Nueva 20/12/2026']);
  });

  test('omite tarjetas sin día de corte, borradas y préstamos', () async {
    await tarjeta('Sin corte');
    await repo.borrarCuenta(await tarjeta('Borrada', corte: 20));
    await repo.crearPrestamo(
      nombre: 'Coche',
      saldoActual: 500000,
      pagoMensual: 100000,
      diaLimite: 10,
    );
    final coche = await (db.select(
      db.deudas,
    )..where((d) => d.nombre.equals('Coche'))).getSingle();
    await repo.actualizarDeuda(
      id: coche.id,
      nombre: 'Coche',
      saldoActual: 500000,
      pagoMinimo: 100000,
      tasaAnualBp: 0,
      diaLimite: 10,
      diaCorte: 20,
    );
    expect(await cortes(DateTime(2026, 12, 5)), isEmpty);
  });
}
