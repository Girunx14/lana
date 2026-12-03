String fechaCorta(DateTime fecha) => '${fecha.day}/${fecha.month}';

const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

String mesAnio(DateTime fecha) => '${_meses[fecha.month - 1]} ${fecha.year}';

int? leerDia(String texto) {
  final valor = int.tryParse(texto.trim());
  if (valor == null || valor < 1 || valor > 31) {
    return null;
  }
  return valor;
}
