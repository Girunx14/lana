import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/database.dart';
import '../../data/modelos.dart';
import '../../domain/dinero.dart';
import '../../domain/plan_deudas.dart';

class AjustesPlanPantalla extends ConsumerStatefulWidget {
  const AjustesPlanPantalla({super.key});

  @override
  ConsumerState<AjustesPlanPantalla> createState() =>
      _AjustesPlanPantallaState();
}

class _AjustesPlanPantallaState extends ConsumerState<AjustesPlanPantalla> {
  final _paraVivirController = TextEditingController();
  final _metaFondoController = TextEditingController();

  EstrategiaDeuda _estrategia = EstrategiaDeuda.avalancha;
  String? _cuentaFondoId;
  List<Cuenta> _cuentas = const [];

  String? _errorParaVivir;
  String? _errorMetaFondo;
  String? _errorCuentaFondo;

  bool _cargando = true;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _paraVivirController.dispose();
    _metaFondoController.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final repo = ref.read(repositorioProvider);
    final ajustes = await repo.ajustesPlan();
    final todas = await ref.read(cuentasProvider.future);
    final elegibles = [
      for (final c in todas)
        if (c.tipo != TipoCuenta.tarjeta) c,
    ];
    final cuentaValida = elegibles.any((c) => c.id == ajustes.cuentaFondoId)
        ? ajustes.cuentaFondoId
        : null;

    if (!mounted) return;
    _paraVivirController.text = ajustes.paraVivir > 0
        ? formatearCentavos(ajustes.paraVivir)
        : '';
    _metaFondoController.text = ajustes.metaFondo > 0
        ? formatearCentavos(ajustes.metaFondo)
        : '';
    setState(() {
      _estrategia = ajustes.estrategia;
      _cuentaFondoId = cuentaValida;
      _cuentas = elegibles;
      _cargando = false;
    });
  }

  Future<void> _guardar() async {
    final paraVivirTexto = _paraVivirController.text.trim();
    final paraVivir = paraVivirTexto.isEmpty ? 0 : parsearPesos(paraVivirTexto);
    final errorParaVivir = paraVivir == null ? 'Monto inválido' : null;

    final metaTexto = _metaFondoController.text.trim();
    final metaFondo = metaTexto.isEmpty ? 0 : parsearPesos(metaTexto);
    final errorMetaFondo = metaFondo == null ? 'Monto inválido' : null;

    final errorCuentaFondo =
        (metaFondo != null && metaFondo > 0 && _cuentaFondoId == null)
        ? 'Elige la cuenta del fondo'
        : null;

    if (errorParaVivir != null ||
        errorMetaFondo != null ||
        errorCuentaFondo != null) {
      setState(() {
        _errorParaVivir = errorParaVivir;
        _errorMetaFondo = errorMetaFondo;
        _errorCuentaFondo = errorCuentaFondo;
      });
      return;
    }

    setState(() {
      _errorParaVivir = null;
      _errorMetaFondo = null;
      _errorCuentaFondo = null;
      _guardando = true;
    });

    try {
      await ref
          .read(repositorioProvider)
          .guardarAjustesPlan(
            AjustesPlan(
              estrategia: _estrategia,
              paraVivir: paraVivir!,
              metaFondo: metaFondo!,
              cuentaFondoId: _cuentaFondoId,
            ),
          );
      refrescarDatos(ref);
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/plan');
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes del plan')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  key: const Key('paraVivir'),
                  controller: _paraVivirController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Para vivir, por ingreso',
                    errorText: _errorParaVivir,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<EstrategiaDeuda>(
                  key: const Key('estrategia'),
                  initialValue: _estrategia,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Estrategia',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: EstrategiaDeuda.avalancha,
                      child: Text('Avalancha'),
                    ),
                    DropdownMenuItem(
                      value: EstrategiaDeuda.bolaDeNieve,
                      child: Text('Bola de nieve'),
                    ),
                  ],
                  onChanged: _guardando
                      ? null
                      : (valor) {
                          if (valor == null) return;
                          setState(() {
                            _estrategia = valor;
                          });
                        },
                ),
                const SizedBox(height: 6),
                Text(
                  'Avalancha: ataca primero la tasa más alta.',
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  'Bola de nieve: ataca primero el saldo más chico.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('metaFondo'),
                  controller: _metaFondoController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Meta del fondo de emergencia',
                    errorText: _errorMetaFondo,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  key: const Key('cuentaFondo'),
                  initialValue: _cuentaFondoId,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Cuenta del fondo',
                    errorText: _errorCuentaFondo,
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Sin cuenta'),
                    ),
                    for (final c in _cuentas)
                      DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(c.nombre),
                      ),
                  ],
                  onChanged: _guardando
                      ? null
                      : (valor) {
                          setState(() {
                            _cuentaFondoId = valor;
                          });
                        },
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
