import 'dart:math';

enum EstrategiaDeuda { avalancha, bolaDeNieve }

class DeudaPlan {
  const DeudaPlan({
    required this.id,
    required this.nombre,
    required this.saldo,
    required this.tasaAnualBp,
    required this.pagoMinimo,
    this.prioridad,
  });

  final String id;
  final String nombre;
  final int saldo;
  final int tasaAnualBp;
  final int pagoMinimo;
  final int? prioridad;
}

class MesPlan {
  const MesPlan({
    required this.numero,
    required this.pagos,
    required this.saldos,
    required this.intereses,
  });

  final int numero;
  final Map<String, int> pagos;
  final Map<String, int> saldos;
  final int intereses;
}

class ResultadoPlan {
  const ResultadoPlan({
    required this.calendario,
    required this.mesLiquidacion,
    required this.interesesTotales,
    required this.alcanza,
  });

  final List<MesPlan> calendario;
  final Map<String, int> mesLiquidacion;
  final int interesesTotales;
  final bool alcanza;

  int? get meses => alcanza ? calendario.length : null;
}

class ComparacionPlan {
  const ComparacionPlan({required this.plan, required this.soloMinimos});

  final ResultadoPlan plan;
  final ResultadoPlan soloMinimos;

  int get interesesAhorrados =>
      soloMinimos.interesesTotales - plan.interesesTotales;

  int? get mesesAhorrados {
    final mPlan = plan.meses;
    final mMin = soloMinimos.meses;
    if (mPlan == null || mMin == null) return null;
    return mMin - mPlan;
  }
}

int interesMensual(int saldo, int tasaAnualBp) {
  if (saldo <= 0 || tasaAnualBp <= 0) return 0;
  return (saldo * tasaAnualBp + 60000) ~/ 120000;
}

List<DeudaPlan> ordenarDeudas(
  List<DeudaPlan> deudas,
  EstrategiaDeuda estrategia,
) {
  final activas = <({DeudaPlan deuda, int indice})>[
    for (var i = 0; i < deudas.length; i++)
      if (deudas[i].saldo > 0) (deuda: deudas[i], indice: i),
  ];

  activas.sort((a, b) {
    final pa = a.deuda.prioridad;
    final pb = b.deuda.prioridad;
    if (pa != null && pb != null) {
      final cmpP = pa.compareTo(pb);
      if (cmpP != 0) return cmpP;
    } else if (pa != null) {
      return -1;
    } else if (pb != null) {
      return 1;
    }

    switch (estrategia) {
      case EstrategiaDeuda.avalancha:
        final cmpTasa = b.deuda.tasaAnualBp.compareTo(a.deuda.tasaAnualBp);
        if (cmpTasa != 0) return cmpTasa;
        final cmpSaldo = a.deuda.saldo.compareTo(b.deuda.saldo);
        if (cmpSaldo != 0) return cmpSaldo;
      case EstrategiaDeuda.bolaDeNieve:
        final cmpSaldo = a.deuda.saldo.compareTo(b.deuda.saldo);
        if (cmpSaldo != 0) return cmpSaldo;
        final cmpTasa = b.deuda.tasaAnualBp.compareTo(a.deuda.tasaAnualBp);
        if (cmpTasa != 0) return cmpTasa;
    }

    return a.indice.compareTo(b.indice);
  });

  return [for (final item in activas) item.deuda];
}

