import 'package:flutter_test/flutter_test.dart';
import 'package:lana/domain/recordatorios.dart';

void main() {
  final ahora = DateTime(2026, 12, 5, 10, 30);

  List<String> titulos(List<Recordatorio> r) => [for (final x in r) x.titulo];

  test('compromiso: 3 días antes, 1 día antes y el mismo día a las 9', () {
    final r = planearRecordatorios(
      ahora: ahora,
      compromisos: [
        AvisoCompromiso(
          nombre: 'Renta',
          vencimiento: DateTime(2026, 12, 15),
          monto: 800000,
        ),
      ],
      ingresos: const [],
      diasDiario: 0,
    );
    expect(titulos(r), [
      'Vence en 3 días: Renta',
      'Vence mañana: Renta',
      'Vence hoy: Renta',
    ]);
    expect(
      [for (final x in r) x.cuando],
      [
        DateTime(2026, 12, 12, 9),
        DateTime(2026, 12, 14, 9),
        DateTime(2026, 12, 15, 9),
      ],
    );
    expect(r.every((x) => x.cuerpo == r'$8,000.00 vence el 15/12'), isTrue);
    expect([for (final x in r) x.id], [1, 2, 3]);
  });

  test('no programa avisos que ya pasaron (ni a esta misma hora)', () {
    final r = planearRecordatorios(
      ahora: DateTime(2026, 12, 14, 9),
      compromisos: [
        AvisoCompromiso(
          nombre: 'Luz',
          vencimiento: DateTime(2026, 12, 15),
          monto: 40000,
        ),
      ],
      ingresos: const [],
      diasDiario: 0,
    );
    expect(titulos(r), ['Vence hoy: Luz']);
  });

  test('compromisos en 0 no avisan', () {
    final r = planearRecordatorios(
      ahora: ahora,
      compromisos: [
        AvisoCompromiso(
          nombre: 'Pagado',
          vencimiento: DateTime(2026, 12, 20),
          monto: 0,
        ),
      ],
      ingresos: const [],
      diasDiario: 0,
    );
    expect(r, isEmpty);
  });

  test('ingreso esperado: aviso a las 9 de ese día', () {
    final r = planearRecordatorios(
      ahora: ahora,
      compromisos: const [],
      ingresos: [
        IngresoEsperado(nombre: 'Sueldo', fecha: DateTime(2026, 12, 15)),
        IngresoEsperado(nombre: 'Ayer', fecha: DateTime(2026, 12, 4)),
      ],
      diasDiario: 0,
    );
    expect(r, hasLength(1));
    expect(r.single.titulo, 'Hoy esperas tu ingreso');
    expect(r.single.cuerpo, 'Registra "Sueldo" cuando llegue para repartirlo.');
    expect(r.single.cuando, DateTime(2026, 12, 15, 9));
  });

  test('recordatorio diario a las 21 h, desde hoy, por N días', () {
    final r = planearRecordatorios(
      ahora: ahora,
      compromisos: const [],
      ingresos: const [],
      diasDiario: 3,
    );
    expect(titulos(r), List.filled(3, '¿Registraste tus gastos de hoy?'));
    expect(
      [for (final x in r) x.cuando],
      [
        DateTime(2026, 12, 5, 21),
        DateTime(2026, 12, 6, 21),
        DateTime(2026, 12, 7, 21),
      ],
    );
    expect(r.first.cuerpo, 'Anótalos para que tu número esté al día.');
  });

  test('después de las 21 h el diario empieza mañana; por defecto son 7', () {
    final r = planearRecordatorios(
      ahora: DateTime(2026, 12, 5, 22),
      compromisos: const [],
      ingresos: const [],
    );
    expect(r, hasLength(6));
    expect(r.first.cuando, DateTime(2026, 12, 6, 21));
  });

  test('todo junto, ordenado por hora, con ids 1..n', () {
    final r = planearRecordatorios(
      ahora: ahora,
      compromisos: [
        AvisoCompromiso(
          nombre: 'Internet',
          vencimiento: DateTime(2026, 12, 7),
          monto: 59900,
        ),
      ],
      ingresos: [
        IngresoEsperado(nombre: 'Sueldo', fecha: DateTime(2026, 12, 6)),
      ],
      diasDiario: 2,
    );
    expect(titulos(r), [
      '¿Registraste tus gastos de hoy?', // 5 dic 21 h
      'Vence mañana: Internet', // 6 dic 9 h (va primero que el ingreso)
      'Hoy esperas tu ingreso', // 6 dic 9 h
      '¿Registraste tus gastos de hoy?', // 6 dic 21 h
      'Vence hoy: Internet', // 7 dic 9 h
    ]);
    expect([for (final x in r) x.id], [1, 2, 3, 4, 5]);
  });

  test(
    'nunca más de "maximo" (iOS permite 64), quedándose con los primeros',
    () {
      final compromisos = [
        for (var i = 0; i < 40; i++)
          AvisoCompromiso(
            nombre: 'C$i',
            vencimiento: DateTime(2026, 12, 10 + i),
            monto: 100,
          ),
      ];
      final r = planearRecordatorios(
        ahora: ahora,
        compromisos: compromisos,
        ingresos: const [],
      );
      expect(r, hasLength(60));
      expect(r.last.id, 60);
      for (var i = 1; i < r.length; i++) {
        expect(r[i].cuando.isBefore(r[i - 1].cuando), isFalse);
      }
      final pocos = planearRecordatorios(
        ahora: ahora,
        compromisos: compromisos,
        ingresos: const [],
        maximo: 5,
      );
      expect(
        [for (final x in pocos) x.cuando],
        [for (final x in r.take(5)) x.cuando],
      );
    },
  );
}
