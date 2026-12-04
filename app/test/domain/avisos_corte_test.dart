import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/recordatorios.dart';

void main() {
  test('corte: un aviso a las 9 del día de corte', () {
    final r = planearRecordatorios(
      ahora: DateTime(2026, 12, 5, 10),
      compromisos: const [],
      ingresos: const [],
      cortes: [AvisoCorte(nombre: 'Visa', fecha: DateTime(2026, 12, 12))],
      diasDiario: 0,
    );
    expect(r, hasLength(1));
    expect(r.single.cuando, DateTime(2026, 12, 12, 9));
    expect(r.single.titulo, 'Hoy es el corte de Visa');
    expect(
      r.single.cuerpo,
      'Lo que compres desde mañana entra en el siguiente corte.',
    );
  });

  test('si ya pasaron las 9 del día de corte, no avisa', () {
    final r = planearRecordatorios(
      ahora: DateTime(2026, 12, 12, 9),
      compromisos: const [],
      ingresos: const [],
      cortes: [AvisoCorte(nombre: 'Visa', fecha: DateTime(2026, 12, 12))],
      diasDiario: 0,
    );
    expect(r, isEmpty);
  });

  test('a la misma hora: vencimientos, cortes y luego ingresos', () {
    final dia = DateTime(2026, 12, 6);
    final r = planearRecordatorios(
      ahora: DateTime(2026, 12, 5, 10),
      compromisos: [AvisoCompromiso(nombre: 'Luz', vencimiento: dia, monto: 1)],
      ingresos: [IngresoEsperado(nombre: 'Sueldo', fecha: dia)],
      cortes: [AvisoCorte(nombre: 'Visa', fecha: dia)],
      diasDiario: 0,
    );
    expect(
      [for (final x in r) x.titulo],
      ['Vence hoy: Luz', 'Hoy es el corte de Visa', 'Hoy esperas tu ingreso'],
    );
  });
}
