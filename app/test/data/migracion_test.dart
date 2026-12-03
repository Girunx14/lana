import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/data/database.dart';
import 'package:lana/data/repositorio.dart';
import 'package:lana/domain/plan_deudas.dart';

/// Esquema de la versión 1, tal como está en los teléfonos. No se modifica.
const _base =
    '"id" TEXT NOT NULL, "created_at" INTEGER NOT NULL, '
    '"updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL';
const _esquemaV1 = [
  'CREATE TABLE "cuentas" ($_base, "nombre" TEXT NOT NULL, '
      '"tipo" TEXT NOT NULL, "saldo_inicial" INTEGER NOT NULL DEFAULT 0, '
      'PRIMARY KEY ("id"))',
  'CREATE TABLE "categorias" ($_base, "nombre" TEXT NOT NULL, '
      '"orden" INTEGER NOT NULL DEFAULT 0, PRIMARY KEY ("id"))',
  'CREATE TABLE "deudas" ($_base, "nombre" TEXT NOT NULL, '
      '"saldo_inicial" INTEGER NOT NULL DEFAULT 0, '
      '"tasa_anual_bp" INTEGER NOT NULL DEFAULT 0, '
      '"pago_minimo" INTEGER NOT NULL DEFAULT 0, '
      '"dia_limite" INTEGER NOT NULL, "dia_corte" INTEGER NULL, '
      '"cuenta_id" TEXT NULL REFERENCES cuentas (id), PRIMARY KEY ("id"))',
  'CREATE TABLE "gastos_fijos" ($_base, "nombre" TEXT NOT NULL, '
      '"monto" INTEGER NOT NULL CHECK("monto" >= 0), '
      '"dia_pago" INTEGER NOT NULL, '
      '"categoria_id" TEXT NULL REFERENCES categorias (id), '
      'PRIMARY KEY ("id"))',
  'CREATE TABLE "fuentes_ingreso" ($_base, "nombre" TEXT NOT NULL, '
      '"monto_estimado" INTEGER NOT NULL DEFAULT 0, '
      '"frecuencia" TEXT NOT NULL, "dia_pago" INTEGER NULL, '
      '"proxima_fecha" INTEGER NULL, '
      '"cuenta_id" TEXT NULL REFERENCES cuentas (id), PRIMARY KEY ("id"))',
  'CREATE TABLE "ingresos_recibidos" ($_base, '
      '"monto" INTEGER NOT NULL CHECK("monto" >= 0), '
      '"fecha" INTEGER NOT NULL, '
      '"cuenta_id" TEXT NOT NULL REFERENCES cuentas (id), '
      '"fuente_id" TEXT NULL REFERENCES fuentes_ingreso (id), '
      '"nota" TEXT NULL, PRIMARY KEY ("id"))',
  'CREATE TABLE "gastos" ($_base, '
      '"monto" INTEGER NOT NULL CHECK("monto" >= 0), '
      '"fecha" INTEGER NOT NULL, '
      '"cuenta_id" TEXT NOT NULL REFERENCES cuentas (id), '
      '"categoria_id" TEXT NULL REFERENCES categorias (id), '
      '"nota" TEXT NULL, '
      '"gasto_fijo_id" TEXT NULL REFERENCES gastos_fijos (id), '
      '"deuda_id" TEXT NULL REFERENCES deudas (id), PRIMARY KEY ("id"))',
  'CREATE TABLE "asignaciones" ($_base, '
      '"ingreso_id" TEXT NOT NULL REFERENCES ingresos_recibidos (id), '
      '"tipo" TEXT NOT NULL, '
      '"gasto_fijo_id" TEXT NULL REFERENCES gastos_fijos (id), '
      '"deuda_id" TEXT NULL REFERENCES deudas (id), '
      '"vencimiento" INTEGER NULL, '
      '"monto" INTEGER NOT NULL CHECK("monto" >= 0), PRIMARY KEY ("id"))',
  'CREATE TABLE "transferencias" ($_base, '
      '"origen_id" TEXT NOT NULL REFERENCES cuentas (id), '
      '"destino_id" TEXT NOT NULL REFERENCES cuentas (id), '
      '"monto" INTEGER NOT NULL CHECK("monto" >= 0), '
      '"fecha" INTEGER NOT NULL, "nota" TEXT NULL, PRIMARY KEY ("id"))',
];

void main() {
  late AppDatabase db;
  late LanaRepositorio repo;

  setUp(() {
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final sql in _esquemaV1) {
            raw.execute(sql);
          }
          raw.execute(
            'INSERT INTO categorias (id, created_at, updated_at, nombre) '
            "VALUES ('otros', 1, 1, 'Otros')",
          );
          raw.execute(
            'INSERT INTO cuentas (id, created_at, updated_at, nombre, tipo) '
            "VALUES ('debito', 1, 1, 'Débito', 'debito')",
          );
          raw.execute(
            'INSERT INTO deudas (id, created_at, updated_at, nombre, '
            'saldo_inicial, tasa_anual_bp, pago_minimo, dia_limite) '
            "VALUES ('coche', 1, 1, 'Coche', 900000, 1899, 45000, 10)",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    repo = LanaRepositorio(db);
  });

  tearDown(() => db.close());

  test('de la versión 1 a la 2 conserva los datos', () async {
    final deuda = await db.select(db.deudas).getSingle();
    expect(deuda.id, 'coche');
    expect(deuda.saldoInicial, 900000);
    expect(deuda.tasaAnualBp, 1899);
    expect(deuda.prioridad, isNull);
    // Las categorías iniciales no se vuelven a crear.
    expect(await db.select(db.categorias).get(), hasLength(1));

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 2);
  });

  test('después de migrar, los ajustes y la prioridad funcionan', () async {
    await repo.guardarPrioridadDeuda('coche', 1);
    await repo.guardarAjustesPlan(
      const AjustesPlan(
        estrategia: EstrategiaDeuda.bolaDeNieve,
        paraVivir: 300000,
        metaFondo: 1000000,
        cuentaFondoId: 'debito',
      ),
    );
    expect((await repo.deudasPlan()).single.prioridad, 1);
    final ajustes = await repo.ajustesPlan();
    expect(ajustes.estrategia, EstrategiaDeuda.bolaDeNieve);
    expect(ajustes.cuentaFondoId, 'debito');
  });
}
