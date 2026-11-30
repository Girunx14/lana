import 'package:drift/drift.dart';

import '../domain/fechas.dart';
import '../domain/ingresos.dart';
import '../domain/libre.dart';
import '../domain/reparto.dart';
import 'database.dart';

class LanaRepositorio {
  LanaRepositorio(this.db);

  final AppDatabase db;

  Future<String> idCategoriaOtros() async {
    final categoria =
        await (db.select(db.categorias)
              ..where((c) => c.nombre.equals('Otros') & c.deletedAt.isNull())
              ..limit(1))
            .getSingle();
    return categoria.id;
  }

  Future<String> registrarGasto({
    required int monto,
    required String cuentaId,
    String? categoriaId,
    required DateTime fecha,
    String? nota,
    String? gastoFijoId,
    String? deudaId,
  }) async {
    if (monto <= 0) {
      throw ArgumentError.value(monto, 'monto', 'debe ser mayor a 0');
    }

    final catId = categoriaId ?? await idCategoriaOtros();
    final gasto = await db
        .into(db.gastos)
        .insertReturning(
          GastosCompanion.insert(
            monto: monto,
            fecha: fecha,
            cuentaId: cuentaId,
            categoriaId: Value(catId),
            nota: Value(nota),
            gastoFijoId: Value(gastoFijoId),
            deudaId: Value(deudaId),
          ),
        );
    return gasto.id;
  }

  Future<void> borrarGasto(String id) async {
    final ahora = DateTime.now();
    await (db.update(db.gastos)..where((g) => g.id.equals(id))).write(
      GastosCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
    );
  }

  Future<int> saldoCuenta(String cuentaId) async {
    final cuenta = await (db.select(
      db.cuentas,
    )..where((c) => c.id.equals(cuentaId) & c.deletedAt.isNull())).getSingle();
    if (cuenta.tipo == TipoCuenta.tarjeta) {
      throw ArgumentError.value(
        cuentaId,
        'cuentaId',
        'las tarjetas llevan su saldo en deudas',
      );
    }

    final ingresos = await _sumarPorId(
      'SELECT COALESCE(SUM(monto), 0) AS total '
      'FROM ingresos_recibidos WHERE cuenta_id = ? AND deleted_at IS NULL',
      cuentaId,
    );
    final gastos = await _sumarPorId(
      'SELECT COALESCE(SUM(monto), 0) AS total '
      'FROM gastos WHERE cuenta_id = ? AND deleted_at IS NULL',
      cuentaId,
    );
    final entrantes = await _sumarPorId(
      'SELECT COALESCE(SUM(monto), 0) AS total '
      'FROM transferencias WHERE destino_id = ? AND deleted_at IS NULL',
      cuentaId,
    );
    final salientes = await _sumarPorId(
      'SELECT COALESCE(SUM(monto), 0) AS total '
      'FROM transferencias WHERE origen_id = ? AND deleted_at IS NULL',
      cuentaId,
    );

    return cuenta.saldoInicial + ingresos - gastos + entrantes - salientes;
  }

  Future<int> saldoDeuda(String deudaId) async {
    final deuda = await (db.select(
      db.deudas,
    )..where((d) => d.id.equals(deudaId) & d.deletedAt.isNull())).getSingle();

    final compras = deuda.cuentaId == null
        ? 0
        : await _sumarPorId(
            'SELECT COALESCE(SUM(monto), 0) AS total '
            'FROM gastos WHERE cuenta_id = ? AND deleted_at IS NULL',
            deuda.cuentaId!,
          );
    final pagos = await _sumarPorId(
      'SELECT COALESCE(SUM(monto), 0) AS total '
      'FROM gastos WHERE deuda_id = ? AND deleted_at IS NULL',
      deudaId,
    );

    return deuda.saldoInicial + compras - pagos;
  }

