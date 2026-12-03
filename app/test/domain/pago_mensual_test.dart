import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/ingresos.dart';
import 'package:lana/domain/pago_mensual.dart';
import 'package:lana/features/comun/formato.dart';

int _pago(
  List<IngresoEstimado> ingresos, {
  int gastosFijos = 0,
  int paraVivir = 0,
}) => pagoMensualParaDeudas(
  ingresos: ingresos,
  gastosFijos: gastosFijos,
  paraVivir: paraVivir,
);

const _quincenal = IngresoEstimado(
  frecuencia: FrecuenciaIngreso.quincenal,
  monto: 500000,
);
const _mensual = IngresoEstimado(
  frecuencia: FrecuenciaIngreso.mensual,
  monto: 500000,
);
const _irregular = IngresoEstimado(
  frecuencia: FrecuenciaIngreso.irregular,
  monto: 500000,
);

void main() {
  test('quincenal cuenta 2 veces al mes; mensual e irregular, 1', () {
    expect(_pago([_quincenal]), 1000000);
    expect(_pago([_mensual]), 500000);
    expect(_pago([_irregular]), 500000);
    expect(_pago([_quincenal, _mensual]), 1500000);
  });

  test('resta los gastos fijos y lo de vivir de cada ingreso', () {
    expect(_pago([_quincenal], gastosFijos: 300000, paraVivir: 200000), 300000);
  });

  test('de un ingreso chico solo se vive con lo que llega', () {
    const chico = IngresoEstimado(
      frecuencia: FrecuenciaIngreso.mensual,
      monto: 50000,
    );
    expect(_pago([_mensual, chico], paraVivir: 200000), 300000);
  });

  test('nunca es negativo', () {
    expect(_pago([_mensual], gastosFijos: 900000), 0);
    expect(_pago(const []), 0);
  });

  test('mes 1 es el mes actual, aunque sea día 31', () {
    expect(mesDelPlan(DateTime(2026, 12, 31, 20), 1), DateTime(2026, 12));
    expect(mesDelPlan(DateTime(2026, 12, 31), 3), DateTime(2027, 2));
  });

  test('mesAnio en español', () {
    expect(mesAnio(DateTime(2027)), 'enero 2027');
    expect(mesAnio(DateTime(2026, 9, 30)), 'septiembre 2026');
    expect(mesAnio(DateTime(2026, 12)), 'diciembre 2026');
  });
}
