import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/tablas.dart';
import '../../domain/dinero.dart';
import '../comun/formato.dart';

class NuevaCuentaPantalla extends ConsumerStatefulWidget {
  const NuevaCuentaPantalla({super.key});

  @override
  ConsumerState<NuevaCuentaPantalla> createState() =>
      _NuevaCuentaPantallaState();
}

class _NuevaCuentaPantallaState extends ConsumerState<NuevaCuentaPantalla> {
  final _nombreController = TextEditingController();
  final _saldoController = TextEditingController();
  final _pagoMinimoController = TextEditingController();
  final _diaLimiteController = TextEditingController();
  final _diaCorteController = TextEditingController();
  final _tasaController = TextEditingController();

  TipoCuenta _tipo = TipoCuenta.debito;
  String? _errorNombre;
  String? _errorSaldo;
  String? _errorPagoMinimo;
  String? _errorDiaLimite;
  String? _errorDiaCorte;
  String? _errorTasa;
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _saldoController.dispose();
    _pagoMinimoController.dispose();
    _diaLimiteController.dispose();
    _diaCorteController.dispose();
    _tasaController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    final errorNombre = nombre.isEmpty ? 'Escribe un nombre' : null;

    final saldoTexto = _saldoController.text.trim();
    final saldo = saldoTexto.isEmpty ? 0 : parsearPesos(saldoTexto);
    final errorSaldo = saldo == null ? 'Monto inválido' : null;

    int? pagoMinimo = 0;
    String? errorPagoMinimo;
    int? diaLimite;
    String? errorDiaLimite;
    int? diaCorte;
    String? errorDiaCorte;
    int? tasaBp = 0;
    String? errorTasa;

    if (_tipo == TipoCuenta.tarjeta) {
      final minTexto = _pagoMinimoController.text.trim();
      pagoMinimo = minTexto.isEmpty ? 0 : parsearPesos(minTexto);
      errorPagoMinimo = pagoMinimo == null ? 'Monto inválido' : null;

      diaLimite = leerDia(_diaLimiteController.text);
      errorDiaLimite = diaLimite == null ? 'Día inválido (1 a 31)' : null;

      final corteTexto = _diaCorteController.text.trim();
      if (corteTexto.isNotEmpty) {
        diaCorte = leerDia(corteTexto);
        errorDiaCorte = diaCorte == null ? 'Día inválido (1 a 31)' : null;
      }

      final tasaTexto = _tasaController.text.trim();
      tasaBp = tasaTexto.isEmpty ? 0 : parsearPesos(tasaTexto);
      errorTasa = tasaBp == null ? 'Tasa inválida' : null;
    }

    if (errorNombre != null ||
        errorSaldo != null ||
        errorPagoMinimo != null ||
        errorDiaLimite != null ||
        errorDiaCorte != null ||
        errorTasa != null) {
      setState(() {
        _errorNombre = errorNombre;
        _errorSaldo = errorSaldo;
        _errorPagoMinimo = errorPagoMinimo;
        _errorDiaLimite = errorDiaLimite;
        _errorDiaCorte = errorDiaCorte;
        _errorTasa = errorTasa;
      });
      return;
    }

    setState(() {
      _errorNombre = null;
      _errorSaldo = null;
      _errorPagoMinimo = null;
      _errorDiaLimite = null;
      _errorDiaCorte = null;
      _errorTasa = null;
      _guardando = true;
    });

    try {
      final repo = ref.read(repositorioProvider);
      if (_tipo == TipoCuenta.tarjeta) {
        await repo.crearTarjeta(
          nombre: nombre,
          saldoActual: saldo!,
          pagoMinimo: pagoMinimo!,
          diaLimite: diaLimite!,
          diaCorte: diaCorte,
          tasaAnualBp: tasaBp!,
        );
      } else {
        await repo.crearCuenta(
          nombre: nombre,
          tipo: _tipo,
          saldoInicial: saldo!,
        );
      }
      refrescarDatos(ref);
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/cuentas');
      }
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final esTarjeta = _tipo == TipoCuenta.tarjeta;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva cuenta')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('nombre'),
            controller: _nombreController,
            decoration: InputDecoration(
              isDense: true,
              labelText: 'Nombre',
              errorText: _errorNombre,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<TipoCuenta>(
            key: const Key('tipo'),
            initialValue: _tipo,
            decoration: const InputDecoration(isDense: true, labelText: 'Tipo'),
            items: const [
              DropdownMenuItem(
                value: TipoCuenta.efectivo,
                child: Text('Efectivo'),
              ),
              DropdownMenuItem(value: TipoCuenta.debito, child: Text('Débito')),
              DropdownMenuItem(
                value: TipoCuenta.tarjeta,
                child: Text('Tarjeta de crédito'),
              ),
            ],
            onChanged: _guardando
                ? null
                : (nuevo) {
                    if (nuevo == null) return;
                    setState(() {
                      _tipo = nuevo;
                    });
                  },
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('saldo'),
            controller: _saldoController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              isDense: true,
              labelText: esTarjeta ? 'Lo que debes hoy' : 'Saldo actual',
              errorText: _errorSaldo,
            ),
          ),
          if (esTarjeta) ...[
            const SizedBox(height: 8),
            TextField(
              key: const Key('pagoMinimo'),
              controller: _pagoMinimoController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Pago mínimo',
                errorText: _errorPagoMinimo,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('diaLimite'),
              controller: _diaLimiteController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Día límite de pago',
                errorText: _errorDiaLimite,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('diaCorte'),
              controller: _diaCorteController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Día de corte (opcional)',
                errorText: _errorDiaCorte,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('tasa'),
              controller: _tasaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Tasa anual % (opcional)',
                errorText: _errorTasa,
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _guardando ? null : _guardar,
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