  Future<IngresoRecibido?> ultimoIngreso() {
    return (db.select(db.ingresosRecibidos)
          ..where((i) => i.deletedAt.isNull())
          ..orderBy([
            (i) => OrderingTerm.desc(i.fecha),
            (i) => OrderingTerm.desc(i.createdAt),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<DateTime?> proximoIngresoEsperado({required DateTime desde}) async {
    final base = soloFecha(desde);
    final fuentes = await (db.select(
      db.fuentesIngreso,
    )..where((f) => f.deletedAt.isNull())).get();

    DateTime? masCercana;
    for (final fuente in fuentes) {
      DateTime? candidata;
      switch (fuente.frecuencia) {
        case FrecuenciaIngreso.quincenal:
          candidata = proximasFechasDeIngreso(
            frecuencia: FrecuenciaIngreso.quincenal,
            desde: base,
            cantidad: 1,
          ).first;
        case FrecuenciaIngreso.mensual:
          if (fuente.diaPago != null) {
            candidata = proximasFechasDeIngreso(
              frecuencia: FrecuenciaIngreso.mensual,
              desde: base,
              diaDePago: fuente.diaPago,
              cantidad: 1,
            ).first;
          }
        case FrecuenciaIngreso.irregular:
          if (fuente.proximaFecha != null) {
            final fecha = soloFecha(fuente.proximaFecha!);
            if (fecha.isAfter(base)) {
              candidata = fecha;
            }
          }
      }

      if (candidata != null &&
          (masCercana == null || candidata.isBefore(masCercana))) {
        masCercana = candidata;
      }
    }

    return masCercana;
  }

  Future<NumeroPrincipal?> numeroPrincipal({required DateTime hoy}) async {
    final ingreso = await ultimoIngreso();
    if (ingreso == null) {
      return null;
    }

    final filaLibre = await db
        .customSelect(
          'SELECT COALESCE(SUM(monto), 0) AS total '
          'FROM asignaciones '
          'WHERE ingreso_id = ? AND tipo = ? AND deleted_at IS NULL',
          variables: [
            Variable.withString(ingreso.id),
            Variable.withString(TipoAsignacion.libre.name),
          ],
        )
        .getSingle();
    final asignadoALibre = filaLibre.read<int>('total');

    final inicioPeriodo = soloFecha(ingreso.fecha);
    final gastosDb =
        await (db.select(db.gastos)..where(
              (g) =>
                  g.deletedAt.isNull() &
                  g.fecha.isBiggerOrEqualValue(inicioPeriodo),
            ))
            .get();

    final gastosPeriodo = [
      for (final g in gastosDb)
        GastoDelPeriodo(
          montoCentavos: g.monto,
          fecha: g.fecha,
          esPagoDeCompromiso: g.gastoFijoId != null || g.deudaId != null,
        ),
    ];

    final proximo = await proximoIngresoEsperado(desde: ingreso.fecha);

    return calcularNumeroPrincipal(
      hoy: hoy,
      asignadoALibre: asignadoALibre,
      fechaUltimoIngreso: ingreso.fecha,
      proximoIngresoEsperado: proximo,
      gastos: gastosPeriodo,
    );
  }

  Future<int> _sumarPorId(String sql, String id) async {
    final fila = await db
        .customSelect(sql, variables: [Variable.withString(id)])
        .getSingle();
    return fila.read<int>('total');
  }

  Future<List<DateTime>> proximosIngresos({
    required DateTime desde,
    int cantidad = 6,
  }) async {
    final base = soloFecha(desde);
    final fuentes = await (db.select(
      db.fuentesIngreso,
    )..where((f) => f.deletedAt.isNull())).get();

    final fechas = <DateTime>{};
    for (final fuente in fuentes) {
      switch (fuente.frecuencia) {
        case FrecuenciaIngreso.quincenal:
          fechas.addAll(
            proximasFechasDeIngreso(
              frecuencia: FrecuenciaIngreso.quincenal,
              desde: base,
              cantidad: cantidad,
            ),
          );
        case FrecuenciaIngreso.mensual:
          if (fuente.diaPago != null) {
            fechas.addAll(
              proximasFechasDeIngreso(
                frecuencia: FrecuenciaIngreso.mensual,
                desde: base,
                diaDePago: fuente.diaPago,
                cantidad: cantidad,
              ),
            );
          }
        case FrecuenciaIngreso.irregular:
          if (fuente.proximaFecha != null) {
            final fecha = soloFecha(fuente.proximaFecha!);
            if (fecha.isAfter(base)) {
              fechas.add(fecha);
            }
          }
      }
    }

    if (fechas.isEmpty) {
      return proximasFechasDeIngreso(
        frecuencia: FrecuenciaIngreso.irregular,
        desde: base,
        cantidad: cantidad,
      );
    }

    final ordenadas = fechas.toList()..sort();
    return ordenadas.length > cantidad
        ? ordenadas.sublist(0, cantidad)
        : ordenadas;
  }

  Future<List<Compromiso>> compromisosAl(DateTime fecha) async {
    final base = soloFecha(fecha);
    final diaAnterior = DateTime(base.year, base.month, base.day - 1);

    final gastosFijos =
        await (db.select(db.gastosFijos)
              ..where((g) => g.deletedAt.isNull())
              ..orderBy([(g) => OrderingTerm.asc(g.createdAt)]))
            .get();
    final deudas =
        await (db.select(db.deudas)
              ..where((d) => d.deletedAt.isNull())
              ..orderBy([(d) => OrderingTerm.asc(d.createdAt)]))
            .get();

    final resultado = <Compromiso>[];

    for (final gf in gastosFijos) {
      final vencimiento = siguienteMensual(diaAnterior, gf.diaPago);
      final anterior = _vencimientoAnterior(vencimiento, gf.diaPago);

      final gastosDeGf =
          await (db.select(db.gastos)..where(
                (g) => g.gastoFijoId.equals(gf.id) & g.deletedAt.isNull(),
              ))
              .get();
      var pagado = 0;
      for (final g in gastosDeGf) {
        if (soloFecha(g.fecha).isAfter(anterior)) {
          pagado += g.monto;
        }
      }

      final asignacionesDeGf =
          await (db.select(db.asignaciones)..where(
                (a) => a.gastoFijoId.equals(gf.id) & a.deletedAt.isNull(),
              ))
              .get();
      var asignado = 0;
      for (final a in asignacionesDeGf) {
        if (a.vencimiento != null && soloFecha(a.vencimiento!) == vencimiento) {
          asignado += a.monto;
        }
      }

      resultado.add(
        Compromiso(
          id: 'gastoFijo:${gf.id}',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: vencimiento,
          monto: _max(0, gf.monto - pagado),
          yaApartado: _max(0, asignado - pagado),
        ),
      );
    }

    for (final deuda in deudas) {
      final saldo = await saldoDeuda(deuda.id);
      if (saldo <= 0) {
        continue;
      }

      final vencimiento = siguienteMensual(diaAnterior, deuda.diaLimite);
      final anterior = _vencimientoAnterior(vencimiento, deuda.diaLimite);

      final gastosDeDeuda = await (db.select(
        db.gastos,
      )..where((g) => g.deudaId.equals(deuda.id) & g.deletedAt.isNull())).get();
      var pagado = 0;
      for (final g in gastosDeDeuda) {
        if (soloFecha(g.fecha).isAfter(anterior)) {
          pagado += g.monto;
        }
      }

      final asignacionesDeDeuda = await (db.select(
        db.asignaciones,
      )..where((a) => a.deudaId.equals(deuda.id) & a.deletedAt.isNull())).get();
      var asignado = 0;
      for (final a in asignacionesDeDeuda) {
        if (a.vencimiento != null && soloFecha(a.vencimiento!) == vencimiento) {
          asignado += a.monto;
        }
      }

      final yaApartado = _max(0, asignado - pagado);
      final minimoRestante = _max(0, deuda.pagoMinimo - pagado);

      if (deuda.cuentaId != null) {
        resultado.add(
          Compromiso(
            id: 'deuda:${deuda.id}',
            tipo: TipoCompromiso.tarjeta,
            vencimiento: vencimiento,
            monto: saldo,
            pagoMinimo: minimoRestante,
            yaApartado: yaApartado,
          ),
        );
      } else {
        resultado.add(
          Compromiso(
            id: 'deuda:${deuda.id}',
            tipo: TipoCompromiso.deuda,
            vencimiento: vencimiento,
            monto: _min(minimoRestante, saldo),
            yaApartado: yaApartado,
          ),
        );
      }
    }

    return resultado;
  }

  Future<Reparto> registrarIngreso({
    required int monto,
    required DateTime fecha,
    required String cuentaId,
    String? fuenteId,
    String? nota,
  }) async {
    final compromisos = await compromisosAl(fecha);
    final proximos = await proximosIngresos(desde: fecha);
    final reparto = repartirIngreso(
      monto: monto,
      fechaIngreso: fecha,
      proximosIngresos: proximos,
      compromisos: compromisos,
    );

    final vencimientoPorId = {for (final c in compromisos) c.id: c.vencimiento};

    await db.transaction(() async {
      final ingreso = await db
          .into(db.ingresosRecibidos)
          .insertReturning(
            IngresosRecibidosCompanion.insert(
              monto: monto,
              fecha: fecha,
              cuentaId: cuentaId,
              fuenteId: Value(fuenteId),
              nota: Value(nota),
            ),
          );

      const prefijoGastoFijo = 'gastoFijo:';
      const prefijoDeuda = 'deuda:';

      final filas = <AsignacionesCompanion>[];
      for (final a in reparto.asignaciones) {
        final vencimiento = vencimientoPorId[a.compromisoId];
        if (a.compromisoId.startsWith(prefijoGastoFijo)) {
          filas.add(
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.gastoFijo,
              gastoFijoId: Value(
                a.compromisoId.substring(prefijoGastoFijo.length),
              ),
              vencimiento: Value(vencimiento),
              monto: a.monto,
            ),
          );
        } else if (a.compromisoId.startsWith(prefijoDeuda)) {
          filas.add(
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.deuda,
              deudaId: Value(a.compromisoId.substring(prefijoDeuda.length)),
              vencimiento: Value(vencimiento),
              monto: a.monto,
            ),
          );
        }
      }

      filas.add(
        AsignacionesCompanion.insert(
          ingresoId: ingreso.id,
          tipo: TipoAsignacion.libre,
          monto: reparto.libre,
        ),
      );

      await db.batch((b) => b.insertAll(db.asignaciones, filas));
    });

    return reparto;
  }

  DateTime _vencimientoAnterior(DateTime vencimiento, int dia) {
    final mesAnterior = vencimiento.month == 1 ? 12 : vencimiento.month - 1;
    final anioAnterior = vencimiento.month == 1
        ? vencimiento.year - 1
        : vencimiento.year;
    return fechaDePago(anioAnterior, mesAnterior, dia);
  }

  int _min(int a, int b) => a < b ? a : b;

  int _max(int a, int b) => a > b ? a : b;
}
