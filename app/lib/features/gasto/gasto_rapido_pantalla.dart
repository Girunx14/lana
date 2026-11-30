import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/tablas.dart';
import '../../domain/dinero.dart';

class GastoRapidoPantalla extends ConsumerStatefulWidget {
  const GastoRapidoPantalla({super.key});

  @override
  ConsumerState<GastoRapidoPantalla> createState() =>
      _GastoRapidoPantallaState();
}

class _GastoRapidoPantallaState extends ConsumerState<GastoRapidoPantalla> {
  final _montoController = TextEditingController();
  final _notaController = TextEditingController();

  String? _cuentaId;
  String? _categoriaId;
  String? _errorMonto;
  bool _guardando = false;

  @override
  void dispose() {
    _montoController.dispose();
    _notaController.dispose();
    super.dispose();
  }

  Future<void> _guardar(String cuentaId) async {
    final centavos = parsearPesos(_montoController.text);
    if (centavos == null || centavos <= 0) {
      setState(() {
        _errorMonto = 'Escribe un monto válido';
      });
      return;
    }

    setState(() {
      _errorMonto = null;
      _guardando = true;
    });

    try {
      final notaLimpia = _notaController.text.trim();
      await ref
          .read(repositorioProvider)
          .registrarGasto(
            monto: centavos,
            cuentaId: cuentaId,
            categoriaId: _categoriaId,
            fecha: ref.read(relojProvider)(),
            nota: notaLimpia.isEmpty ? null : notaLimpia,
          );
      ref.invalidate(numeroPrincipalProvider);
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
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
    final categoriasAsync = ref.watch(categoriasProvider);
    final numero = ref.watch(numeroPrincipalProvider).asData?.value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar gasto')),
      body: cuentasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cuentas) {
          if (cuentas.isEmpty) {
            return const Center(child: Text('Primero agrega una cuenta'));
          }

          final cuentaActual = cuentas.firstWhere(
            (c) => c.id == _cuentaId,
            orElse: () => cuentas.first,
          );
          final mostrarAvisoDeuda =
              cuentaActual.tipo == TipoCuenta.tarjeta &&
              numero != null &&
              numero.libre <= 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                key: const Key('monto'),
                controller: _montoController,
                autofocus: true,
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
                key: const Key('cuenta'),
                initialValue: cuentaActual.id,
                decoration: const InputDecoration(labelText: 'Cuenta'),
                items: [
                  for (final cuenta in cuentas)
                    DropdownMenuItem(
                      value: cuenta.id,
                      child: Text(cuenta.nombre),
                    ),
                ],
                onChanged: _guardando
                    ? null
                    : (id) {
                        setState(() {
                          _cuentaId = id;
                        });
                      },
              ),
              if (mostrarAvisoDeuda) ...[
                const SizedBox(height: 8),
                Text(
                  'Ya no tienes libre: esto se va a deuda.',
                  key: const Key('avisoDeuda'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              categoriasAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (categorias) => Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final categoria in categorias)
                      ChoiceChip(
                        label: Text(categoria.nombre),
                        selected: _categoriaId == categoria.id,
                        onSelected: _guardando
                            ? null
                            : (seleccionada) {
                                setState(() {
                                  _categoriaId = seleccionada
                                      ? categoria.id
                                      : null;
                                });
                              },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('nota'),
                controller: _notaController,
                decoration: const InputDecoration(labelText: 'Nota (opcional)'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _guardando ? null : () => _guardar(cuentaActual.id),
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }
}
