import '../domain/plan_deudas.dart';
import '../domain/reparto.dart';
import 'database.dart';

enum TipoMovimiento { gasto, ingreso, transferencia }

class Movimiento {
  const Movimiento({
    required this.tipo,
    required this.id,
    required this.monto,
    required this.fecha,
    required this.titulo,
    required this.subtitulo,
  });

  final TipoMovimiento tipo;
  final String id;
  final int monto;
  final DateTime fecha;
  final String titulo;
  final String subtitulo;
}

class ResumenCuenta {
  const ResumenCuenta({
    required this.cuenta,
    required this.saldo,
    this.deudaId,
  });

  final Cuenta cuenta;
  final int saldo;
  final String? deudaId;
}

class ResumenCompromiso {
  const ResumenCompromiso({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.vencimiento,
    required this.pendiente,
    this.pagoMinimo = 0,
    this.apartado = 0,
  });

  final String id;
  final String nombre;
  final TipoCompromiso tipo;
  final DateTime vencimiento;
  final int pendiente;
  final int pagoMinimo;
  final int apartado;
}

class LineaReparto {
  const LineaReparto({
    required this.compromisoId,
    required this.nombre,
    required this.vencimiento,
    required this.monto,
    this.faltante = 0,
    this.extra = 0,
  });

  final String compromisoId;
  final String nombre;
  final DateTime vencimiento;
  final int monto;
  final int faltante;
  final int extra;
}

class PropuestaReparto {
  const PropuestaReparto({
    required this.lineas,
    required this.libre,
    this.fondo = 0,
  });

  final List<LineaReparto> lineas;
  final int libre;
  final int fondo;
}

class AjustesPlan {
  const AjustesPlan({
    this.estrategia = EstrategiaDeuda.avalancha,
    this.paraVivir = 0,
    this.metaFondo = 0,
    this.cuentaFondoId,
  });

  final EstrategiaDeuda estrategia;
  final int paraVivir;
  final int metaFondo;
  final String? cuentaFondoId;
}

class MiPlan {
  const MiPlan({
    required this.deudas,
    required this.pagoMensual,
    required this.comparacion,
    required this.fuentesSinMonto,
    required this.faltaFondo,
  });

  final List<DeudaPlan> deudas;
  final int pagoMensual;
  final ComparacionPlan comparacion;
  final List<FuenteIngreso> fuentesSinMonto;
  final int faltaFondo;
}
