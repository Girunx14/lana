import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/tablas.dart';
import '../../domain/dinero.dart';
import '../../domain/fechas.dart';
import '../comun/formato.dart';

class GastoRapidoPantalla extends ConsumerStatefulWidget {
  const GastoRapidoPantalla({super.key, this.gastoId});

  final String? gastoId;

  @override
  ConsumerState<GastoRapidoPantalla> createState() =>
      _GastoRapidoPantallaState();
}

class _GastoRapidoPantallaState extends ConsumerState<GastoRapidoPantalla> {
  final _montoController = TextEditingController();
  final _notaController = TextEditingController();

  String? _cuentaId;
  String? _categoriaId;
  DateTime? _fecha;
  String? _errorMonto;
  bool _cargando = false;
  bool _noExiste = false;
  bool _guardando = false;

  bool get _esEdicion => widget.gastoId != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      _cargando = true;
      _cargarGasto(widget.gastoId!);
    }
  }

  Future<void> _cargarGasto(String id) async {
    final gasto = await ref.read(repositorioProvider).gastoPorId(id);
    if (!mounted) return;
    if (gasto == null) {
      setState(() {
        _cargando = false;
        _noExiste = true;
      });
      return;
    }
    _montoController.text = formatearCentavos(gasto.monto);
    _notaController.text = gasto.nota ?? '';
    setState(() {
      _cuentaId = gasto.cuentaId;
      _categoriaId = gasto.categoriaId;
      _fecha = gasto.fecha;
      _cargando = false;
    });
  }

  @override
  void dispose() {
    _montoController.dispose();
    _notaController.dispose();
    super.dispose();
  }

  Future<void> _elegirOtraFecha() async {
    final ahora = ref.read(relojProvider)();
    final hoyDia = soloFecha(ahora);
    final actualDia = soloFecha(_fecha ?? ahora);
    final elegida = await showDatePicker(
      context: context,
      initialDate: actualDia.isAfter(hoyDia) ? hoyDia : actualDia,
      firstDate: DateTime(2000),
      lastDate: hoyDia,
      confirmText: 'Aceptar',
      cancelText: 'Cancelar',
    );
    if (elegida == null || !mounted) return;
    final horaActual = ref.read(relojProvider)();
    setState(() {
      _fecha = DateTime(
        elegida.year,
        elegida.month,
        elegida.day,
        horaActual.hour,
        horaActual.minute,
        horaActual.second,
        horaActual.millisecond,
        horaActual.microsecond,
      );
    });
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
      final fecha = _fecha ?? ref.read(relojProvider)();
      final repo = ref.read(repositorioProvider);
      if (_esEdicion) {
        await repo.actualizarGasto(
          id: widget.gastoId!,
          monto: centavos,
          cuentaId: cuentaId,
          categoriaId: _categoriaId,
          fecha: fecha,
          nota: notaLimpia.isEmpty ? null : notaLimpia,
        );
      } else {
        await repo.registrarGasto(
          monto: centavos,
          cuentaId: cuentaId,
          categoriaId: _categoriaId,
          fecha: fecha,
          nota: notaLimpia.isEmpty ? null : notaLimpia,
        );
      }
      refrescarDatos(ref);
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

    final ahora = ref.read(relojProvider)();
    final hoyDia = soloFecha(ahora);
    final ayerDia = DateTime(hoyDia.year, hoyDia.month, hoyDia.day - 1);
    final diaActual = soloFecha(_fecha ?? ahora);
    final esHoy = diaActual == hoyDia;
    final esAyer = diaActual == ayerDia;
    final esOtra = !esHoy && !esAyer;

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar gasto' : 'Registrar gasto'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _noExiste
          ? const Center(child: Text('Este gasto ya no existe'))
          : cuentasAsync.when(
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
                      autofocus: !_esEdicion,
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        ChoiceChip(
                          key: const Key('fecha-hoy'),
                          label: const Text('Hoy'),
                          selected: esHoy,
                          onSelected: _guardando
                              ? null
                              : (_) {
                                  setState(() {
                                    _fecha = ref.read(relojProvider)();
                                  });
                                },
                        ),
                        ChoiceChip(
                          key: const Key('fecha-ayer'),
                          label: const Text('Ayer'),
                          selected: esAyer,
                          onSelected: _guardando
                              ? null
                              : (_) {
                                  final h = ref.read(relojProvider)();
                                  setState(() {
                                    _fecha = DateTime(
                                      h.year,
                                      h.month,
                                      h.day - 1,
                                      h.hour,
                                      h.minute,
                                      h.second,
                                      h.millisecond,
                                      h.microsecond,
                                    );
                                  });
                                },
                        ),
                        ChoiceChip(
                          key: const Key('fecha-otra'),
                          label: Text(
                            esOtra ? fechaCorta(diaActual) : 'Otra fecha',
                          ),
                          selected: esOtra,
                          onSelected: _guardando
                              ? null
                              : (_) => _elegirOtraFecha(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('nota'),
                      controller: _notaController,
                      decoration: const InputDecoration(
                        labelText: 'Nota (opcional)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _guardando
                          ? null
                          : () => _guardar(cuentaActual.id),
                      child: const Text('Guardar'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
