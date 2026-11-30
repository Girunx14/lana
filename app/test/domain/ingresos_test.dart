import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/ingresos.dart';

void main() {
  group('proximasFechasDeIngreso', () {
    test('quincenal: días 15 y último, estrictamente después de desde', () {
      expect(
        proximasFechasDeIngreso(
          frecuencia: FrecuenciaIngreso.quincenal,
          desde: DateTime(2026, 12, 15, 10),
          cantidad: 4,
        ),
        [
          DateTime(2026, 12, 31),
          DateTime(2027, 1, 15),
          DateTime(2027, 1, 31),
          DateTime(2027, 2, 15),
        ],
      );
    });

    test('mensual: recorta el día en cada mes sin pegarse al corto', () {
      expect(
        proximasFechasDeIngreso(
          frecuencia: FrecuenciaIngreso.mensual,
          desde: DateTime(2026, 12, 31),
          diaDePago: 31,
          cantidad: 3,
        ),
        [DateTime(2027, 1, 31), DateTime(2027, 2, 28), DateTime(2027, 3, 31)],
      );
    });

    test('irregular: cada 15 días desde "desde"', () {
      expect(
        proximasFechasDeIngreso(
          frecuencia: FrecuenciaIngreso.irregular,
          desde: DateTime(2026, 12, 20, 18),
          cantidad: 3,
        ),
        [DateTime(2027, 1, 4), DateTime(2027, 1, 19), DateTime(2027, 2, 3)],
      );
    });

    test('cantidad 0 regresa lista vacía', () {
      expect(
        proximasFechasDeIngreso(
          frecuencia: FrecuenciaIngreso.quincenal,
          desde: DateTime(2026, 12, 1),
          cantidad: 0,
        ),
        isEmpty,
      );
    });

    test('mensual sin diaDePago lanza ArgumentError', () {
      expect(
        () => proximasFechasDeIngreso(
          frecuencia: FrecuenciaIngreso.mensual,
          desde: DateTime(2026, 12, 1),
          cantidad: 2,
        ),
        throwsArgumentError,
      );
    });

    test('cantidad negativa lanza ArgumentError', () {
      expect(
        () => proximasFechasDeIngreso(
          frecuencia: FrecuenciaIngreso.irregular,
          desde: DateTime(2026, 12, 1),
          cantidad: -1,
        ),
        throwsArgumentError,
      );
    });
  });
}
