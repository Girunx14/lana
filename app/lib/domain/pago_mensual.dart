import 'ingresos.dart';

class IngresoEstimado {
  const IngresoEstimado({required this.frecuencia, required this.monto});

  final FrecuenciaIngreso frecuencia;
  final int monto;
}

int pagoMensualParaDeudas({
  required List<IngresoEstimado> ingresos,
  required int gastosFijos,
  required int paraVivir,
}) {
  var disponible = 0;
  for (final ingreso in ingresos) {
    final veces = ingreso.frecuencia == FrecuenciaIngreso.quincenal ? 2 : 1;
    final vivir = ingreso.monto < paraVivir ? ingreso.monto : paraVivir;
    disponible += veces * (ingreso.monto - vivir);
  }
  final resultado = disponible - gastosFijos;
  return resultado < 0 ? 0 : resultado;
}

DateTime mesDelPlan(DateTime hoy, int numero) {
  return DateTime(hoy.year, hoy.month + numero - 1);
}
