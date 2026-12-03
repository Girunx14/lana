import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../domain/dinero.dart';
import '../comun/formato.dart';

class EditarDeudaPantalla extends ConsumerStatefulWidget {
  const EditarDeudaPantalla({super.key, required this.deudaId});

  final String deudaId;

  @override
  ConsumerState<EditarDeudaPantalla> createState() =>
      _EditarDeudaPantallaState();
}

class _EditarDeudaPantallaState extends ConsumerState<EditarDeudaPantalla> {
  final _nombreController = TextEditingController();
  final _saldoController = TextEditingController();
  final _pagoMinimoController = TextEditingController();
  final _tasaController = TextEditingController();
  final _diaLimiteController = TextEditingController();
  final _diaCorteController = TextEditingController();
  final _prioridadController = TextEditingController();

  bool _cargando = true;
  bool _noExiste = false;
  bool _esTarjeta = false;
  bool _guardando = false;

  String? _errorNombre;
  String? _errorSaldo;
  String? _errorPagoMinimo;
  String? _errorTasa;
  String? _errorDiaLimite;
  String? _errorDiaCorte;
  String? _errorPrioridad;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _saldoController.dispose();
    _pagoMinimoController.dispose();
    _tasaController.dispose();
    _diaLimiteController.dispose();
    _diaCorteController.dispose();
    _prioridadController.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final repo = ref.read(repositorioProvider);
    final deuda = await repo.deudaPorId(widget.deudaId);
    if (!mounted) return;
    if (deuda == null) {
      setState(() {
        _noExiste = true;
        _cargando = false;
      });
      return;
    }

    final saldo = await repo.saldoDeuda(deuda.id);
    if (!mounted) return;

    _nombreController.text = deuda.nombre;
    _saldoController.text = formatearCentavos(saldo);
    _pagoMinimoController.text = formatearCentavos(deuda.pagoMinimo);
    _tasaController.text = deuda.tasaAnualBp == 0
        ? ''
        : (deuda.tasaAnualBp / 100).toStringAsFixed(2);
    _diaLimiteController.text = '${deuda.diaLimite}';
    _diaCorteController.text = deuda.diaCorte == null
        ? ''
        : '${deuda.diaCorte}';
    _prioridadController.text = deuda.prioridad == null
        ? ''
        : '${deuda.prioridad}';

    setState(() {
      _esTarjeta = deuda.cuentaId != null;
      _cargando = false;
    });
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    final errorNombre = nombre.isEmpty ? 'Escribe un nombre' : null;

    final saldo = parsearPesos(_saldoController.text);
    final errorSaldo = saldo == null ? 'Monto inválido' : null;

    final pagoMinimo = parsearPesos(_pagoMinimoController.text);
    final errorPagoMinimo =
        (pagoMinimo == null || (!_esTarjeta && pagoMinimo == 0))
        ? 'Monto inválido'
        : null;

    final tasaTexto = _tasaController.text.trim();
    final tasaBp = tasaTexto.isEmpty ? 0 : parsearPesos(tasaTexto);
    final errorTasa = tasaBp == null ? 'Tasa inválida' : null;

    final diaLimite = leerDia(_diaLimiteController.text);
    final errorDiaLimite = diaLimite == null ? 'Día inválido (1 a 31)' : null;

    final corteTexto = _diaCorteController.text.trim();
    int? diaCorte;
    String? errorDiaCorte;
    if (corteTexto.isNotEmpty) {
      diaCorte = leerDia(corteTexto);
      errorDiaCorte = diaCorte == null ? 'Día inválido (1 a 31)' : null;
    }

    final prioTexto = _prioridadController.text.trim();
    int? prioridad;
    String? errorPrioridad;
    if (prioTexto.isNotEmpty) {
      final valor = int.tryParse(prioTexto);
      if (valor == null || valor < 1) {
        errorPrioridad = 'Prioridad inválida';
      } else {
        prioridad = valor;
      }
    }

    if (errorNombre != null ||
        errorSaldo != null ||
        errorPagoMinimo != null ||
        errorTasa != null ||
        errorDiaLimite != null ||
        errorDiaCorte != null ||
        errorPrioridad != null) {
      setState(() {
        _errorNombre = errorNombre;
        _errorSaldo = errorSaldo;
        _errorPagoMinimo = errorPagoMinimo;
        _errorTasa = errorTasa;
        _errorDiaLimite = errorDiaLimite;
        _errorDiaCorte = errorDiaCorte;
        _errorPrioridad = errorPrioridad;
      });
      return;
    }

    setState(() {
      _errorNombre = null;
      _errorSaldo = null;
      _errorPagoMinimo = null;
      _errorTasa = null;
      _errorDiaLimite = null;
      _errorDiaCorte = null;
      _errorPrioridad = null;
      _guardando = true;
    });

    try {
      await ref
          .read(repositorioProvider)
          .actualizarDeuda(
            id: widget.deudaId,
            nombre: nombre,
            saldoActual: saldo!,
            pagoMinimo: pagoMinimo!,
            tasaAnualBp: tasaBp!,
            diaLimite: diaLimite!,
            diaCorte: diaCorte,
            prioridad: prioridad,
          );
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
    return Scaffold(
      appBar: AppBar(title: const Text('Editar deuda')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _noExiste
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Esta deuda ya no existe'),
              ),
            )
          : ListView(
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
                const SizedBox(height: 8),
                TextField(
                  key: const Key('pagoMinimo'),
                  controller: _pagoMinimoController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: _esTarjeta ? 'Pago mínimo' : 'Pago mensual',
                    errorText: _errorPagoMinimo,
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
                  key: const Key('prioridad'),
                  controller: _prioridadController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Prioridad (opcional, 1 = la primera)',
                    errorText: _errorPrioridad,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _guardando ? null : _guardar,
                  child: const Text('Guardar'),
                ),
              ],
            ),
    );
  }
}
