import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/modelos.dart';
import '../../data/tablas.dart';
import '../../domain/dinero.dart';
import '../comun/formato.dart';

class IngresoPantalla extends ConsumerStatefulWidget {
  const IngresoPantalla({super.key});

  @override
  ConsumerState<IngresoPantalla> createState() => _IngresoPantallaState();
}

class _IngresoPantallaState extends ConsumerState<IngresoPantalla> {
  final _montoController = TextEditingController();
  final _notaController = TextEditingController();
  final _lineaControllers = <String, TextEditingController>{};
  TextEditingController? _fondoController;

  String? _cuentaId;
  String? _fuenteId;
  String? _errorMonto;

  PropuestaReparto? _propuesta;
  int? _montoConfirmado;
  String? _cuentaConfirmada;
  DateTime? _fechaConfirmada;

  bool _cargando = false;
  bool _guardando = false;

  void _limpiarControladoresLinea() {
    for (final c in _lineaControllers.values) {
      c.dispose();
    }
    _lineaControllers.clear();
    _fondoController?.dispose();
    _fondoController = null;
  }

  @override
  void dispose() {
    _montoController.dispose();
    _notaController.dispose();
    _limpiarControladoresLinea();
    super.dispose();
  }

  Future<void> _verReparto(String cuentaId) async {
    final centavos = parsearPesos(_montoController.text);
    if (centavos == null || centavos <= 0) {
      setState(() {
        _errorMonto = 'Escribe un monto válido';
      });
      return;
    }

    setState(() {
      _errorMonto = null;
      _cargando = true;
    });

    try {
      final fecha = ref.read(relojProvider)();
      final propuesta = await ref
          .read(repositorioProvider)
          .proponerReparto(monto: centavos, fecha: fecha);
      if (!mounted) return;
      _limpiarControladoresLinea();
      for (final linea in propuesta.lineas) {
        _lineaControllers[linea.compromisoId] = TextEditingController(
          text: formatearCentavos(linea.monto),
        );
      }
      if (propuesta.fondo > 0) {
        _fondoController = TextEditingController(
          text: formatearCentavos(propuesta.fondo),
        );
      }
      setState(() {
        _propuesta = propuesta;
        _montoConfirmado = centavos;
        _cuentaConfirmada = cuentaId;
        _fechaConfirmada = fecha;
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  Future<void> _guardar(Map<String, int> asignaciones, {int fondo = 0}) async {
    setState(() {
      _guardando = true;
    });

    try {
      final notaLimpia = _notaController.text.trim();
      await ref
          .read(repositorioProvider)
          .guardarIngreso(
            monto: _montoConfirmado!,
            fecha: _fechaConfirmada!,
            cuentaId: _cuentaConfirmada!,
            fuenteId: _fuenteId,
            nota: notaLimpia.isEmpty ? null : notaLimpia,
            asignaciones: asignaciones,
            fondo: fondo,
          );
      refrescarDatos(ref);
      if (!mounted) return;
      context.go('/');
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
    final fuentesAsync = ref.watch(fuentesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar ingreso')),
      body: cuentasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cuentas) {
          final elegibles = [
            for (final c in cuentas)
              if (c.tipo != TipoCuenta.tarjeta) c,
          ];
          if (elegibles.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Primero agrega una cuenta de efectivo o débito',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (_propuesta == null) {
            final cuentaActual = elegibles.firstWhere(
              (c) => c.id == _cuentaId,
              orElse: () => elegibles.first,
            );
            final fuentes = fuentesAsync.asData?.value ?? const [];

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
                    isDense: true,
                    labelText: 'Monto',
                    errorText: _errorMonto,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const Key('cuenta'),
                  initialValue: cuentaActual.id,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Cuenta',
                  ),
                  items: [
                    for (final c in elegibles)
                      DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                  ],
                  onChanged: _cargando
                      ? null
                      : (id) {
                          setState(() {
                            _cuentaId = id;
                          });
                        },
                ),
                if (fuentes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    key: const Key('fuente'),
                    initialValue: _fuenteId,
                    decoration: const InputDecoration(
                      isDense: true,
                      labelText: 'Fuente',
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Sin fuente'),
                      ),
                      for (final f in fuentes)
                        DropdownMenuItem<String?>(
                          value: f.id,
                          child: Text(f.nombre),
                        ),
                    ],
                    onChanged: _cargando
                        ? null
                        : (id) {
                            setState(() {
                              _fuenteId = id;
                            });
                          },
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  key: const Key('nota'),
                  controller: _notaController,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Nota (opcional)',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _cargando
                      ? null
                      : () => _verReparto(cuentaActual.id),
                  child: const Text('Ver reparto'),
                ),
              ],
            );
          }

          final asignaciones = <String, int>{};
          final errores = <String, String?>{};
          var suma = 0;
          var hayInvalido = false;

          for (final linea in _propuesta!.lineas) {
            final texto = _lineaControllers[linea.compromisoId]!.text.trim();
            final valor = texto.isEmpty ? 0 : parsearPesos(texto);
            if (valor == null) {
              errores[linea.compromisoId] = 'Monto inválido';
              hayInvalido = true;
            } else {
              errores[linea.compromisoId] = null;
              asignaciones[linea.compromisoId] = valor;
              suma += valor;
            }
          }

          var fondoValor = 0;
          String? errorFondo;
          if (_propuesta!.fondo > 0) {
            final texto = _fondoController!.text.trim();
            final valor = texto.isEmpty ? 0 : parsearPesos(texto);
            if (valor == null) {
              errorFondo = 'Monto inválido';
              hayInvalido = true;
            } else {
              fondoValor = valor;
              suma += valor;
            }
          }

          final libreCalculado = _montoConfirmado! - suma;
          final sePaso = !hayInvalido && libreCalculado < 0;
          final libreMostrar = libreCalculado < 0 ? 0 : libreCalculado;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Ingreso: ${formatearCentavos(_montoConfirmado!)}',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (final linea in _propuesta!.lineas) ...[
                TextField(
                  key: Key('asignacion-${linea.compromisoId}'),
                  controller: _lineaControllers[linea.compromisoId],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText:
                        '${linea.nombre} · vence ${fechaCorta(linea.vencimiento)}',
                    helperText: linea.faltante > 0
                        ? 'Faltan ${formatearCentavos(linea.faltante)}'
                        : (linea.extra > 0
                              ? 'Incluye ${formatearCentavos(linea.extra)} de pago extra'
                              : null),
                    errorText: errores[linea.compromisoId],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (_propuesta!.fondo > 0) ...[
                TextField(
                  key: const Key('asignacion-fondo'),
                  controller: _fondoController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Fondo de emergencia',
                    errorText: errorFondo,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 4),
              Text('Libre', style: theme.textTheme.titleSmall),
              Text(
                formatearCentavos(libreMostrar),
                key: const Key('libreReparto'),
                style: theme.textTheme.headlineSmall,
              ),
              if (sePaso) ...[
                const SizedBox(height: 4),
                Text(
                  'Te pasaste del ingreso por ${formatearCentavos(-libreCalculado)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: (_guardando || hayInvalido || sePaso)
                    ? null
                    : () => _guardar(asignaciones, fondo: fondoValor),
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }
}
