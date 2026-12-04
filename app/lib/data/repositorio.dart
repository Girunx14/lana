import 'package:drift/drift.dart';

import '../domain/fechas.dart';
import '../domain/ingresos.dart';
import '../domain/libre.dart';
import '../domain/pago_mensual.dart';
import '../domain/plan_deudas.dart';
import '../domain/recordatorios.dart';
import '../domain/reparto.dart';
import 'database.dart';
import 'modelos.dart';

export 'modelos.dart';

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

  Future<Gasto?> gastoPorId(String id) {
    return (db.select(db.gastos)
          ..where((g) => g.id.equals(id) & g.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> actualizarGasto({
    required String id,
    required int monto,
    required String cuentaId,
    String? categoriaId,
    required DateTime fecha,
    String? nota,
  }) async {
    if (monto <= 0) {
      throw ArgumentError.value(monto, 'monto', 'debe ser mayor a 0');
    }

    final existente = await gastoPorId(id);
    if (existente == null) {
      throw StateError('El gasto no existe o está borrado: $id');
    }

    final catId = categoriaId ?? await idCategoriaOtros();
    await (db.update(db.gastos)..where((g) => g.id.equals(id))).write(
      GastosCompanion(
        monto: Value(monto),
        cuentaId: Value(cuentaId),
        categoriaId: Value(catId),
        fecha: Value(fecha),
        nota: Value(nota),
        updatedAt: Value(DateTime.now()),
      ),
    );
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

  Future<int> _faltaFondo(AjustesPlan ajustes) async {
    if (ajustes.cuentaFondoId == null || ajustes.metaFondo <= 0) {
      return 0;
    }
    final saldo = await saldoCuenta(ajustes.cuentaFondoId!);
    return _max(0, ajustes.metaFondo - _max(0, saldo));
  }

  Future<PlanReparto?> _planReparto() async {
    final ajustes = await ajustesPlan();
    if (ajustes.paraVivir == 0) {
      return null;
    }

    final faltaFondo = await _faltaFondo(ajustes);
    final ordenadas = ordenarDeudas(await deudasPlan(), ajustes.estrategia);
    final deudas = [
      for (final d in ordenadas)
        DeudaReparto(compromisoId: 'deuda:${d.id}', saldo: d.saldo),
    ];

    return PlanReparto(
      paraVivir: ajustes.paraVivir,
      faltaFondo: faltaFondo,
      deudas: deudas,
    );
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
    final plan = await _planReparto();
    final reparto = repartirIngreso(
      monto: monto,
      fechaIngreso: fecha,
      proximosIngresos: proximos,
      compromisos: compromisos,
      plan: plan,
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

      if (reparto.fondo > 0) {
        filas.add(
          AsignacionesCompanion.insert(
            ingresoId: ingreso.id,
            tipo: TipoAsignacion.fondo,
            monto: reparto.fondo,
          ),
        );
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

  Future<List<Movimiento>> movimientos() async {
    final cuentas = await db.select(db.cuentas).get();
    final cuentaPorId = {for (final c in cuentas) c.id: c.nombre};

    final categorias = await db.select(db.categorias).get();
    final categoriaPorId = {for (final c in categorias) c.id: c.nombre};

    final fuentes = await db.select(db.fuentesIngreso).get();
    final fuentePorId = {for (final f in fuentes) f.id: f.nombre};

    final gastos = await (db.select(
      db.gastos,
    )..where((g) => g.deletedAt.isNull())).get();
    final ingresos = await (db.select(
      db.ingresosRecibidos,
    )..where((i) => i.deletedAt.isNull())).get();
    final transferencias = await (db.select(
      db.transferencias,
    )..where((t) => t.deletedAt.isNull())).get();

    final items = <({Movimiento mov, DateTime createdAt})>[];

    for (final g in gastos) {
      final nota = g.nota?.trim();
      final titulo = (nota != null && nota.isNotEmpty)
          ? nota
          : (categoriaPorId[g.categoriaId] ?? 'Otros');
      items.add((
        mov: Movimiento(
          tipo: TipoMovimiento.gasto,
          id: g.id,
          monto: g.monto,
          fecha: g.fecha,
          titulo: titulo,
          subtitulo: cuentaPorId[g.cuentaId] ?? '',
        ),
        createdAt: g.createdAt,
      ));
    }

    for (final i in ingresos) {
      final nota = i.nota?.trim();
      final titulo = (nota != null && nota.isNotEmpty)
          ? nota
          : (fuentePorId[i.fuenteId] ?? 'Ingreso');
      items.add((
        mov: Movimiento(
          tipo: TipoMovimiento.ingreso,
          id: i.id,
          monto: i.monto,
          fecha: i.fecha,
          titulo: titulo,
          subtitulo: cuentaPorId[i.cuentaId] ?? '',
        ),
        createdAt: i.createdAt,
      ));
    }

    for (final t in transferencias) {
      final nota = t.nota?.trim();
      final titulo = (nota != null && nota.isNotEmpty) ? nota : 'Transferencia';
      final origen = cuentaPorId[t.origenId] ?? '';
      final destino = cuentaPorId[t.destinoId] ?? '';
      items.add((
        mov: Movimiento(
          tipo: TipoMovimiento.transferencia,
          id: t.id,
          monto: t.monto,
          fecha: t.fecha,
          titulo: titulo,
          subtitulo: '$origen → $destino',
        ),
        createdAt: t.createdAt,
      ));
    }

    items.sort((a, b) {
      final cmpFecha = b.mov.fecha.compareTo(a.mov.fecha);
      if (cmpFecha != 0) return cmpFecha;
      return b.createdAt.compareTo(a.createdAt);
    });

    return [for (final item in items) item.mov];
  }

  Future<void> borrarMovimiento(TipoMovimiento tipo, String id) async {
    final ahora = DateTime.now();
    switch (tipo) {
      case TipoMovimiento.gasto:
        await (db.update(db.gastos)..where((g) => g.id.equals(id))).write(
          GastosCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
        );
      case TipoMovimiento.transferencia:
        await (db.update(
          db.transferencias,
        )..where((t) => t.id.equals(id))).write(
          TransferenciasCompanion(
            deletedAt: Value(ahora),
            updatedAt: Value(ahora),
          ),
        );
      case TipoMovimiento.ingreso:
        await db.transaction(() async {
          await (db.update(
            db.ingresosRecibidos,
          )..where((i) => i.id.equals(id))).write(
            IngresosRecibidosCompanion(
              deletedAt: Value(ahora),
              updatedAt: Value(ahora),
            ),
          );
          await (db.update(
            db.asignaciones,
          )..where((a) => a.ingresoId.equals(id) & a.deletedAt.isNull())).write(
            AsignacionesCompanion(
              deletedAt: Value(ahora),
              updatedAt: Value(ahora),
            ),
          );
        });
    }
  }

  Future<String> registrarTransferencia({
    required int monto,
    required String origenId,
    required String destinoId,
    required DateTime fecha,
    String? nota,
  }) async {
    if (monto <= 0) {
      throw ArgumentError.value(monto, 'monto', 'debe ser mayor a 0');
    }
    if (origenId == destinoId) {
      throw ArgumentError('origen y destino deben ser distintos');
    }

    final origen = await (db.select(
      db.cuentas,
    )..where((c) => c.id.equals(origenId) & c.deletedAt.isNull())).getSingle();
    final destino = await (db.select(
      db.cuentas,
    )..where((c) => c.id.equals(destinoId) & c.deletedAt.isNull())).getSingle();
    if (origen.tipo == TipoCuenta.tarjeta ||
        destino.tipo == TipoCuenta.tarjeta) {
      throw ArgumentError('no se puede transferir con tarjetas');
    }

    final transferencia = await db
        .into(db.transferencias)
        .insertReturning(
          TransferenciasCompanion.insert(
            origenId: origenId,
            destinoId: destinoId,
            monto: monto,
            fecha: fecha,
            nota: Value(nota),
          ),
        );
    return transferencia.id;
  }

  Future<String> crearCuenta({
    required String nombre,
    required TipoCuenta tipo,
    int saldoInicial = 0,
  }) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'no puede estar vacío');
    }
    if (tipo == TipoCuenta.tarjeta) {
      throw ArgumentError.value(tipo, 'tipo', 'usa crearTarjeta para tarjetas');
    }

    final cuenta = await db
        .into(db.cuentas)
        .insertReturning(
          CuentasCompanion.insert(
            nombre: limpio,
            tipo: tipo,
            saldoInicial: Value(saldoInicial),
          ),
        );
    return cuenta.id;
  }

  Future<String> crearTarjeta({
    required String nombre,
    required int saldoActual,
    required int pagoMinimo,
    required int diaLimite,
    int? diaCorte,
    int tasaAnualBp = 0,
  }) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'no puede estar vacío');
    }
    if (saldoActual < 0) {
      throw ArgumentError.value(
        saldoActual,
        'saldoActual',
        'no puede ser negativo',
      );
    }
    if (pagoMinimo < 0) {
      throw ArgumentError.value(
        pagoMinimo,
        'pagoMinimo',
        'no puede ser negativo',
      );
    }
    if (tasaAnualBp < 0) {
      throw ArgumentError.value(
        tasaAnualBp,
        'tasaAnualBp',
        'no puede ser negativa',
      );
    }
    if (diaLimite < 1 || diaLimite > 31) {
      throw ArgumentError.value(diaLimite, 'diaLimite', 'debe ser de 1 a 31');
    }
    if (diaCorte != null && (diaCorte < 1 || diaCorte > 31)) {
      throw ArgumentError.value(diaCorte, 'diaCorte', 'debe ser de 1 a 31');
    }

    return db.transaction(() async {
      final cuenta = await db
          .into(db.cuentas)
          .insertReturning(
            CuentasCompanion.insert(nombre: limpio, tipo: TipoCuenta.tarjeta),
          );
      await db
          .into(db.deudas)
          .insert(
            DeudasCompanion.insert(
              nombre: limpio,
              saldoInicial: Value(saldoActual),
              pagoMinimo: Value(pagoMinimo),
              diaLimite: diaLimite,
              diaCorte: Value(diaCorte),
              tasaAnualBp: Value(tasaAnualBp),
              cuentaId: Value(cuenta.id),
            ),
          );
      return cuenta.id;
    });
  }

  Future<void> borrarCuenta(String id) async {
    final ahora = DateTime.now();
    await db.transaction(() async {
      await (db.update(db.cuentas)..where((c) => c.id.equals(id))).write(
        CuentasCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
      );
      await (db.update(
        db.deudas,
      )..where((d) => d.cuentaId.equals(id) & d.deletedAt.isNull())).write(
        DeudasCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
      );
    });
  }

  Future<List<ResumenCuenta>> resumenCuentas() async {
    final cuentas =
        await (db.select(db.cuentas)
              ..where((c) => c.deletedAt.isNull())
              ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
            .get();

    final resultado = <ResumenCuenta>[];
    for (final cuenta in cuentas) {
      if (cuenta.tipo == TipoCuenta.tarjeta) {
        final deuda =
            await (db.select(db.deudas)
                  ..where(
                    (d) => d.cuentaId.equals(cuenta.id) & d.deletedAt.isNull(),
                  )
                  ..limit(1))
                .getSingleOrNull();
        final saldo = deuda == null ? 0 : await saldoDeuda(deuda.id);
        resultado.add(
          ResumenCuenta(cuenta: cuenta, saldo: saldo, deudaId: deuda?.id),
        );
      } else {
        final saldo = await saldoCuenta(cuenta.id);
        resultado.add(ResumenCuenta(cuenta: cuenta, saldo: saldo));
      }
    }
    return resultado;
  }

  Future<String> crearCategoria(String nombre) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'no puede estar vacío');
    }

    final fila = await db
        .customSelect(
          'SELECT COALESCE(MAX(orden), -1) AS maximo FROM categorias',
        )
        .getSingle();
    final orden = fila.read<int>('maximo') + 1;

    final categoria = await db
        .into(db.categorias)
        .insertReturning(
          CategoriasCompanion.insert(nombre: limpio, orden: Value(orden)),
        );
    return categoria.id;
  }

  Future<void> borrarCategoria(String id) async {
    final categoria = await (db.select(
      db.categorias,
    )..where((c) => c.id.equals(id) & c.deletedAt.isNull())).getSingle();
    if (categoria.nombre == 'Otros') {
      throw ArgumentError('La categoría Otros no se puede borrar');
    }

    final ahora = DateTime.now();
    await (db.update(db.categorias)..where((c) => c.id.equals(id))).write(
      CategoriasCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
    );
  }

  Future<String> crearGastoFijo({
    required String nombre,
    required int monto,
    required int diaPago,
  }) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'no puede estar vacío');
    }
    if (monto <= 0) {
      throw ArgumentError.value(monto, 'monto', 'debe ser mayor a 0');
    }
    if (diaPago < 1 || diaPago > 31) {
      throw ArgumentError.value(diaPago, 'diaPago', 'debe ser de 1 a 31');
    }

    final gastoFijo = await db
        .into(db.gastosFijos)
        .insertReturning(
          GastosFijosCompanion.insert(
            nombre: limpio,
            monto: monto,
            diaPago: diaPago,
          ),
        );
    return gastoFijo.id;
  }

  Future<String> crearPrestamo({
    required String nombre,
    required int saldoActual,
    required int pagoMensual,
    required int diaLimite,
    int tasaAnualBp = 0,
  }) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'no puede estar vacío');
    }
    if (saldoActual <= 0) {
      throw ArgumentError.value(
        saldoActual,
        'saldoActual',
        'debe ser mayor a 0',
      );
    }
    if (pagoMensual <= 0) {
      throw ArgumentError.value(
        pagoMensual,
        'pagoMensual',
        'debe ser mayor a 0',
      );
    }
    if (tasaAnualBp < 0) {
      throw ArgumentError.value(
        tasaAnualBp,
        'tasaAnualBp',
        'no puede ser negativa',
      );
    }
    if (diaLimite < 1 || diaLimite > 31) {
      throw ArgumentError.value(diaLimite, 'diaLimite', 'debe ser de 1 a 31');
    }

    final deuda = await db
        .into(db.deudas)
        .insertReturning(
          DeudasCompanion.insert(
            nombre: limpio,
            saldoInicial: Value(saldoActual),
            pagoMinimo: Value(pagoMensual),
            diaLimite: diaLimite,
            tasaAnualBp: Value(tasaAnualBp),
          ),
        );
    return deuda.id;
  }

  Future<void> borrarGastoFijo(String id) async {
    final ahora = DateTime.now();
    await (db.update(db.gastosFijos)..where((g) => g.id.equals(id))).write(
      GastosFijosCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
    );
  }

  Future<void> borrarDeuda(String id) async {
    final deuda = await (db.select(
      db.deudas,
    )..where((d) => d.id.equals(id) & d.deletedAt.isNull())).getSingle();
    if (deuda.cuentaId != null) {
      throw ArgumentError('Las tarjetas se borran desde Cuentas');
    }

    final ahora = DateTime.now();
    await (db.update(db.deudas)..where((d) => d.id.equals(id))).write(
      DeudasCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
    );
  }

  Future<List<ResumenCompromiso>> resumenCompromisos({
    required DateTime hoy,
  }) async {
    final lista = await compromisosAl(hoy);
    final gastosFijos = await db.select(db.gastosFijos).get();
    final deudas = await db.select(db.deudas).get();
    final nombreGf = {for (final g in gastosFijos) g.id: g.nombre};
    final nombreDeuda = {for (final d in deudas) d.id: d.nombre};

    const prefijoGf = 'gastoFijo:';
    const prefijoDeuda = 'deuda:';

    final items = <({int indice, ResumenCompromiso resumen})>[];
    for (var i = 0; i < lista.length; i++) {
      final c = lista[i];
      final esGf = c.id.startsWith(prefijoGf);
      final idReal = esGf
          ? c.id.substring(prefijoGf.length)
          : c.id.substring(prefijoDeuda.length);
      final nombre = esGf
          ? (nombreGf[idReal] ?? '')
          : (nombreDeuda[idReal] ?? '');
      items.add((
        indice: i,
        resumen: ResumenCompromiso(
          id: idReal,
          nombre: nombre,
          tipo: c.tipo,
          vencimiento: c.vencimiento,
          pendiente: c.monto,
          pagoMinimo: c.pagoMinimo,
          apartado: c.yaApartado,
        ),
      ));
    }

    items.sort((a, b) {
      final cmp = a.resumen.vencimiento.compareTo(b.resumen.vencimiento);
      return cmp != 0 ? cmp : a.indice.compareTo(b.indice);
    });

    return [for (final item in items) item.resumen];
  }

  Future<List<FuenteIngreso>> fuentes() {
    return (db.select(db.fuentesIngreso)
          ..where((f) => f.deletedAt.isNull())
          ..orderBy([(f) => OrderingTerm.asc(f.createdAt)]))
        .get();
  }

  Future<String> crearFuenteIngreso({
    required String nombre,
    required FrecuenciaIngreso frecuencia,
    int montoEstimado = 0,
    int? diaPago,
    DateTime? proximaFecha,
    String? cuentaId,
  }) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'no puede estar vacío');
    }
    if (montoEstimado < 0) {
      throw ArgumentError.value(
        montoEstimado,
        'montoEstimado',
        'no puede ser negativo',
      );
    }
    if (frecuencia == FrecuenciaIngreso.mensual &&
        (diaPago == null || diaPago < 1 || diaPago > 31)) {
      throw ArgumentError.value(diaPago, 'diaPago', 'debe ser de 1 a 31');
    }

    final diaGuardar = frecuencia == FrecuenciaIngreso.mensual ? diaPago : null;
    final proximaGuardar =
        (frecuencia == FrecuenciaIngreso.irregular && proximaFecha != null)
        ? soloFecha(proximaFecha)
        : null;

    final fuente = await db
        .into(db.fuentesIngreso)
        .insertReturning(
          FuentesIngresoCompanion.insert(
            nombre: limpio,
            montoEstimado: Value(montoEstimado),
            frecuencia: frecuencia,
            diaPago: Value(diaGuardar),
            proximaFecha: Value(proximaGuardar),
            cuentaId: Value(cuentaId),
          ),
        );
    return fuente.id;
  }

  Future<void> borrarFuenteIngreso(String id) async {
    final ahora = DateTime.now();
    await (db.update(db.fuentesIngreso)..where((f) => f.id.equals(id))).write(
      FuentesIngresoCompanion(deletedAt: Value(ahora), updatedAt: Value(ahora)),
    );
  }

  Future<List<IngresoEsperado>> ingresosEsperados({
    required DateTime hoy,
  }) async {
    final base = soloFecha(hoy);
    final diaAnterior = DateTime(base.year, base.month, base.day - 1);
    final lista = await fuentes();

    final items = <({int indice, IngresoEsperado item})>[];
    var indice = 0;

    for (final fuente in lista) {
      switch (fuente.frecuencia) {
        case FrecuenciaIngreso.quincenal:
          final fechas = proximasFechasDeIngreso(
            frecuencia: FrecuenciaIngreso.quincenal,
            desde: diaAnterior,
            cantidad: 2,
          );
          for (final f in fechas) {
            items.add((
              indice: indice++,
              item: IngresoEsperado(nombre: fuente.nombre, fecha: f),
            ));
          }
        case FrecuenciaIngreso.mensual:
          if (fuente.diaPago != null) {
            final fechas = proximasFechasDeIngreso(
              frecuencia: FrecuenciaIngreso.mensual,
              desde: diaAnterior,
              diaDePago: fuente.diaPago,
              cantidad: 2,
            );
            for (final f in fechas) {
              items.add((
                indice: indice++,
                item: IngresoEsperado(nombre: fuente.nombre, fecha: f),
              ));
            }
          }
        case FrecuenciaIngreso.irregular:
          if (fuente.proximaFecha != null) {
            final f = soloFecha(fuente.proximaFecha!);
            if (!f.isBefore(base)) {
              items.add((
                indice: indice++,
                item: IngresoEsperado(nombre: fuente.nombre, fecha: f),
              ));
            }
          }
      }
    }

    items.sort((a, b) {
      final cmp = a.item.fecha.compareTo(b.item.fecha);
      return cmp != 0 ? cmp : a.indice.compareTo(b.indice);
    });

    final ultimo = await ultimoIngreso();
    final diaUltimo = ultimo == null ? null : soloFecha(ultimo.fecha);

    return [
      for (final entry in items)
        if (diaUltimo == null || entry.item.fecha.isAfter(diaUltimo))
          entry.item,
    ];
  }

  Future<List<AvisoCompromiso>> avisosCompromisos({
    required DateTime hoy,
  }) async {
    final resumen = await resumenCompromisos(hoy: hoy);
    return [
      for (final c in resumen)
        if (c.pendiente > 0)
          AvisoCompromiso(
            nombre: c.nombre,
            vencimiento: c.vencimiento,
            monto: c.pendiente,
          ),
    ];
  }

  Future<List<AvisoCorte>> cortesTarjetas({required DateTime hoy}) async {
    final base = soloFecha(hoy);
    final diaAnterior = DateTime(base.year, base.month, base.day - 1);
    final tarjetas =
        await (db.select(db.deudas)
              ..where(
                (d) =>
                    d.deletedAt.isNull() &
                    d.cuentaId.isNotNull() &
                    d.diaCorte.isNotNull(),
              )
              ..orderBy([(d) => OrderingTerm.asc(d.createdAt)]))
            .get();

    final cortes = [
      for (final t in tarjetas)
        AvisoCorte(
          nombre: t.nombre,
          fecha: siguienteMensual(diaAnterior, t.diaCorte!),
        ),
    ];
    cortes.sort((a, b) => a.fecha.compareTo(b.fecha));
    return cortes;
  }

  Future<PropuestaReparto> proponerReparto({
    required int monto,
    required DateTime fecha,
  }) async {
    final compromisos = await compromisosAl(fecha);
    final proximos = await proximosIngresos(desde: fecha);
    final plan = await _planReparto();
    final reparto = repartirIngreso(
      monto: monto,
      fechaIngreso: fecha,
      proximosIngresos: proximos,
      compromisos: compromisos,
      plan: plan,
    );

    final asignadoPorId = {
      for (final a in reparto.asignaciones) a.compromisoId: a.monto,
    };
    final faltantePorId = {
      for (final f in reparto.sinCubrir) f.compromisoId: f.monto,
    };

    final gastosFijos = await db.select(db.gastosFijos).get();
    final deudas = await db.select(db.deudas).get();
    final nombreGf = {for (final g in gastosFijos) g.id: g.nombre};
    final nombreDeuda = {for (final d in deudas) d.id: d.nombre};

    const prefijoGf = 'gastoFijo:';
    const prefijoDeuda = 'deuda:';

    final items = <({int indice, LineaReparto linea})>[];
    for (var i = 0; i < compromisos.length; i++) {
      final c = compromisos[i];
      final asignado = asignadoPorId[c.id] ?? 0;
      final pendiente = _max(0, c.monto - c.yaApartado);
      if (pendiente <= 0 && asignado == 0) {
        continue;
      }
      final esGf = c.id.startsWith(prefijoGf);
      final idReal = esGf
          ? c.id.substring(prefijoGf.length)
          : c.id.substring(prefijoDeuda.length);
      final nombre = esGf
          ? (nombreGf[idReal] ?? '')
          : (nombreDeuda[idReal] ?? '');
      items.add((
        indice: i,
        linea: LineaReparto(
          compromisoId: c.id,
          nombre: nombre,
          vencimiento: c.vencimiento,
          monto: asignado,
          faltante: faltantePorId[c.id] ?? 0,
          extra: reparto.extras[c.id] ?? 0,
        ),
      ));
    }

    items.sort((a, b) {
      final cmp = a.linea.vencimiento.compareTo(b.linea.vencimiento);
      return cmp != 0 ? cmp : a.indice.compareTo(b.indice);
    });

    return PropuestaReparto(
      lineas: [for (final item in items) item.linea],
      libre: reparto.libre,
      fondo: reparto.fondo,
    );
  }

  Future<void> guardarIngreso({
    required int monto,
    required DateTime fecha,
    required String cuentaId,
    String? fuenteId,
    String? nota,
    required Map<String, int> asignaciones,
    int fondo = 0,
  }) async {
    if (monto <= 0) {
      throw ArgumentError.value(monto, 'monto', 'debe ser mayor a 0');
    }
    if (fondo < 0) {
      throw ArgumentError.value(fondo, 'fondo', 'no puede ser negativo');
    }

    final compromisos = await compromisosAl(fecha);
    final vencimientoPorId = {for (final c in compromisos) c.id: c.vencimiento};

    var suma = fondo;
    for (final entry in asignaciones.entries) {
      if (!vencimientoPorId.containsKey(entry.key)) {
        throw ArgumentError.value(
          entry.key,
          'asignaciones',
          'compromiso desconocido',
        );
      }
      if (entry.value < 0) {
        throw ArgumentError.value(
          entry.value,
          'asignaciones',
          'no puede ser negativo',
        );
      }
      suma += entry.value;
    }

    if (suma > monto) {
      throw ArgumentError('las asignaciones superan el monto del ingreso');
    }

    final libre = monto - suma;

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

      const prefijoGf = 'gastoFijo:';
      const prefijoDeuda = 'deuda:';

      final filas = <AsignacionesCompanion>[];
      for (final entry in asignaciones.entries) {
        if (entry.value <= 0) continue;
        final vencimiento = vencimientoPorId[entry.key];
        if (entry.key.startsWith(prefijoGf)) {
          filas.add(
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.gastoFijo,
              gastoFijoId: Value(entry.key.substring(prefijoGf.length)),
              vencimiento: Value(vencimiento),
              monto: entry.value,
            ),
          );
        } else if (entry.key.startsWith(prefijoDeuda)) {
          filas.add(
            AsignacionesCompanion.insert(
              ingresoId: ingreso.id,
              tipo: TipoAsignacion.deuda,
              deudaId: Value(entry.key.substring(prefijoDeuda.length)),
              vencimiento: Value(vencimiento),
              monto: entry.value,
            ),
          );
        }
      }

      if (fondo > 0) {
        filas.add(
          AsignacionesCompanion.insert(
            ingresoId: ingreso.id,
            tipo: TipoAsignacion.fondo,
            monto: fondo,
          ),
        );
      }

      filas.add(
        AsignacionesCompanion.insert(
          ingresoId: ingreso.id,
          tipo: TipoAsignacion.libre,
          monto: libre,
        ),
      );

      await db.batch((b) => b.insertAll(db.asignaciones, filas));
    });
  }

  Future<AjustesPlan> ajustesPlan() async {
    final fila =
        await (db.select(db.ajustes)
              ..where((a) => a.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (fila == null) {
      return const AjustesPlan();
    }

    var cuentaFondoId = fila.cuentaFondoId;
    if (cuentaFondoId != null) {
      final cuenta =
          await (db.select(db.cuentas)
                ..where(
                  (c) => c.id.equals(cuentaFondoId!) & c.deletedAt.isNull(),
                )
                ..limit(1))
              .getSingleOrNull();
      if (cuenta == null) {
        cuentaFondoId = null;
      }
    }

    return AjustesPlan(
      estrategia: fila.estrategia,
      paraVivir: fila.paraVivir,
      metaFondo: fila.metaFondo,
      cuentaFondoId: cuentaFondoId,
    );
  }

  Future<void> guardarAjustesPlan(AjustesPlan ajustes) async {
    if (ajustes.paraVivir < 0) {
      throw ArgumentError.value(
        ajustes.paraVivir,
        'paraVivir',
        'no puede ser negativo',
      );
    }
    if (ajustes.metaFondo < 0) {
      throw ArgumentError.value(
        ajustes.metaFondo,
        'metaFondo',
        'no puede ser negativo',
      );
    }
    if (ajustes.metaFondo > 0 && ajustes.cuentaFondoId == null) {
      throw ArgumentError.value(
        ajustes.cuentaFondoId,
        'cuentaFondoId',
        'requerida cuando metaFondo > 0',
      );
    }
    if (ajustes.cuentaFondoId != null) {
      final cuenta =
          await (db.select(db.cuentas)
                ..where(
                  (c) =>
                      c.id.equals(ajustes.cuentaFondoId!) &
                      c.deletedAt.isNull(),
                )
                ..limit(1))
              .getSingleOrNull();
      if (cuenta == null || cuenta.tipo == TipoCuenta.tarjeta) {
        throw ArgumentError.value(
          ajustes.cuentaFondoId,
          'cuentaFondoId',
          'debe ser una cuenta de efectivo o débito existente',
        );
      }
    }

    final existente =
        await (db.select(db.ajustes)
              ..where((a) => a.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();

    if (existente == null) {
      await db
          .into(db.ajustes)
          .insert(
            AjustesCompanion.insert(
              estrategia: Value(ajustes.estrategia),
              paraVivir: Value(ajustes.paraVivir),
              metaFondo: Value(ajustes.metaFondo),
              cuentaFondoId: Value(ajustes.cuentaFondoId),
            ),
          );
    } else {
      await (db.update(
        db.ajustes,
      )..where((a) => a.id.equals(existente.id))).write(
        AjustesCompanion(
          estrategia: Value(ajustes.estrategia),
          paraVivir: Value(ajustes.paraVivir),
          metaFondo: Value(ajustes.metaFondo),
          cuentaFondoId: Value(ajustes.cuentaFondoId),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> guardarPrioridadDeuda(String deudaId, int? prioridad) async {
    if (prioridad != null && prioridad < 1) {
      throw ArgumentError.value(prioridad, 'prioridad', 'debe ser al menos 1');
    }

    final deuda =
        await (db.select(db.deudas)
              ..where((d) => d.id.equals(deudaId) & d.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (deuda == null) {
      throw StateError('La deuda no existe o está borrada: $deudaId');
    }

    await (db.update(db.deudas)..where((d) => d.id.equals(deudaId))).write(
      DeudasCompanion(
        prioridad: Value(prioridad),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<DeudaPlan>> deudasPlan() async {
    final deudas =
        await (db.select(db.deudas)
              ..where((d) => d.deletedAt.isNull())
              ..orderBy([(d) => OrderingTerm.asc(d.createdAt)]))
            .get();

    final resultado = <DeudaPlan>[];
    for (final d in deudas) {
      final saldo = await saldoDeuda(d.id);
      if (saldo <= 0) continue;
      resultado.add(
        DeudaPlan(
          id: d.id,
          nombre: d.nombre,
          saldo: saldo,
          tasaAnualBp: d.tasaAnualBp,
          pagoMinimo: d.pagoMinimo,
          prioridad: d.prioridad,
        ),
      );
    }
    return resultado;
  }

  Future<ComparacionPlan> planDeDeudas({required int pagoMensual}) async {
    final deudas = await deudasPlan();
    final ajustes = await ajustesPlan();
    return compararConMinimos(
      deudas: deudas,
      pagoMensual: pagoMensual,
      estrategia: ajustes.estrategia,
    );
  }

  Future<MiPlan?> miPlan() async {
    final ajustes = await ajustesPlan();
    if (ajustes.paraVivir == 0) {
      return null;
    }

    final listaFuentes = await fuentes();
    final fuentesSinMonto = [
      for (final f in listaFuentes)
        if (f.montoEstimado == 0) f,
    ];
    final ingresos = [
      for (final f in listaFuentes)
        IngresoEstimado(frecuencia: f.frecuencia, monto: f.montoEstimado),
    ];

    final listaGastosFijos = await (db.select(
      db.gastosFijos,
    )..where((g) => g.deletedAt.isNull())).get();
    final totalGastosFijos = listaGastosFijos.fold<int>(
      0,
      (s, g) => s + g.monto,
    );

    final pagoMensual = pagoMensualParaDeudas(
      ingresos: ingresos,
      gastosFijos: totalGastosFijos,
      paraVivir: ajustes.paraVivir,
    );

    final deudasOrdenadas = ordenarDeudas(
      await deudasPlan(),
      ajustes.estrategia,
    );
    final comparacion = compararConMinimos(
      deudas: deudasOrdenadas,
      pagoMensual: pagoMensual,
      estrategia: ajustes.estrategia,
    );
    final faltaFondo = await _faltaFondo(ajustes);

    return MiPlan(
      deudas: deudasOrdenadas,
      pagoMensual: pagoMensual,
      comparacion: comparacion,
      fuentesSinMonto: fuentesSinMonto,
      faltaFondo: faltaFondo,
    );
  }

  Future<void> actualizarMontoFuente(String id, int monto) async {
    if (monto <= 0) {
      throw ArgumentError.value(monto, 'monto', 'debe ser mayor a 0');
    }

    final fuente =
        await (db.select(db.fuentesIngreso)
              ..where((f) => f.id.equals(id) & f.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (fuente == null) {
      throw StateError('La fuente no existe o está borrada: $id');
    }

    await (db.update(db.fuentesIngreso)..where((f) => f.id.equals(id))).write(
      FuentesIngresoCompanion(
        montoEstimado: Value(monto),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<Deuda?> deudaPorId(String id) {
    return (db.select(db.deudas)
          ..where((d) => d.id.equals(id) & d.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> actualizarDeuda({
    required String id,
    required String nombre,
    required int saldoActual,
    required int pagoMinimo,
    required int tasaAnualBp,
    required int diaLimite,
    int? diaCorte,
    int? prioridad,
  }) async {
    final deuda = await deudaPorId(id);
    if (deuda == null) {
      throw StateError('La deuda no existe o está borrada: $id');
    }

    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError.value(nombre, 'nombre', 'no puede estar vacío');
    }
    if (saldoActual < 0) {
      throw ArgumentError.value(
        saldoActual,
        'saldoActual',
        'no puede ser negativo',
      );
    }
    if (pagoMinimo < 0) {
      throw ArgumentError.value(
        pagoMinimo,
        'pagoMinimo',
        'no puede ser negativo',
      );
    }
    if (deuda.cuentaId == null && pagoMinimo == 0) {
      throw ArgumentError.value(
        pagoMinimo,
        'pagoMinimo',
        'debe ser mayor a 0 en un préstamo',
      );
    }
    if (tasaAnualBp < 0) {
      throw ArgumentError.value(
        tasaAnualBp,
        'tasaAnualBp',
        'no puede ser negativa',
      );
    }
    if (diaLimite < 1 || diaLimite > 31) {
      throw ArgumentError.value(diaLimite, 'diaLimite', 'debe ser de 1 a 31');
    }
    if (diaCorte != null && (diaCorte < 1 || diaCorte > 31)) {
      throw ArgumentError.value(diaCorte, 'diaCorte', 'debe ser de 1 a 31');
    }
    if (prioridad != null && prioridad < 1) {
      throw ArgumentError.value(prioridad, 'prioridad', 'debe ser al menos 1');
    }

    final saldoHoy = await saldoDeuda(id);
    final nuevoSaldoInicial = deuda.saldoInicial + (saldoActual - saldoHoy);
    final ahora = DateTime.now();

    await db.transaction(() async {
      await (db.update(db.deudas)..where((d) => d.id.equals(id))).write(
        DeudasCompanion(
          nombre: Value(limpio),
          saldoInicial: Value(nuevoSaldoInicial),
          pagoMinimo: Value(pagoMinimo),
          tasaAnualBp: Value(tasaAnualBp),
          diaLimite: Value(diaLimite),
          diaCorte: Value(diaCorte),
          prioridad: Value(prioridad),
          updatedAt: Value(ahora),
        ),
      );
      if (deuda.cuentaId != null) {
        await (db.update(
          db.cuentas,
        )..where((c) => c.id.equals(deuda.cuentaId!))).write(
          CuentasCompanion(nombre: Value(limpio), updatedAt: Value(ahora)),
        );
      }
    });
  }
}
