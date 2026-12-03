import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/ingresos.dart';
import '../domain/plan_deudas.dart';

String nuevoId() => const Uuid().v4();

enum TipoCuenta { efectivo, debito, tarjeta }

enum TipoAsignacion { gastoFijo, deuda, libre, fondo }

mixin ColumnasBase on Table {
  TextColumn get id => text().clientDefault(nuevoId)();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('Cuenta')
class Cuentas extends Table with ColumnasBase {
  TextColumn get nombre => text()();
  TextColumn get tipo => textEnum<TipoCuenta>()();
  IntColumn get saldoInicial => integer().withDefault(const Constant(0))();
}

@DataClassName('Categoria')
class Categorias extends Table with ColumnasBase {
  TextColumn get nombre => text()();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

@DataClassName('Deuda')
class Deudas extends Table with ColumnasBase {
  TextColumn get nombre => text()();
  IntColumn get saldoInicial => integer().withDefault(const Constant(0))();
  IntColumn get tasaAnualBp => integer().withDefault(const Constant(0))();
  IntColumn get pagoMinimo => integer().withDefault(const Constant(0))();
  IntColumn get diaLimite => integer()();
  IntColumn get diaCorte => integer().nullable()();
  TextColumn get cuentaId => text().nullable().references(Cuentas, #id)();
  IntColumn get prioridad => integer().nullable()();
}

@DataClassName('GastoFijo')
class GastosFijos extends Table with ColumnasBase {
  TextColumn get nombre => text()();
  // ignore: recursive_getters
  IntColumn get monto => integer().check(monto.isBiggerOrEqualValue(0))();
  IntColumn get diaPago => integer()();
  TextColumn get categoriaId => text().nullable().references(Categorias, #id)();
}

@DataClassName('FuenteIngreso')
class FuentesIngreso extends Table with ColumnasBase {
  TextColumn get nombre => text()();
  IntColumn get montoEstimado => integer().withDefault(const Constant(0))();
  TextColumn get frecuencia => textEnum<FrecuenciaIngreso>()();
  IntColumn get diaPago => integer().nullable()();
  DateTimeColumn get proximaFecha => dateTime().nullable()();
  TextColumn get cuentaId => text().nullable().references(Cuentas, #id)();
}

@DataClassName('IngresoRecibido')
class IngresosRecibidos extends Table with ColumnasBase {
  // ignore: recursive_getters
  IntColumn get monto => integer().check(monto.isBiggerOrEqualValue(0))();
  DateTimeColumn get fecha => dateTime()();
  TextColumn get cuentaId => text().references(Cuentas, #id)();
  TextColumn get fuenteId =>
      text().nullable().references(FuentesIngreso, #id)();
  TextColumn get nota => text().nullable()();
}

@DataClassName('Gasto')
class Gastos extends Table with ColumnasBase {
  // ignore: recursive_getters
  IntColumn get monto => integer().check(monto.isBiggerOrEqualValue(0))();
  DateTimeColumn get fecha => dateTime()();
  TextColumn get cuentaId => text().references(Cuentas, #id)();
  TextColumn get categoriaId => text().nullable().references(Categorias, #id)();
  TextColumn get nota => text().nullable()();
  TextColumn get gastoFijoId =>
      text().nullable().references(GastosFijos, #id)();
  TextColumn get deudaId => text().nullable().references(Deudas, #id)();
}

@DataClassName('Asignacion')
class Asignaciones extends Table with ColumnasBase {
  TextColumn get ingresoId => text().references(IngresosRecibidos, #id)();
  TextColumn get tipo => textEnum<TipoAsignacion>()();
  TextColumn get gastoFijoId =>
      text().nullable().references(GastosFijos, #id)();
  TextColumn get deudaId => text().nullable().references(Deudas, #id)();
  DateTimeColumn get vencimiento => dateTime().nullable()();
  // ignore: recursive_getters
  IntColumn get monto => integer().check(monto.isBiggerOrEqualValue(0))();
}

@DataClassName('Transferencia')
class Transferencias extends Table with ColumnasBase {
  @ReferenceName('transferenciasSalientes')
  TextColumn get origenId => text().references(Cuentas, #id)();
  @ReferenceName('transferenciasEntrantes')
  TextColumn get destinoId => text().references(Cuentas, #id)();
  // ignore: recursive_getters
  IntColumn get monto => integer().check(monto.isBiggerOrEqualValue(0))();
  DateTimeColumn get fecha => dateTime()();
  TextColumn get nota => text().nullable()();
}

@DataClassName('Ajuste')
class Ajustes extends Table with ColumnasBase {
  TextColumn get estrategia =>
      textEnum<EstrategiaDeuda>().withDefault(const Constant('avalancha'))();
  IntColumn get paraVivir => integer().withDefault(const Constant(0))();
  IntColumn get metaFondo => integer().withDefault(const Constant(0))();
  TextColumn get cuentaFondoId => text().nullable().references(Cuentas, #id)();
}
