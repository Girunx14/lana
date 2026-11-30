String fechaCorta(DateTime fecha) => '${fecha.day}/${fecha.month}';

int? leerDia(String texto) {
  final valor = int.tryParse(texto.trim());
  if (valor == null || valor < 1 || valor > 31) {
    return null;
  }
  return valor;
}
