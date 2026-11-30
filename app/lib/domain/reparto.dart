import 'fechas.dart';

enum TipoCompromiso { gastoFijo, deuda, tarjeta }

class Compromiso {
  const Compromiso({
    required this.id,
    required this.tipo,
    required this.vencimiento,
    required this.monto,
    this.pagoMinimo = 0,
    this.yaApartado = 0,
  });

  final String id;
  final TipoCompromiso tipo;
  final DateTime vencimiento;
  final int monto;
  final int pagoMinimo;
  final int yaApartado;
}

class AsignacionPropuesta {
  const AsignacionPropuesta({required this.compromisoId, required this.monto});

  final String compromisoId;
  final int monto;
}

class Faltante {
  const Faltante({required this.compromisoId, required this.monto});

  final String compromisoId;
  final int monto;
}

class Reparto {
  const Reparto({
    required this.asignaciones,
    required this.sinCubrir,
    required this.libre,
  });

  final List<AsignacionPropuesta> asignaciones;
  final List<Faltante> sinCubrir;
  final int libre;
}

int _min(int a, int b) => a < b ? a : b;

int _max(int a, int b) => a > b ? a : b;

class _ItemOrdenado {
  const _ItemOrdenado({
    required this.indice,
    required this.compromiso,
    required this.vencimiento,
    required this.pendiente,
    required this.esObligatorio,
  });

  final int indice;
  final Compromiso compromiso;
  final DateTime vencimiento;
  final int pendiente;
  final bool esObligatorio;
}

Reparto repartirIngreso({
  required int monto,
  required DateTime fechaIngreso,
  required List<DateTime> proximosIngresos,
  required List<Compromiso> compromisos,
}) {
  if (monto < 0) {
    throw ArgumentError.value(monto, 'monto', 'no puede ser negativo');
  }
  if (proximosIngresos.isEmpty) {
    throw ArgumentError.value(
      proximosIngresos,
      'proximosIngresos',
      'no puede estar vacía',
    );
  }

  final ingresos = [for (final fecha in proximosIngresos) soloFecha(fecha)];
  final siguienteIngreso = ingresos.first;

  final ordenados =
      [
        for (var i = 0; i < compromisos.length; i++)
          _ItemOrdenado(
            indice: i,
            compromiso: compromisos[i],
            vencimiento: soloFecha(compromisos[i].vencimiento),
            pendiente: _max(
              0,
              compromisos[i].monto - compromisos[i].yaApartado,
            ),
            esObligatorio: !soloFecha(compromisos[i].vencimiento)
                .isAfter(siguienteIngreso),
          ),
      ]..sort((a, b) {
        final cmp = a.vencimiento.compareTo(b.vencimiento);
        return cmp != 0 ? cmp : a.indice.compareTo(b.indice);
      });

  final asignado = List<int>.filled(ordenados.length, 0);
  final sinCubrir = <Faltante>[];
  var restante = monto;

  // Paso 1: mínimos obligatorios.
  for (var i = 0; i < ordenados.length; i++) {
    final item = ordenados[i];
    if (!item.esObligatorio) {
      continue;
    }

    final c = item.compromiso;
    final base = c.tipo == TipoCompromiso.tarjeta
        ? _max(0, _min(c.pagoMinimo, c.monto) - c.yaApartado)
        : item.pendiente;

    if (base <= 0) {
      continue;
    }

    final dar = _min(base, restante);
    asignado[i] += dar;
    restante -= dar;

    if (dar < base) {
      sinCubrir.add(Faltante(compromisoId: c.id, monto: base - dar));
    }
  }

  // Paso 2: completar saldo de tarjetas obligatorias.
  for (var i = 0; i < ordenados.length; i++) {
    if (restante == 0) {
      break;
    }
    final item = ordenados[i];
    if (!item.esObligatorio || item.compromiso.tipo != TipoCompromiso.tarjeta) {
      continue;
    }

    final faltaParaTotal = item.pendiente - asignado[i];
    if (faltaParaTotal <= 0) {
      continue;
    }

    final dar = _min(faltaParaTotal, restante);
    asignado[i] += dar;
    restante -= dar;
  }

  // Paso 3: proporcional para compromisos no obligatorios.
  for (var i = 0; i < ordenados.length; i++) {
    if (restante == 0) {
      break;
    }
    final item = ordenados[i];
    if (item.esObligatorio || item.pendiente <= 0) {
      continue;
    }

    var ingresosAntes = 0;
    for (final fecha in ingresos) {
      if (fecha.isBefore(item.vencimiento)) {
        ingresosAntes++;
      }
    }
    final n = 1 + ingresosAntes;
    final cuota = (item.pendiente + n - 1) ~/ n;
    final dar = _min(cuota, restante);
    asignado[i] += dar;
    restante -= dar;
  }

  final asignaciones = <AsignacionPropuesta>[
    for (var i = 0; i < ordenados.length; i++)
      if (asignado[i] > 0)
        AsignacionPropuesta(
          compromisoId: ordenados[i].compromiso.id,
          monto: asignado[i],
        ),
  ];

  return Reparto(
    asignaciones: asignaciones,
    sinCubrir: sinCubrir,
    libre: restante,
  );
}
