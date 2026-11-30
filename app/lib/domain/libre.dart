import 'fechas.dart';

const diasDeHorizonte = 15;

class GastoDelPeriodo {
  const GastoDelPeriodo({
    required this.montoCentavos,
    required this.fecha,
    this.esPagoDeCompromiso = false,
  });

  final int montoCentavos;
  final DateTime fecha;
  final bool esPagoDeCompromiso;
}

class NumeroPrincipal {
  const NumeroPrincipal({
    required this.libre,
    required this.alDia,
    required this.dias,
    required this.esperandoIngreso,
  });

  final int libre;
  final int alDia;
  final int dias;
  final bool esperandoIngreso;
}

int libreHastaProximoIngreso({
  required int asignadoALibre,
  required DateTime fechaUltimoIngreso,
  required List<GastoDelPeriodo> gastos,
}) {
  final inicio = soloFecha(fechaUltimoIngreso);
  var totalGastado = 0;

  for (final gasto in gastos) {
    if (gasto.esPagoDeCompromiso) {
      continue;
    }
    if (!soloFecha(gasto.fecha).isBefore(inicio)) {
      totalGastado += gasto.montoCentavos;
    }
  }

  return asignadoALibre - totalGastado;
}

DateTime fechaLimite({
  required DateTime fechaUltimoIngreso,
  DateTime? proximoIngresoEsperado,
}) {
  if (proximoIngresoEsperado != null) {
    return soloFecha(proximoIngresoEsperado);
  }
  return DateTime(
    fechaUltimoIngreso.year,
    fechaUltimoIngreso.month,
    fechaUltimoIngreso.day + diasDeHorizonte,
  );
}

int diasParaRepartir({required DateTime hoy, required DateTime fechaLimite}) {
  final restantes = diasEntre(hoy, fechaLimite);
  return restantes <= 0 ? diasDeHorizonte : restantes;
}

int puedesGastarAlDia({required int libre, required int dias}) {
  if (dias < 1) {
    throw ArgumentError.value(dias, 'dias', 'debe ser al menos 1');
  }
  if (libre <= 0) {
    return 0;
  }
  return libre ~/ dias;
}

NumeroPrincipal calcularNumeroPrincipal({
  required DateTime hoy,
  required int asignadoALibre,
  required DateTime fechaUltimoIngreso,
  DateTime? proximoIngresoEsperado,
  required List<GastoDelPeriodo> gastos,
}) {
  final libre = libreHastaProximoIngreso(
    asignadoALibre: asignadoALibre,
    fechaUltimoIngreso: fechaUltimoIngreso,
    gastos: gastos,
  );
  final limite = fechaLimite(
    fechaUltimoIngreso: fechaUltimoIngreso,
    proximoIngresoEsperado: proximoIngresoEsperado,
  );
  final esperandoIngreso = diasEntre(hoy, limite) <= 0;
  final dias = diasParaRepartir(hoy: hoy, fechaLimite: limite);
  final alDia = puedesGastarAlDia(libre: libre, dias: dias);

  return NumeroPrincipal(
    libre: libre,
    alDia: alDia,
    dias: dias,
    esperandoIngreso: esperandoIngreso,
  );
}
