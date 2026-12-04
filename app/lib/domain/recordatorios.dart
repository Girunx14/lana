import 'dinero.dart';

const horaAvisoManana = 9;
const horaAvisoNoche = 21;

class AvisoCompromiso {
  const AvisoCompromiso({
    required this.nombre,
    required this.vencimiento,
    required this.monto,
  });

  final String nombre;
  final DateTime vencimiento;
  final int monto;
}

class IngresoEsperado {
  const IngresoEsperado({required this.nombre, required this.fecha});

  final String nombre;
  final DateTime fecha;
}

class AvisoCorte {
  const AvisoCorte({required this.nombre, required this.fecha});

  final String nombre;
  final DateTime fecha;
}

class Recordatorio {
  const Recordatorio({
    required this.id,
    required this.cuando,
    required this.titulo,
    required this.cuerpo,
  });

  final int id;
  final DateTime cuando;
  final String titulo;
  final String cuerpo;
}

List<Recordatorio> planearRecordatorios({
  required DateTime ahora,
  required List<AvisoCompromiso> compromisos,
  required List<IngresoEsperado> ingresos,
  List<AvisoCorte> cortes = const [],
  int diasDiario = 7,
  int maximo = 60,
}) {
  final candidatos =
      <({int indice, DateTime cuando, String titulo, String cuerpo})>[];
  var indice = 0;

  void agregar(DateTime cuando, String titulo, String cuerpo) {
    if (!cuando.isAfter(ahora)) return;
    candidatos.add((
      indice: indice++,
      cuando: cuando,
      titulo: titulo,
      cuerpo: cuerpo,
    ));
  }

  for (final c in compromisos) {
    if (c.monto <= 0) continue;
    final v = c.vencimiento;
    final cuerpo = '${formatearCentavos(c.monto)} vence el ${v.day}/${v.month}';
    agregar(
      DateTime(v.year, v.month, v.day - 3, horaAvisoManana),
      'Vence en 3 días: ${c.nombre}',
      cuerpo,
    );
    agregar(
      DateTime(v.year, v.month, v.day - 1, horaAvisoManana),
      'Vence mañana: ${c.nombre}',
      cuerpo,
    );
    agregar(
      DateTime(v.year, v.month, v.day, horaAvisoManana),
      'Vence hoy: ${c.nombre}',
      cuerpo,
    );
  }

  for (final c in cortes) {
    final f = c.fecha;
    agregar(
      DateTime(f.year, f.month, f.day, horaAvisoManana),
      'Hoy es el corte de ${c.nombre}',
      'Lo que compres desde mañana entra en el siguiente corte.',
    );
  }

  for (final i in ingresos) {
    final f = i.fecha;
    agregar(
      DateTime(f.year, f.month, f.day, horaAvisoManana),
      'Hoy esperas tu ingreso',
      'Registra "${i.nombre}" cuando llegue para repartirlo.',
    );
  }

  for (var d = 0; d < diasDiario; d++) {
    agregar(
      DateTime(ahora.year, ahora.month, ahora.day + d, horaAvisoNoche),
      '¿Registraste tus gastos de hoy?',
      'Anótalos para que tu número esté al día.',
    );
  }

  candidatos.sort((a, b) {
    final cmp = a.cuando.compareTo(b.cuando);
    return cmp != 0 ? cmp : a.indice.compareTo(b.indice);
  });

  final limite = candidatos.length < maximo ? candidatos.length : maximo;
  return [
    for (var i = 0; i < limite; i++)
      Recordatorio(
        id: i + 1,
        cuando: candidatos[i].cuando,
        titulo: candidatos[i].titulo,
        cuerpo: candidatos[i].cuerpo,
      ),
  ];
}
