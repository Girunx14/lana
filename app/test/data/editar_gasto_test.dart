import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';

void main() {
  late AppDatabase db;
  late LanaRepositorio repo;
  late String debito;
  late String efectivo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LanaRepositorio(db);
    debito = await repo.crearCuenta(nombre: 'Débito', tipo: TipoCuenta.debito);
    efectivo = await repo.crearCuenta(
      nombre: 'Efectivo',
      tipo: TipoCuenta.efectivo,
    );
  });

  tearDown(() => db.close());

  test('gastoPorId: lo regresa; null si no existe o está borrado', () async {
    final id = await repo.registrarGasto(
      monto: 10000,
      cuentaId: debito,
      fecha: DateTime(2026, 12, 5, 13),
      nota: 'tacos',
    );
    final g = await repo.gastoPorId(id);
    expect(g!.monto, 10000);
    expect(g.nota, 'tacos');
    expect(await repo.gastoPorId('no-existe'), isNull);
    await repo.borrarGasto(id);
    expect(await repo.gastoPorId(id), isNull);
  });

  test(
    'actualizarGasto cambia monto, cuenta, categoría, fecha y nota',
    () async {
      final comida = await repo.crearCategoria('Antojos');
      final id = await repo.registrarGasto(
        monto: 10000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 5, 13),
        nota: 'tacos',
      );
      final antes = (await repo.gastoPorId(id))!;

      await repo.actualizarGasto(
        id: id,
        monto: 25050,
        cuentaId: efectivo,
        categoriaId: comida,
        fecha: DateTime(2026, 12, 3, 13),
      );

      final g = (await repo.gastoPorId(id))!;
      expect(g.monto, 25050);
      expect(g.cuentaId, efectivo);
      expect(g.categoriaId, comida);
      expect(g.fecha, DateTime(2026, 12, 3, 13));
      expect(g.nota, isNull);
      expect(g.createdAt, antes.createdAt);
      expect(g.updatedAt.isBefore(antes.updatedAt), isFalse);
      expect(await repo.saldoCuenta(debito), 0);
      expect(await repo.saldoCuenta(efectivo), -25050);
    },
  );

  test(
    'sin categoría queda en "Otros"; conserva el vínculo al compromiso',
    () async {
      final comida = await repo.crearCategoria('Antojos');
      final luz = await repo.crearGastoFijo(
        nombre: 'Luz',
        monto: 40000,
        diaPago: 10,
      );
      final id = await repo.registrarGasto(
        monto: 40000,
        cuentaId: debito,
        categoriaId: comida,
        fecha: DateTime(2026, 12, 5),
        gastoFijoId: luz,
      );
      await repo.actualizarGasto(
        id: id,
        monto: 41000,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 5),
        nota: 'con recargo',
      );
      final g = (await repo.gastoPorId(id))!;
      expect(g.categoriaId, await repo.idCategoriaOtros());
      expect(g.gastoFijoId, luz);
      expect(g.nota, 'con recargo');
    },
  );

  test('errores: monto 0 o negativo, gasto inexistente o borrado', () async {
    final id = await repo.registrarGasto(
      monto: 10000,
      cuentaId: debito,
      fecha: DateTime(2026, 12, 5),
    );
    expect(
      () => repo.actualizarGasto(
        id: id,
        monto: 0,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 5),
      ),
      throwsArgumentError,
    );
    expect(
      () => repo.actualizarGasto(
        id: 'no-existe',
        monto: 100,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 5),
      ),
      throwsStateError,
    );
    await repo.borrarGasto(id);
    expect(
      () => repo.actualizarGasto(
        id: id,
        monto: 100,
        cuentaId: debito,
        fecha: DateTime(2026, 12, 5),
      ),
      throwsStateError,
    );
  });
}
