import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/dinero.dart';

void main() {
  group('formatearCentavos', () {
    final casos = <int, String>{
      0: r'$0.00',
      1: r'$0.01',
      50: r'$0.50',
      1505: r'$15.05',
      100000: r'$1,000.00',
      123456: r'$1,234.56',
      123456789: r'$1,234,567.89',
      -1505: r'-$15.05',
      -123456: r'-$1,234.56',
    };
    casos.forEach((centavos, esperado) {
      test('$centavos → $esperado', () {
        expect(formatearCentavos(centavos), esperado);
      });
    });
  });

  group('parsearPesos acepta', () {
    final casos = <String, int>{
      '0': 0,
      '15': 1500,
      '15.5': 1550,
      '15.05': 1505,
      '0.01': 1,
      '.5': 50,
      '12.': 1200,
      '1000000': 100000000,
      '1,234.56': 123456,
      '1,234': 123400,
      r'$1,234.56': 123456,
      r'$15': 1500,
      ' 99.9 ': 9990,
    };
    casos.forEach((texto, esperado) {
      test('"$texto" → $esperado', () {
        expect(parsearPesos(texto), esperado);
      });
    });
  });

  group('parsearPesos rechaza (null)', () {
    const casos = [
      '',
      '   ',
      'abc',
      '.',
      r'$',
      '-5',
      '1.234', // más de 2 decimales
      '1.2.3',
      '1,23', // grupo de miles incompleto
      '12,34.5',
      '1 000',
      '15abc',
    ];
    for (final texto in casos) {
      test('"$texto"', () {
        expect(parsearPesos(texto), isNull);
      });
    }
  });

  test('ida y vuelta: parsearPesos(formatearCentavos(x)) == x', () {
    for (final x in [0, 1, 9, 10, 99, 100, 1505, 99999, 123456789]) {
      expect(parsearPesos(formatearCentavos(x)), x, reason: 'x = $x');
    }
  });
}
