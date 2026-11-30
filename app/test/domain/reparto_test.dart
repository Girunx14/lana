import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/reparto.dart';

Map<String, int> _porId(List<AsignacionPropuesta> asignaciones) => {
  for (final a in asignaciones) a.compromisoId: a.monto,
};

List<String> _ids(List<AsignacionPropuesta> asignaciones) => [
  for (final a in asignaciones) a.compromisoId,
];

Map<String, int> _faltantes(List<Faltante> sinCubrir) => {
  for (final f in sinCubrir) f.compromisoId: f.monto,
};

int _suma(Reparto r) => r.asignaciones.fold(0, (s, a) => s + a.monto) + r.libre;

void main() {
  // Quincenal: ingreso del 15 de dic, los siguientes el 31 de dic y 15 de ene.
  final dic15 = DateTime(2026, 12, 15);
  final proximosQuincenal = [
    DateTime(2026, 12, 31),
    DateTime(2027, 1, 15),
    DateTime(2027, 1, 31),
  ];

  test('sin compromisos todo va a libre', () {
    final r = repartirIngreso(
      monto: 500000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: const [],
    );
    expect(r.asignaciones, isEmpty);
    expect(r.sinCubrir, isEmpty);
    expect(r.libre, 500000);
  });

  test('caso completo quincenal: obligatorios, tarjeta completa y renta proporcional', () {
    final r = repartirIngreso(
      monto: 1200000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'renta',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2027, 1, 1),
          monto: 800000,
        ),
        Compromiso(
          id: 'luz',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(
            2026,
            12,
            31,
          ), // el mismo día del siguiente ingreso
          monto: 40000,
        ),
        Compromiso(
          id: 'tarjeta',
          tipo: TipoCompromiso.tarjeta,
          vencimiento: DateTime(2026, 12, 28),
          monto: 300000,
          pagoMinimo: 50000,
        ),
        Compromiso(
          id: 'internet',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 20),
          monto: 60000,
        ),
      ],
    );
    expect(_ids(r.asignaciones), ['internet', 'tarjeta', 'luz', 'renta']);
    expect(_porId(r.asignaciones), {
      'internet': 60000,
      'tarjeta': 300000,
      'luz': 40000,
      'renta': 400000, // 2 ingresos antes del 1 de ene: la mitad
    });
    expect(r.sinCubrir, isEmpty);
    expect(r.libre, 400000);
    expect(_suma(r), 1200000);
  });

  test('si no alcanza, cubre por fecha y marca lo que falta', () {
    final r = repartirIngreso(
      monto: 100000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'prestamo',
          tipo: TipoCompromiso.deuda,
          vencimiento: DateTime(2026, 12, 25),
          monto: 50000,
        ),
        Compromiso(
          id: 'agua',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 18),
          monto: 70000,
        ),
      ],
    );
    expect(_ids(r.asignaciones), ['agua', 'prestamo']);
    expect(_porId(r.asignaciones), {'agua': 70000, 'prestamo': 30000});
    expect(_faltantes(r.sinCubrir), {'prestamo': 20000});
    expect(r.libre, 0);
  });

  test('tarjeta: primero los mínimos de todo, luego el resto del saldo', () {
    final r = repartirIngreso(
      monto: 200000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'tarjeta',
          tipo: TipoCompromiso.tarjeta,
          vencimiento: DateTime(2026, 12, 20),
          monto: 300000,
          pagoMinimo: 50000,
        ),
        Compromiso(
          id: 'renta',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 28),
          monto: 100000,
        ),
      ],
    );
    expect(_ids(r.asignaciones), ['tarjeta', 'renta']);
    expect(_porId(r.asignaciones), {'tarjeta': 100000, 'renta': 100000});
    expect(
      r.sinCubrir,
      isEmpty,
      reason: 'el saldo arriba del mínimo no es faltante',
    );
    expect(r.libre, 0);
  });

  test('tarjeta que no alcanza ni el mínimo', () {
    final r = repartirIngreso(
      monto: 30000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'tarjeta',
          tipo: TipoCompromiso.tarjeta,
          vencimiento: DateTime(2026, 12, 20),
          monto: 300000,
          pagoMinimo: 50000,
        ),
      ],
    );
    expect(_porId(r.asignaciones), {'tarjeta': 30000});
    expect(_faltantes(r.sinCubrir), {'tarjeta': 20000});
    expect(r.libre, 0);
  });

  test('tarjeta con saldo menor al mínimo solo aparta el saldo', () {
    final r = repartirIngreso(
      monto: 100000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'tarjeta',
          tipo: TipoCompromiso.tarjeta,
          vencimiento: DateTime(2026, 12, 20),
          monto: 20000,
          pagoMinimo: 50000,
        ),
      ],
    );
    expect(_porId(r.asignaciones), {'tarjeta': 20000});
    expect(r.sinCubrir, isEmpty);
    expect(r.libre, 80000);
  });

  test('lo ya apartado por ingresos anteriores se descuenta', () {
    final r = repartirIngreso(
      monto: 1000000,
      fechaIngreso: DateTime(2026, 12, 31),
      proximosIngresos: [DateTime(2027, 1, 15), DateTime(2027, 1, 31)],
      compromisos: [
        Compromiso(
          id: 'renta',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2027, 1, 1),
          monto: 800000,
          yaApartado: 400000,
        ),
        Compromiso(
          id: 'gym',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2027, 1, 5),
          monto: 50000,
          yaApartado: 50000, // ya cubierto: no aparece
        ),
      ],
    );
    expect(_porId(r.asignaciones), {'renta': 400000});
    expect(r.libre, 600000);
  });

  test(
    'tarjeta con lo ya apartado arriba del mínimo solo completa el saldo',
    () {
      final r = repartirIngreso(
        monto: 500000,
        fechaIngreso: dic15,
        proximosIngresos: proximosQuincenal,
        compromisos: [
          Compromiso(
            id: 'tarjeta',
            tipo: TipoCompromiso.tarjeta,
            vencimiento: DateTime(2026, 12, 20),
            monto: 300000,
            pagoMinimo: 50000,
            yaApartado: 100000,
          ),
        ],
      );
      expect(_porId(r.asignaciones), {'tarjeta': 200000});
      expect(r.sinCubrir, isEmpty);
      expect(r.libre, 300000);
    },
  );

  test('lo proporcional se limita al dinero que queda y nunca es faltante', () {
    final r = repartirIngreso(
      monto: 150000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'internet',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 20),
          monto: 50000,
        ),
        Compromiso(
          id: 'renta',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2027, 1, 1),
          monto: 800000,
        ),
      ],
    );
    expect(_porId(r.asignaciones), {'internet': 50000, 'renta': 100000});
    expect(r.sinCubrir, isEmpty);
    expect(r.libre, 0);
  });

  test('la parte proporcional se redondea hacia arriba al centavo', () {
    final r = repartirIngreso(
      monto: 1000000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'renta',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2027, 1, 1),
          monto: 100001,
        ),
      ],
    );
    expect(_porId(r.asignaciones), {'renta': 50001});
    expect(r.libre, 949999);
  });

  test('proporcional: cuenta los ingresos que caen antes del vencimiento', () {
    // Ingresos antes del 20 de ene: este (15 dic), 31 dic y 15 ene → 3 partes.
    final r = repartirIngreso(
      monto: 1000000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'seguro',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2027, 1, 20),
          monto: 90000,
        ),
        Compromiso(
          id: 'tarjeta',
          tipo: TipoCompromiso.tarjeta,
          vencimiento: DateTime(
            2027,
            1,
            5,
          ), // después del 31 dic: 2 partes del saldo
          monto: 300000,
          pagoMinimo: 50000,
        ),
      ],
    );
    expect(_ids(r.asignaciones), ['tarjeta', 'seguro']);
    expect(_porId(r.asignaciones), {'tarjeta': 150000, 'seguro': 30000});
    expect(r.libre, 820000);
  });

  test('si vence después de todos los próximos ingresos conocidos, usa los que hay', () {
    final r = repartirIngreso(
      monto: 1000000,
      fechaIngreso: DateTime(2026, 12, 1),
      proximosIngresos: [DateTime(2027, 1, 1)],
      compromisos: [
        Compromiso(
          id: 'anual',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2027, 6, 1),
          monto: 120000,
        ),
      ],
    );
    expect(_porId(r.asignaciones), {'anual': 60000});
  });

  test(
    'mensual: obligatorio antes del siguiente ingreso, proporcional después',
    () {
      final r = repartirIngreso(
        monto: 2000000,
        fechaIngreso: DateTime(2026, 12, 1),
        proximosIngresos: [DateTime(2027, 1, 1), DateTime(2027, 2, 1)],
        compromisos: [
          Compromiso(
            id: 'renta',
            tipo: TipoCompromiso.gastoFijo,
            vencimiento: DateTime(2026, 12, 5),
            monto: 800000,
          ),
          Compromiso(
            id: 'credito',
            tipo: TipoCompromiso.deuda,
            vencimiento: DateTime(2027, 1, 10),
            monto: 200000,
          ),
        ],
      );
      expect(_porId(r.asignaciones), {'renta': 800000, 'credito': 100000});
      expect(r.libre, 1100000);
    },
  );

  test('un compromiso vencido es obligatorio y va primero', () {
    final r = repartirIngreso(
      monto: 100000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'internet',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 20),
          monto: 60000,
        ),
        Compromiso(
          id: 'luz-atrasada',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 10),
          monto: 60000,
        ),
      ],
    );
    expect(_ids(r.asignaciones), ['luz-atrasada', 'internet']);
    expect(_porId(r.asignaciones), {'luz-atrasada': 60000, 'internet': 40000});
    expect(_faltantes(r.sinCubrir), {'internet': 20000});
  });

  test('misma fecha respeta el orden en que llegan', () {
    final r = repartirIngreso(
      monto: 50000,
      fechaIngreso: dic15,
      proximosIngresos: proximosQuincenal,
      compromisos: [
        Compromiso(
          id: 'b',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 20),
          monto: 40000,
        ),
        Compromiso(
          id: 'a',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 20),
          monto: 40000,
        ),
      ],
    );
    expect(_ids(r.asignaciones), ['b', 'a']);
    expect(_porId(r.asignaciones), {'b': 40000, 'a': 10000});
  });

  test('ignora la hora de las fechas', () {
    final r = repartirIngreso(
      monto: 100000,
      fechaIngreso: DateTime(2026, 12, 15, 23),
      proximosIngresos: [DateTime(2026, 12, 31, 8)],
      compromisos: [
        Compromiso(
          id: 'luz',
          tipo: TipoCompromiso.gastoFijo,
          vencimiento: DateTime(2026, 12, 31, 20), // mismo día: obligatorio
          monto: 40000,
        ),
      ],
    );
    expect(_porId(r.asignaciones), {'luz': 40000});
    expect(r.libre, 60000);
  });

  test('la suma de asignaciones más libre siempre es el monto', () {
    for (final monto in [0, 1, 99999, 250000, 1234567, 5000000]) {
      final r = repartirIngreso(
        monto: monto,
        fechaIngreso: dic15,
        proximosIngresos: proximosQuincenal,
        compromisos: [
          Compromiso(
            id: 't',
            tipo: TipoCompromiso.tarjeta,
            vencimiento: DateTime(2026, 12, 22),
            monto: 333333,
            pagoMinimo: 33333,
          ),
          Compromiso(
            id: 'f',
            tipo: TipoCompromiso.gastoFijo,
            vencimiento: DateTime(2026, 12, 19),
            monto: 77777,
          ),
          Compromiso(
            id: 'p',
            tipo: TipoCompromiso.deuda,
            vencimiento: DateTime(2027, 1, 7),
            monto: 155555,
          ),
        ],
      );
      expect(_suma(r), monto, reason: 'monto = $monto');
      expect(r.libre, greaterThanOrEqualTo(0));
      expect(r.asignaciones.every((a) => a.monto > 0), isTrue);
    }
  });

  test('errores de entrada lanzan ArgumentError', () {
    expect(
      () => repartirIngreso(
        monto: 1000,
        fechaIngreso: dic15,
        proximosIngresos: const [],
        compromisos: const [],
      ),
      throwsArgumentError,
    );
    expect(
      () => repartirIngreso(
        monto: -1,
        fechaIngreso: dic15,
        proximosIngresos: proximosQuincenal,
        compromisos: const [],
      ),
      throwsArgumentError,
    );
  });
}
