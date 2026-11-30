import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/tablas.dart';
import '../../domain/dinero.dart';

class TransferenciaPantalla extends ConsumerStatefulWidget {
  const TransferenciaPantalla({super.key});

  @override
  ConsumerState<TransferenciaPantalla> createState() =>
      _TransferenciaPantallaState();
}

class _TransferenciaPantallaState extends ConsumerState<TransferenciaPantalla> {
  final _montoController = TextEditingController();
  final _notaController = TextEditingController();

  String? _origenId;
  String? _destinoId;
  String? _errorMonto;
  String? _errorCuenta;
  bool _guardando = false;

  @override
  void dispose() {
    _montoController.dispose();
    _notaController.dispose();
    super.dispose();
  }

  Future<void> _guardar(String origenId, String destinoId) async {
    final centavos = parsearPesos(_montoController.text);
    final errorMonto = (centavos == null || centavos <= 0)
        ? 'Escribe un monto válido'
        : null;
    final errorCuenta = origenId == destinoId
        ? 'Elige cuentas distintas'
        : null;

    if (errorMonto != null || errorCuenta != null) {
      setState(() {
        _errorMonto = errorMonto;
        _errorCuenta = errorCuenta;
      });
      return;
    }

    setState(() {
      _errorMonto = null;
      _errorCuenta = null;
      _guardando = true;
    });

    try {
      final notaLimpia = _notaController.text.trim();
      await ref
          .read(repositorioProvider)
          .registrarTransferencia(
            monto: centavos!,
            origenId: origenId,
            destinoId: destinoId,
            fecha: ref.read(relojProvider)(),
            nota: notaLimpia.isEmpty ? null : notaLimpia,
          );
      refrescarDatos(ref);
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/movimientos');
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
    final cuentasAsync = ref.watch(cuentasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva transferencia')),
      body: cuentasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cuentas) {
          final elegibles = [
            for (final c in cuentas)
              if (c.tipo != TipoCuenta.tarjeta) c,
          ];
          if (elegibles.length < 2) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Necesitas dos cuentas (efectivo o débito) para transferir',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final origenActual = elegibles.firstWhere(
            (c) => c.id == _origenId,
            orElse: () => elegibles[0],
          );
          final destinoActual = elegibles.firstWhere(
            (c) => c.id == _destinoId,
            orElse: () => elegibles[1],
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                key: const Key('monto'),
                controller: _montoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Monto',
                  errorText: _errorMonto,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('origen'),
                initialValue: origenActual.id,
                decoration: const InputDecoration(labelText: 'Origen'),
                items: [
                  for (final cuenta in elegibles)
                    DropdownMenuItem(
                      value: cuenta.id,
                      child: Text(cuenta.nombre),
                    ),
                ],
                onChanged: _guardando
                    ? null
                    : (id) {
                        setState(() {
                          _origenId = id;
                        });
                      },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('destino'),
                initialValue: destinoActual.id,
                decoration: InputDecoration(
                  labelText: 'Destino',
                  errorText: _errorCuenta,
                ),
                items: [
                  for (final cuenta in elegibles)
                    DropdownMenuItem(
                      value: cuenta.id,
                      child: Text(cuenta.nombre),
                    ),
                ],
                onChanged: _guardando
                    ? null
                    : (id) {
                        setState(() {
                          _destinoId = id;
                        });
                      },
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('nota'),
                controller: _notaController,
                decoration: const InputDecoration(labelText: 'Nota (opcional)'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _guardando
                    ? null
                    : () => _guardar(origenActual.id, destinoActual.id),
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }
}
