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
