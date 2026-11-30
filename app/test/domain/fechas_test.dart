import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/fechas.dart';

void main() {
  group('soloFecha', () {
    test('quita la hora', () {
      expect(
        soloFecha(DateTime(2026, 11, 30, 23, 59, 59)),
        DateTime(2026, 11, 30),
      );
    });
  });

  group('ultimoDiaDelMes', () {
    test('meses de 28, 29, 30 y 31 días', () {
      expect(ultimoDiaDelMes(2026, 2), 28);
      expect(ultimoDiaDelMes(2028, 2), 29);
      expect(ultimoDiaDelMes(2000, 2), 29);
      expect(ultimoDiaDelMes(2100, 2), 28);
      expect(ultimoDiaDelMes(2026, 4), 30);
      expect(ultimoDiaDelMes(2026, 1), 31);
      expect(ultimoDiaDelMes(2026, 12), 31);
    });
  });

  group('fechaDePago', () {
    test('día que sí existe', () {
      expect(fechaDePago(2026, 3, 15), DateTime(2026, 3, 15));
    });
    test('día mayor al último del mes se recorre al último', () {
      expect(fechaDePago(2026, 2, 31), DateTime(2026, 2, 28));
      expect(fechaDePago(2028, 2, 30), DateTime(2028, 2, 29));
      expect(fechaDePago(2026, 4, 31), DateTime(2026, 4, 30));
    });
    test('día fuera de 1..31 lanza ArgumentError', () {
      expect(() => fechaDePago(2026, 3, 0), throwsArgumentError);
      expect(() => fechaDePago(2026, 3, 32), throwsArgumentError);
    });
  });

  group(
    'siguienteQuincena (días 15 y último del mes, estrictamente después)',
    () {
      final casos = <DateTime, DateTime>{
        DateTime(2026, 11, 30): DateTime(2026, 12, 15),
        DateTime(2026, 12, 1): DateTime(2026, 12, 15),
        DateTime(2026, 12, 14): DateTime(2026, 12, 15),
        DateTime(2026, 12, 15): DateTime(2026, 12, 31),
        DateTime(2026, 12, 20): DateTime(2026, 12, 31),
        DateTime(2026, 12, 31): DateTime(2027, 1, 15),
        DateTime(2026, 2, 15): DateTime(2026, 2, 28),
        DateTime(2028, 2, 15): DateTime(2028, 2, 29),
        DateTime(2026, 4, 16): DateTime(2026, 4, 30),
        DateTime(2026, 12, 15, 10, 30): DateTime(2026, 12, 31),
      };
      casos.forEach((desde, esperado) {
        test('$desde → $esperado', () {
          expect(siguienteQuincena(desde), esperado);
        });
      });
    },
  );

  group('siguienteMensual (estrictamente después)', () {
    test('antes y en el día de pago', () {
      expect(
        siguienteMensual(DateTime(2026, 11, 30), 15),
        DateTime(2026, 12, 15),
      );
      expect(
        siguienteMensual(DateTime(2026, 12, 10), 15),
        DateTime(2026, 12, 15),
      );
      expect(
        siguienteMensual(DateTime(2026, 12, 15), 15),
        DateTime(2027, 1, 15),
      );
      expect(siguienteMensual(DateTime(2026, 12, 31), 1), DateTime(2027, 1, 1));
    });
    test('día 31 se recorre en cada mes sin "pegarse" al día corto', () {
      expect(
        siguienteMensual(DateTime(2026, 1, 30), 31),
        DateTime(2026, 1, 31),
      );
      expect(
        siguienteMensual(DateTime(2026, 1, 31), 31),
        DateTime(2026, 2, 28),
      );
      expect(
        siguienteMensual(DateTime(2026, 2, 28), 31),
        DateTime(2026, 3, 31),
      );
    });
    test('ignora la hora de "desde"', () {
      expect(
        siguienteMensual(DateTime(2026, 12, 15, 8), 15),
        DateTime(2027, 1, 15),
      );
    });
    test('día fuera de 1..31 lanza ArgumentError', () {
      expect(
        () => siguienteMensual(DateTime(2026, 1, 1), 0),
        throwsArgumentError,
      );
      expect(
        () => siguienteMensual(DateTime(2026, 1, 1), 32),
        throwsArgumentError,
      );
    });
  });

  group('diasEntre (días de calendario, ignora la hora)', () {
    test('casos básicos', () {
      expect(diasEntre(DateTime(2026, 11, 30), DateTime(2026, 12, 15)), 15);
      expect(diasEntre(DateTime(2026, 11, 30), DateTime(2026, 11, 30)), 0);
      expect(diasEntre(DateTime(2026, 12, 15), DateTime(2026, 11, 30)), -15);
    });
    test('cruza año y febrero bisiesto', () {
      expect(diasEntre(DateTime(2026, 12, 31), DateTime(2027, 1, 1)), 1);
      expect(diasEntre(DateTime(2028, 2, 28), DateTime(2028, 3, 1)), 2);
    });
    test('la hora no cambia el resultado', () {
      expect(
        diasEntre(DateTime(2026, 11, 30, 23), DateTime(2026, 12, 1, 1)),
        1,
      );
      expect(
        diasEntre(DateTime(2026, 11, 30, 1), DateTime(2026, 12, 1, 23)),
        1,
      );
    });
    test('no se rompe con cambios de horario de verano', () {
      expect(diasEntre(DateTime(2026, 3, 1), DateTime(2026, 4, 1)), 31);
      expect(diasEntre(DateTime(2026, 10, 1), DateTime(2026, 11, 30)), 60);
    });
  });
}
