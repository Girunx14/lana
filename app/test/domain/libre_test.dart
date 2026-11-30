import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/libre.dart';

void main() {
  test('el horizonte es de 15 días', () {
    expect(diasDeHorizonte, 15);
  });

  group('libreHastaProximoIngreso', () {
    final ingreso = DateTime(2026, 11, 30);

    test('sin gastos es todo lo asignado', () {
      expect(
        libreHastaProximoIngreso(
          asignadoALibre: 300000,
          fechaUltimoIngreso: ingreso,
          gastos: const [],
        ),
        300000,
      );
    });

    test('resta los gastos desde el ingreso', () {
      expect(
        libreHastaProximoIngreso(
          asignadoALibre: 300000,
          fechaUltimoIngreso: ingreso,
          gastos: [
            GastoDelPeriodo(montoCentavos: 50000, fecha: DateTime(2026, 12, 1)),
            GastoDelPeriodo(montoCentavos: 25050, fecha: DateTime(2026, 12, 3)),
          ],
        ),
        224950,
      );
    });

    test('no cuenta pagos de compromisos (incluido el pago de la tarjeta)', () {
      expect(
        libreHastaProximoIngreso(
          asignadoALibre: 300000,
          fechaUltimoIngreso: ingreso,
          gastos: [
            GastoDelPeriodo(
              montoCentavos: 100000,
              fecha: DateTime(2026, 12, 2),
              esPagoDeCompromiso: true,
            ),
            GastoDelPeriodo(montoCentavos: 10000, fecha: DateTime(2026, 12, 2)),
          ],
        ),
        290000,
      );
    });

    test('no cuenta gastos de antes del día del ingreso', () {
      expect(
        libreHastaProximoIngreso(
          asignadoALibre: 300000,
          fechaUltimoIngreso: ingreso,
          gastos: [
            GastoDelPeriodo(
              montoCentavos: 9999,
              fecha: DateTime(2026, 11, 29, 23, 59),
            ),
          ],
        ),
        300000,
      );
    });

    test(
      'sí cuenta gastos del mismo día del ingreso aunque sean más temprano',
      () {
        expect(
          libreHastaProximoIngreso(
            asignadoALibre: 300000,
            fechaUltimoIngreso: DateTime(2026, 11, 30, 18),
            gastos: [
              GastoDelPeriodo(
                montoCentavos: 5000,
                fecha: DateTime(2026, 11, 30, 8),
              ),
            ],
          ),
          295000,
        );
      },
    );

    test('puede quedar negativo (te excediste, normalmente con tarjeta)', () {
      expect(
        libreHastaProximoIngreso(
          asignadoALibre: 300000,
          fechaUltimoIngreso: ingreso,
          gastos: [
            GastoDelPeriodo(
              montoCentavos: 300000,
              fecha: DateTime(2026, 12, 1),
            ),
            GastoDelPeriodo(montoCentavos: 35000, fecha: DateTime(2026, 12, 2)),
          ],
        ),
        -35000,
      );
    });
  });

  group('fechaLimite', () {
    test('con próximo ingreso esperado, es esa fecha sin hora', () {
      expect(
        fechaLimite(
          fechaUltimoIngreso: DateTime(2026, 11, 30),
          proximoIngresoEsperado: DateTime(2026, 12, 15, 9, 30),
        ),
        DateTime(2026, 12, 15),
      );
    });

    test('sin próxima fecha, 15 días desde que llegó el ingreso', () {
      expect(
        fechaLimite(fechaUltimoIngreso: DateTime(2026, 11, 30, 18)),
        DateTime(2026, 12, 15),
      );
      expect(
        fechaLimite(fechaUltimoIngreso: DateTime(2026, 12, 20)),
        DateTime(2027, 1, 4),
      );
    });
  });

  group('diasParaRepartir (contando hoy, sin contar el día del ingreso)', () {
    final limite = DateTime(2026, 12, 15);
    final casos = <DateTime, int>{
      DateTime(2026, 11, 30): 15,
      DateTime(2026, 11, 30, 23): 15,
      DateTime(2026, 12, 14): 1,
      DateTime(2026, 12, 15): 15, // hoy debía llegar: se estira 15 días
      DateTime(2026, 12, 20): 15, // atrasado: se estira 15 días
    };
    casos.forEach((hoy, esperado) {
      test('hoy $hoy → $esperado', () {
        expect(diasParaRepartir(hoy: hoy, fechaLimite: limite), esperado);
      });
    });
  });

  group('puedesGastarAlDia', () {
    test('divide y redondea hacia abajo al centavo', () {
      expect(puedesGastarAlDia(libre: 150000, dias: 15), 10000);
      expect(puedesGastarAlDia(libre: 100000, dias: 3), 33333);
      expect(puedesGastarAlDia(libre: 1, dias: 2), 0);
    });
    test('libre en cero o negativo da 0', () {
      expect(puedesGastarAlDia(libre: 0, dias: 5), 0);
      expect(puedesGastarAlDia(libre: -35000, dias: 5), 0);
    });
    test('dias menor a 1 lanza ArgumentError', () {
      expect(() => puedesGastarAlDia(libre: 100, dias: 0), throwsArgumentError);
    });
  });

  group('calcularNumeroPrincipal', () {
    test('quincenal a mitad del periodo', () {
      final r = calcularNumeroPrincipal(
        hoy: DateTime(2026, 12, 5, 14),
        asignadoALibre: 300000,
        fechaUltimoIngreso: DateTime(2026, 11, 30),
        proximoIngresoEsperado: DateTime(2026, 12, 15),
        gastos: [
          GastoDelPeriodo(montoCentavos: 9999, fecha: DateTime(2026, 11, 29)),
          GastoDelPeriodo(montoCentavos: 45000, fecha: DateTime(2026, 12, 1)),
          GastoDelPeriodo(
            montoCentavos: 120000,
            fecha: DateTime(2026, 12, 3),
            esPagoDeCompromiso: true,
          ),
        ],
      );
      expect(r.libre, 255000);
      expect(r.dias, 10);
      expect(r.alDia, 25500);
      expect(r.esperandoIngreso, isFalse);
    });

    test('irregular sin próxima fecha usa 15 días desde el ingreso', () {
      final r = calcularNumeroPrincipal(
        hoy: DateTime(2026, 12, 5),
        asignadoALibre: 110000,
        fechaUltimoIngreso: DateTime(2026, 12, 1),
        gastos: const [],
      );
      expect(r.libre, 110000);
      expect(r.dias, 11);
      expect(r.alDia, 10000);
      expect(r.esperandoIngreso, isFalse);
    });

    test('el día que debía llegar el ingreso ya se está esperando', () {
      final r = calcularNumeroPrincipal(
        hoy: DateTime(2026, 12, 15),
        asignadoALibre: 300000,
        fechaUltimoIngreso: DateTime(2026, 11, 30),
        proximoIngresoEsperado: DateTime(2026, 12, 15),
        gastos: [
          GastoDelPeriodo(montoCentavos: 150000, fecha: DateTime(2026, 12, 10)),
        ],
      );
      expect(r.libre, 150000);
      expect(r.dias, 15);
      expect(r.alDia, 10000);
      expect(r.esperandoIngreso, isTrue);
    });

    test('irregular con el horizonte vencido se estira 15 días', () {
      final r = calcularNumeroPrincipal(
        hoy: DateTime(2026, 12, 20),
        asignadoALibre: 30000,
        fechaUltimoIngreso: DateTime(2026, 12, 1),
        gastos: const [],
      );
      expect(r.dias, 15);
      expect(r.alDia, 2000);
      expect(r.esperandoIngreso, isTrue);
    });

    test('excedido: libre negativo y al día en 0', () {
      final r = calcularNumeroPrincipal(
        hoy: DateTime(2026, 12, 10),
        asignadoALibre: 300000,
        fechaUltimoIngreso: DateTime(2026, 11, 30),
        proximoIngresoEsperado: DateTime(2026, 12, 15),
        gastos: [
          GastoDelPeriodo(montoCentavos: 335000, fecha: DateTime(2026, 12, 9)),
        ],
      );
      expect(r.libre, -35000);
      expect(r.dias, 5);
      expect(r.alDia, 0);
      expect(r.esperandoIngreso, isFalse);
    });
  });
}