ResultadoPlan simularPlan({
  required List<DeudaPlan> deudas,
  required int pagoMensual,
  required EstrategiaDeuda estrategia,
  int maxMeses = 600,
}) {
  if (pagoMensual < 0) {
    throw ArgumentError.value(
      pagoMensual,
      'pagoMensual',
      'no puede ser negativo',
    );
  }

  final ordenadas = ordenarDeudas(deudas, estrategia);
  if (ordenadas.isEmpty) {
    return const ResultadoPlan(
      calendario: [],
      mesLiquidacion: {},
      interesesTotales: 0,
      alcanza: true,
    );
  }

  final saldos = <String, int>{for (final d in ordenadas) d.id: d.saldo};
  final calendario = <MesPlan>[];
  final mesLiquidacion = <String, int>{};
  var interesesTotales = 0;

  for (var mes = 1; mes <= maxMeses; mes++) {
    var interesesMes = 0;
    for (final d in ordenadas) {
      final s = saldos[d.id]!;
      if (s <= 0) continue;
      final interes = interesMensual(s, d.tasaAnualBp);
      saldos[d.id] = s + interes;
      interesesMes += interes;
    }
    interesesTotales += interesesMes;

    var disponible = pagoMensual;
    final pagosMes = <String, int>{};

    for (final d in ordenadas) {
      if (disponible <= 0) break;
      final s = saldos[d.id]!;
      if (s <= 0) continue;
      final pago = min(min(d.pagoMinimo, s), disponible);
      if (pago > 0) {
        saldos[d.id] = s - pago;
        disponible -= pago;
        pagosMes[d.id] = pago;
      }
    }

    for (final d in ordenadas) {
      if (disponible <= 0) break;
      final s = saldos[d.id]!;
      if (s <= 0) continue;
      final extra = min(s, disponible);
      if (extra > 0) {
        saldos[d.id] = s - extra;
        disponible -= extra;
        pagosMes[d.id] = (pagosMes[d.id] ?? 0) + extra;
      }
    }

    for (final d in ordenadas) {
      if (saldos[d.id] == 0 && !mesLiquidacion.containsKey(d.id)) {
        mesLiquidacion[d.id] = mes;
      }
    }

    calendario.add(
      MesPlan(
        numero: mes,
        pagos: Map.unmodifiable(pagosMes),
        saldos: Map.unmodifiable(Map<String, int>.from(saldos)),
        intereses: interesesMes,
      ),
    );

    if (saldos.values.every((s) => s == 0)) {
      break;
    }
  }

  return ResultadoPlan(
    calendario: calendario,
    mesLiquidacion: mesLiquidacion,
    interesesTotales: interesesTotales,
    alcanza: saldos.values.every((s) => s == 0),
  );
}

ResultadoPlan simularSoloMinimos({
  required List<DeudaPlan> deudas,
  int maxMeses = 600,
}) {
  final activas = [
    for (final d in deudas)
      if (d.saldo > 0) d,
  ];
  if (activas.isEmpty) {
    return const ResultadoPlan(
      calendario: [],
      mesLiquidacion: {},
      interesesTotales: 0,
      alcanza: true,
    );
  }

  final saldos = <String, int>{for (final d in activas) d.id: d.saldo};
  final calendario = <MesPlan>[];
  final mesLiquidacion = <String, int>{};
  var interesesTotales = 0;

  for (var mes = 1; mes <= maxMeses; mes++) {
    var interesesMes = 0;
    for (final d in activas) {
      final s = saldos[d.id]!;
      if (s <= 0) continue;
      final interes = interesMensual(s, d.tasaAnualBp);
      saldos[d.id] = s + interes;
      interesesMes += interes;
    }
    interesesTotales += interesesMes;

    final pagosMes = <String, int>{};
    for (final d in activas) {
      final s = saldos[d.id]!;
      if (s <= 0) continue;
      final pago = min(d.pagoMinimo, s);
      if (pago > 0) {
        saldos[d.id] = s - pago;
        pagosMes[d.id] = pago;
      }
    }

    for (final d in activas) {
      if (saldos[d.id] == 0 && !mesLiquidacion.containsKey(d.id)) {
        mesLiquidacion[d.id] = mes;
      }
    }

    calendario.add(
      MesPlan(
        numero: mes,
        pagos: Map.unmodifiable(pagosMes),
        saldos: Map.unmodifiable(Map<String, int>.from(saldos)),
        intereses: interesesMes,
      ),
    );

    if (saldos.values.every((s) => s == 0)) {
      break;
    }
  }

  return ResultadoPlan(
    calendario: calendario,
    mesLiquidacion: mesLiquidacion,
    interesesTotales: interesesTotales,
    alcanza: saldos.values.every((s) => s == 0),
  );
}

ComparacionPlan compararConMinimos({
  required List<DeudaPlan> deudas,
  required int pagoMensual,
  required EstrategiaDeuda estrategia,
  int maxMeses = 600,
}) {
  return ComparacionPlan(
    plan: simularPlan(
      deudas: deudas,
      pagoMensual: pagoMensual,
      estrategia: estrategia,
      maxMeses: maxMeses,
    ),
    soloMinimos: simularSoloMinimos(deudas: deudas, maxMeses: maxMeses),
  );
}
