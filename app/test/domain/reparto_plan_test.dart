import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/reparto.dart';

final _dic15 = DateTime(2026, 12, 15);
final _proximos = [
  DateTime(2026, 12, 31),
  DateTime(2027, 1, 15),
  DateTime(2027, 1, 31),
];

final _renta = Compromiso(
  id: 'renta',
  tipo: TipoCompromiso.gastoFijo,
  vencimiento: DateTime(2027, 1, 1),
  monto: 800000,
);

Compromiso _visa({int yaApartado = 0, DateTime? vence}) => Compromiso(
  id: 'visa',
  tipo: TipoCompromiso.tarjeta,
  vencimiento: vence ?? DateTime(2026, 12, 20),
  monto: 300000,
  pagoMinimo: 50000,
  yaApartado: yaApartado,
);

/// Vence después del siguiente ingreso: se aparta la mitad del pago.
final _coche = Compromiso(
  id: 'coche',
  tipo: TipoCompromiso.deuda,
  vencimiento: DateTime(2027, 1, 10),
  monto: 45000,
);

const _deudaVisa = DeudaReparto(compromisoId: 'visa', saldo: 300000);
const _deudaCoche = DeudaReparto(compromisoId: 'coche', saldo: 900000);

Reparto _repartir(int monto, List<Compromiso> compromisos, PlanReparto? plan) =>
    repartirIngreso(
      monto: monto,
      fechaIngreso: _dic15,
      proximosIngresos: _proximos,
      compromisos: compromisos,
      plan: plan,
    );

Map<String, int> _porId(Reparto r) => {
  for (final a in r.asignaciones) a.compromisoId: a.monto,
};

void main() {
  test('sin plan: igual que antes, la tarjeta se paga completa', () {
    final r = _repartir(500000, [_visa()], null);
    expect(_porId(r), {'visa': 300000});
    expect(r.libre, 200000);
    expect(r.fondo, 0);
    expect(r.extras, isEmpty);
  });

  test('orden: obligatorio, apartados, vivir, fondo y extra a la primera', () {
    final r = _repartir(
      1000000,
      [_renta, _visa(), _coche],
      const PlanReparto(
        paraVivir: 300000,
        faltaFondo: 60000,
        deudas: [_deudaVisa, _deudaCoche],
      ),
    );
    // 50,000 de mínimo + 167,500 de extra; renta y coche a la mitad.
    expect(_porId(r), {'visa': 217500, 'renta': 400000, 'coche': 22500});
    expect(
      [for (final a in r.asignaciones) a.compromisoId],
      ['visa', 'renta', 'coche'],
    );
    expect(r.extras, {'visa': 167500});
    expect(r.fondo, 60000);
    expect(r.libre, 300000);
    expect(r.sinCubrir, isEmpty);
  });

  test('si la primera deuda se cubre, el extra sigue con la siguiente', () {
    final r = _repartir(
      1200000,
      [_renta, _visa(), _coche],
      const PlanReparto(
        paraVivir: 300000,
        faltaFondo: 60000,
        deudas: [_deudaVisa, _deudaCoche],
      ),
    );
    expect(_porId(r), {'visa': 300000, 'renta': 400000, 'coche': 140000});
    expect(r.extras, {'visa': 250000, 'coche': 117500});
    expect(r.libre, 300000);
  });

  test('lo que sobra después de cubrir todas las deudas es libre', () {
    final r = _repartir(1000000, [
      _visa(),
    ], const PlanReparto(paraVivir: 300000, deudas: [_deudaVisa]));
    expect(_porId(r), {'visa': 300000});
    expect(r.libre, 700000);
  });

  test('si no alcanza: primero vivir, sin fondo ni extra', () {
    final r = _repartir(
      200000,
      [_visa()],
      const PlanReparto(
        paraVivir: 300000,
        faltaFondo: 60000,
        deudas: [_deudaVisa],
      ),
    );
    expect(_porId(r), {'visa': 50000});
    expect(r.libre, 150000);
    expect(r.fondo, 0);
    expect(r.extras, isEmpty);
  });

  test('si no alcanza ni el mínimo, queda como faltante', () {
    final r = _repartir(30000, [
      _visa(),
    ], const PlanReparto(paraVivir: 300000, deudas: [_deudaVisa]));
    expect(_porId(r), {'visa': 30000});
    expect(r.sinCubrir.single.monto, 20000);
    expect(r.libre, 0);
  });

  test('tarjeta que vence después: solo aparta parte del mínimo', () {
    final r = _repartir(300000, [
      _visa(vence: DateTime(2027, 1, 5)),
    ], const PlanReparto(paraVivir: 300000, deudas: [_deudaVisa]));
    expect(_porId(r), {'visa': 25000});
    expect(r.libre, 275000);
  });

  test('lo ya apartado cuenta para el mínimo y para el saldo', () {
    final r = _repartir(500000, [
      _visa(yaApartado: 200000),
    ], const PlanReparto(paraVivir: 300000, deudas: [_deudaVisa]));
    expect(_porId(r), {'visa': 100000});
    expect(r.extras, {'visa': 100000});
    expect(r.libre, 400000);
  });

  test('una deuda que no está en los compromisos se ignora', () {
    final r = _repartir(
      500000,
      const [],
      const PlanReparto(paraVivir: 300000, deudas: [_deudaVisa]),
    );
    expect(r.asignaciones, isEmpty);
    expect(r.libre, 500000);
  });

  test('asignaciones + fondo + libre siempre es el monto', () {
    for (var monto = 0; monto <= 2500000; monto += 33337) {
      final r = _repartir(
        monto,
        [_renta, _visa(), _coche],
        const PlanReparto(
          paraVivir: 300000,
          faltaFondo: 60000,
          deudas: [_deudaCoche, _deudaVisa],
        ),
      );
      final suma = r.asignaciones.fold<int>(0, (s, a) => s + a.monto);
      expect(suma + r.fondo + r.libre, monto, reason: 'monto = $monto');
      expect(r.asignaciones.every((a) => a.monto > 0), isTrue);
      expect(r.extras.values.every((e) => e > 0), isTrue);
    }
  });
}
