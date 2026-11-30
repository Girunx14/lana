final _enteroValido = RegExp(r'^(?:\d+|\d{1,3}(?:,\d{3})+)$');
final _soloDigitos = RegExp(r'^\d*$');

String formatearCentavos(int centavos) {
  final esNegativo = centavos < 0;
  final absoluto = centavos.abs();
  final pesos = absoluto ~/ 100;
  final resto = absoluto % 100;

  final pesosStr = pesos.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < pesosStr.length; i++) {
    if (i > 0 && (pesosStr.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(pesosStr[i]);
  }

  final centavosStr = resto.toString().padLeft(2, '0');
  final prefijo = esNegativo ? r'-$' : r'$';
  return '$prefijo$buffer.$centavosStr';
}

int? parsearPesos(String texto) {
  var limpio = texto.trim();
  if (limpio.isEmpty) {
    return null;
  }

  if (limpio.startsWith(r'$')) {
    limpio = limpio.substring(1);
    if (limpio.isEmpty) {
      return null;
    }
  }

  final partes = limpio.split('.');
  if (partes.length > 2) {
    return null;
  }

  final parteEntera = partes[0];
  final parteDecimal = partes.length == 2 ? partes[1] : '';

  if (parteEntera.isEmpty && parteDecimal.isEmpty) {
    return null;
  }

  if (parteDecimal.length > 2 || !_soloDigitos.hasMatch(parteDecimal)) {
    return null;
  }

  if (parteEntera.isNotEmpty && !_enteroValido.hasMatch(parteEntera)) {
    return null;
  }

  final pesos = parteEntera.isEmpty
      ? 0
      : int.tryParse(parteEntera.replaceAll(',', ''));
  if (pesos == null) {
    return null;
  }

  final centavos = int.tryParse(parteDecimal.padRight(2, '0'));
  if (centavos == null) {
    return null;
  }

  return pesos * 100 + centavos;
}
