import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../domain/dinero.dart';
import '../comun/formato.dart';

class NuevoCompromisoPantalla extends ConsumerStatefulWidget {
  const NuevoCompromisoPantalla({super.key, required this.esPrestamo});

  final bool esPrestamo;

  @override
  ConsumerState<NuevoCompromisoPantalla> createState() =>
      _NuevoCompromisoPantallaState();
}

class _NuevoCompromisoPantallaState
    extends ConsumerState<NuevoCompromisoPantalla> {
  final _nombreController = TextEditingController();
  final _saldoController = TextEditingController();
  final _montoController = TextEditingController();
  final _diaController = TextEditingController();
  final _tasaController = TextEditingController();

  String? _errorNombre;
  String? _errorSaldo;
  String? _errorMonto;
  String? _errorDia;
  String? _errorTasa;
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _saldoController.dispose();
    _montoController.dispose();
    _diaController.dispose();
    _tasaController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    final errorNombre = nombre.isEmpty ? 'Escribe un nombre' : null;

    final monto = parsearPesos(_montoController.text);
    final errorMonto = (monto == null || monto <= 0) ? 'Monto inválido' : null;

    final dia = leerDia(_diaController.text);
    final errorDia = dia == null ? 'Día inválido (1 a 31)' : null;

    int? saldo;
    String? errorSaldo;
    int? tasaBp = 0;
    String? errorTasa;

    if (widget.esPrestamo) {
      saldo = parsearPesos(_saldoController.text);
      errorSaldo = (saldo == null || saldo <= 0) ? 'Monto inválido' : null;

      final tasaTexto = _tasaController.text.trim();
      tasaBp = tasaTexto.isEmpty ? 0 : parsearPesos(tasaTexto);
      errorTasa = tasaBp == null ? 'Tasa inválida' : null;
    }

    if (errorNombre != null ||
        errorSaldo != null ||
        errorMonto != null ||
        errorDia != null ||
        errorTasa != null) {
      setState(() {
        _errorNombre = errorNombre;
        _errorSaldo = errorSaldo;
        _errorMonto = errorMonto;
        _errorDia = errorDia;
        _errorTasa = errorTasa;
      });
      return;
    }

    setState(() {
      _errorNombre = null;
      _errorSaldo = null;
      _errorMonto = null;
      _errorDia = null;
      _errorTasa = null;
      _guardando = true;
    });

    try {
      final repo = ref.read(repositorioProvider);
      if (widget.esPrestamo) {
        await repo.crearPrestamo(
          nombre: nombre,
          saldoActual: saldo!,
          pagoMensual: monto!,
          diaLimite: dia!,
          tasaAnualBp: tasaBp!,
        );
      } else {
        await repo.crearGastoFijo(nombre: nombre, monto: monto!, diaPago: dia!);
      }
      refrescarDatos(ref);
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/compromisos');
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
    final esPrestamo = widget.esPrestamo;

    return Scaffold(
      appBar: AppBar(
        title: Text(esPrestamo ? 'Nuevo préstamo' : 'Nuevo gasto fijo'),
      ),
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
          if (esPrestamo) ...[
            const SizedBox(height: 8),
            TextField(
              key: const Key('saldo'),
              controller: _saldoController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Lo que debes hoy',
                errorText: _errorSaldo,
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            key: const Key('monto'),
            controller: _montoController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              isDense: true,
              labelText: esPrestamo ? 'Pago mensual' : 'Monto',
              errorText: _errorMonto,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('dia'),
            controller: _diaController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              isDense: true,
              labelText: esPrestamo ? 'Día límite de pago' : 'Día de pago',
              errorText: _errorDia,
            ),
          ),
          if (esPrestamo) ...[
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
