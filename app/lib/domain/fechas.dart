DateTime soloFecha(DateTime d) {
  return DateTime(d.year, d.month, d.day);
}

int ultimoDiaDelMes(int anio, int mes) {
  return DateTime(anio, mes + 1, 0).day;
}

DateTime fechaDePago(int anio, int mes, int dia) {
  if (dia < 1 || dia > 31) {
    throw ArgumentError.value(dia, 'dia', 'debe estar entre 1 y 31');
  }
  final ultimo = ultimoDiaDelMes(anio, mes);
  final diaAjustado = dia > ultimo ? ultimo : dia;
  return DateTime(anio, mes, diaAjustado);
}

DateTime siguienteQuincena(DateTime desde) {
  final anio = desde.year;
  final mes = desde.month;
  final dia = desde.day;
  final ultimo = ultimoDiaDelMes(anio, mes);

  if (dia < 15) {
    return DateTime(anio, mes, 15);
  }
  if (dia < ultimo) {
    return DateTime(anio, mes, ultimo);
  }
  return DateTime(anio, mes + 1, 15);
}

DateTime siguienteMensual(DateTime desde, int dia) {
  if (dia < 1 || dia > 31) {
    throw ArgumentError.value(dia, 'dia', 'debe estar entre 1 y 31');
  }

  final base = soloFecha(desde);
  final enEsteMes = fechaDePago(base.year, base.month, dia);
  if (enEsteMes.isAfter(base)) {
    return enEsteMes;
  }

  final siguienteMes = base.month == 12 ? 1 : base.month + 1;
  final siguienteAnio = base.month == 12 ? base.year + 1 : base.year;
  return fechaDePago(siguienteAnio, siguienteMes, dia);
}

int diasEntre(DateTime desde, DateTime hasta) {
  final inicio = DateTime.utc(desde.year, desde.month, desde.day);
  final fin = DateTime.utc(hasta.year, hasta.month, hasta.day);
  return fin.difference(inicio).inDays;
}
