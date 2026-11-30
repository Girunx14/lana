import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/plan_deudas.dart';

DeudaPlan _d(
  String id, {
  required int saldo,
  int tasa = 0,
  int minimo = 0,
  int? prioridad,
}) => DeudaPlan(
  id: id,
  nombre: 'Deuda $id',
  saldo: saldo,
  tasaAnualBp: tasa,
  pagoMinimo: minimo,
  prioridad: prioridad,
);

List<String> _ids(List<DeudaPlan> d) => [for (final x in d) x.id];

void main() {
  group('ordenarDeudas', () {
    final a = _d('A', saldo: 100000, tasa: 6000);
    final b = _d('B', saldo: 50000, tasa: 3000);
    final c = _d('C', saldo: 20000, tasa: 0);

    test('avalancha: tasa más alta primero', () {
      expect(_ids(ordenarDeudas([c, b, a], EstrategiaDeuda.avalancha)), [
        'A',
        'B',
        'C',
      ]);
    });

    test('bola de nieve: saldo más chico primero', () {
      expect(_ids(ordenarDeudas([a, b, c], EstrategiaDeuda.bolaDeNieve)), [
        'C',
        'B',
        'A',
      ]);
    });

    test('empates: avalancha por saldo, bola por tasa, luego captura', () {
      final x = _d('X', saldo: 30000, tasa: 5000);
      final y = _d('Y', saldo: 10000, tasa: 5000);
      final z = _d('Z', saldo: 10000, tasa: 9000);
      final w = _d('W', saldo: 10000, tasa: 9000);
      expect(_ids(ordenarDeudas([x, y], EstrategiaDeuda.avalancha)), [
        'Y',
        'X',
      ]);
      expect(_ids(ordenarDeudas([y, z], EstrategiaDeuda.bolaDeNieve)), [
        'Z',
        'Y',
      ]);
      expect(_ids(ordenarDeudas([w, z], EstrategiaDeuda.avalancha)), [
        'W',
        'Z',
      ]);
    });

    test('las que tienen prioridad van primero, en su orden', () {
      final b1 = _d('B', saldo: 50000, tasa: 3000, prioridad: 2);
      final c1 = _d('C', saldo: 20000, tasa: 0, prioridad: 1);
      expect(_ids(ordenarDeudas([a, b1, c1], EstrategiaDeuda.avalancha)), [
        'C',
        'B',
        'A',
      ]);
      // Misma prioridad: desempata la estrategia.
      final p1 = _d('P', saldo: 10, tasa: 100, prioridad: 1);
      final q1 = _d('Q', saldo: 10, tasa: 900, prioridad: 1);
      expect(_ids(ordenarDeudas([p1, q1, a], EstrategiaDeuda.avalancha)), [
        'Q',
        'P',
        'A',
      ]);
    });

    test('las liquidadas (saldo 0 o menos) no entran', () {
      final cero = _d('0', saldo: 0, tasa: 9000);
      expect(_ids(ordenarDeudas([cero, b], EstrategiaDeuda.avalancha)), ['B']);
    });
  });

  group('interesMensual', () {
    test('saldo × tasa / 12, redondeando a la mitad hacia arriba', () {
      expect(interesMensual(120000, 12000), 12000);
      expect(interesMensual(100001, 1), 1); // 0.83 → 1
      expect(interesMensual(50000, 1), 0); // 0.41 → 0
      expect(interesMensual(60000, 1), 1); // 0.5 → 1
      expect(interesMensual(0, 9000), 0);
    });
  });

  group('simularPlan', () {
    test('una deuda sin intereses', () {
      final r = simularPlan(
        deudas: [_d('A', saldo: 100000, minimo: 10000)],
        pagoMensual: 30000,
        estrategia: EstrategiaDeuda.avalancha,
      );
      expect(r.alcanza, isTrue);
      expect(r.meses, 4);
      expect(r.mesLiquidacion, {'A': 4});
      expect(r.interesesTotales, 0);
      expect(
        [for (final m in r.calendario) m.pagos['A']],
        [30000, 30000, 30000, 10000],
      );
      expect(r.calendario.last.saldos['A'], 0);
    });

    test('mínimos primero, extra a la prioritaria y luego bola de nieve', () {
      final r = simularPlan(
        deudas: [
          _d('A', saldo: 100000, minimo: 10000),
          _d('B', saldo: 30000, minimo: 10000),
        ],
        pagoMensual: 20000,
        estrategia: EstrategiaDeuda.bolaDeNieve,
      );
      final m1 = r.calendario.first;
      expect(m1.numero, 1);
      expect(m1.pagos, {'B': 10000, 'A': 10000});
      expect(m1.saldos, {'A': 90000, 'B': 20000});
      expect(r.mesLiquidacion, {'B': 3, 'A': 7});
      expect(r.meses, 7);
      // Ya sin B, A recibe los 200 completos.
      expect(r.calendario[3].pagos, {'A': 20000});
    });

    test('con sobrante: el extra va a la primera', () {
      final r = simularPlan(
        deudas: [
          _d('A', saldo: 100000, minimo: 10000),
          _d('B', saldo: 30000, minimo: 10000),
        ],
        pagoMensual: 30000,
        estrategia: EstrategiaDeuda.bolaDeNieve,
      );
      expect(r.calendario.first.pagos, {'B': 20000, 'A': 10000});
      expect(r.mesLiquidacion['B'], 2);
    });

    test('intereses se cargan antes de pagar', () {
      final r = simularPlan(
        deudas: [_d('A', saldo: 120000, tasa: 12000)],
        pagoMensual: 50000,
        estrategia: EstrategiaDeuda.avalancha,
      );
      expect([for (final m in r.calendario) m.intereses], [12000, 8200, 4020]);
      expect([for (final m in r.calendario) m.saldos['A']], [82000, 40200, 0]);
      expect(r.calendario.last.pagos['A'], 44220);
      expect(r.interesesTotales, 24220);
      expect(r.meses, 3);
    });

    test(
      'si el pago no cubre los mínimos, se pagan en orden hasta donde alcance',
      () {
        final r = simularPlan(
          deudas: [
            _d('A', saldo: 100000, minimo: 10000),
            _d('B', saldo: 100000, minimo: 10000),
          ],
          pagoMensual: 15000,
          estrategia: EstrategiaDeuda.avalancha,
        );
        expect(r.calendario.first.pagos, {'A': 10000, 'B': 5000});
      },
    );

    test('si nunca se paga, alcanza es false y meses null', () {
      final r = simularPlan(
        deudas: [
          _d('A', saldo: 100000, tasa: 12000),
          _d('B', saldo: 1000, minimo: 1000),
        ],
        pagoMensual: 10000,
        estrategia: EstrategiaDeuda.avalancha,
        maxMeses: 24,
      );
      expect(r.alcanza, isFalse);
      expect(r.meses, isNull);
      expect(r.calendario, hasLength(24));
      expect(r.mesLiquidacion, {'B': 1}); // B sí se liquida
    });

    test('sin deudas: alcanza en 0 meses', () {
      final r = simularPlan(
        deudas: [_d('A', saldo: 0)],
        pagoMensual: 10000,
        estrategia: EstrategiaDeuda.avalancha,
      );
      expect(r.alcanza, isTrue);
      expect(r.meses, 0);
      expect(r.calendario, isEmpty);
      expect(r.interesesTotales, 0);
    });

    test('pago mensual negativo es error', () {
      expect(
        () => simularPlan(
          deudas: const [],
          pagoMensual: -1,
          estrategia: EstrategiaDeuda.avalancha,
        ),
        throwsArgumentError,
      );
    });
  });

  group('simularSoloMinimos y compararConMinimos', () {
    test('cada deuda paga solo su mínimo; lo liberado no se reasigna', () {
      final r = simularSoloMinimos(
        deudas: [
          _d('A', saldo: 100000, minimo: 10000),
          _d('B', saldo: 30000, minimo: 10000),
        ],
      );
      expect(r.mesLiquidacion, {'B': 3, 'A': 10});
      expect(r.meses, 10);
      expect(r.calendario[3].pagos, {'A': 10000});
    });

    test('compara meses e intereses', () {
      final deudas = [
        _d('A', saldo: 120000, tasa: 12000, minimo: 15000),
        _d('B', saldo: 30000, tasa: 2400, minimo: 5000),
      ];
      final c = compararConMinimos(
        deudas: deudas,
        pagoMensual: 40000,
        estrategia: EstrategiaDeuda.avalancha,
      );
      final plan = simularPlan(
        deudas: deudas,
        pagoMensual: 40000,
        estrategia: EstrategiaDeuda.avalancha,
      );
      final min = simularSoloMinimos(deudas: deudas);
      expect(c.plan.meses, plan.meses);
      expect(c.soloMinimos.meses, min.meses);
      expect(
        c.interesesAhorrados,
        min.interesesTotales - plan.interesesTotales,
      );
      expect(c.mesesAhorrados, min.meses! - plan.meses!);
      expect(c.interesesAhorrados, greaterThan(0));
      expect(c.mesesAhorrados, greaterThan(0));
    });

    test(
      'si solo con mínimos nunca terminas, los meses ahorrados son null',
      () {
        final c = compararConMinimos(
          deudas: [_d('A', saldo: 100000, tasa: 12000, minimo: 10000)],
          pagoMensual: 30000,
          estrategia: EstrategiaDeuda.avalancha,
        );
        expect(c.soloMinimos.alcanza, isFalse);
        expect(c.plan.alcanza, isTrue);
        expect(c.mesesAhorrados, isNull);
      },
    );
  });

  test('propiedades: nunca paga de más ni deja saldos negativos, y el plan '
      'no es peor que solo mínimos', () {
    final rnd = Random(3);
    for (var n = 0; n < 400; n++) {
      final deudas = [
        for (var i = 0; i < 1 + rnd.nextInt(5); i++)
          _d(
            '$i',
            saldo: rnd.nextInt(2000000),
            tasa: rnd.nextInt(9000),
            minimo: 1000 + rnd.nextInt(50000),
            prioridad: rnd.nextInt(4) == 0 ? 1 + rnd.nextInt(3) : null,
          ),
      ];
      final sumaMin = deudas.fold(0, (s, d) => s + d.pagoMinimo);
      final pago = sumaMin + rnd.nextInt(100000);
      final e = EstrategiaDeuda.values[rnd.nextInt(2)];
      final r = simularPlan(deudas: deudas, pagoMensual: pago, estrategia: e);
      for (final m in r.calendario) {
        expect(
          m.pagos.values.fold(0, (s, p) => s + p),
          lessThanOrEqualTo(pago),
        );
        expect(m.pagos.values.every((p) => p > 0), isTrue);
        expect(m.saldos.values.every((s) => s >= 0), isTrue);
      }
      final min = simularSoloMinimos(deudas: deudas);
      if (min.alcanza) {
        expect(r.alcanza, isTrue, reason: 'caso $n');
        expect(r.meses!, lessThanOrEqualTo(min.meses!), reason: 'caso $n');
        expect(
          r.interesesTotales,
          lessThanOrEqualTo(min.interesesTotales),
          reason: 'caso $n',
        );
      }
    }
  });
}
