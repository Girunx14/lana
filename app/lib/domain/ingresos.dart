import 'fechas.dart';

enum FrecuenciaIngreso { mensual, quincenal, irregular }

List<DateTime> proximasFechasDeIngreso({
  required FrecuenciaIngreso frecuencia,
  required DateTime desde,
  int? diaDePago,
  required int cantidad,
}) {
  if (cantidad < 0) {
    throw ArgumentError.value(cantidad, 'cantidad', 'no puede ser negativa');
  }
  if (frecuencia == FrecuenciaIngreso.mensual && diaDePago == null) {
    throw ArgumentError.notNull('diaDePago');
  }

  final resultado = <DateTime>[];
  var actual = soloFecha(desde);

  for (var i = 0; i < cantidad; i++) {
    actual = switch (frecuencia) {
      FrecuenciaIngreso.quincenal => siguienteQuincena(actual),
      FrecuenciaIngreso.mensual => siguienteMensual(actual, diaDePago!),
      FrecuenciaIngreso.irregular => DateTime(
        actual.year,
        actual.month,
        actual.day + 15,
      ),
    };
    resultado.add(actual);
  }

  return resultado;
}
