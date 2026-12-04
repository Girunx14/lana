import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/database.dart';
import '../../data/modelos.dart';
import '../../domain/dinero.dart';
import '../../domain/reparto.dart';
import '../comun/confirmar.dart';
import '../comun/formato.dart';

class CompromisosPantalla extends ConsumerWidget {
  const CompromisosPantalla({super.key});

  String _subtitulo(ResumenCompromiso c) {
    final detalle = c.tipo == TipoCompromiso.tarjeta
        ? 'Debes ${formatearCentavos(c.pendiente)} · mínimo ${formatearCentavos(c.pagoMinimo)}'
        : (c.pendiente == 0 ? 'Pagado' : formatearCentavos(c.pendiente));
    final base = 'Vence ${fechaCorta(c.vencimiento)} · $detalle';
    if (c.apartado > 0) {
      return '$base · apartado ${formatearCentavos(c.apartado)}';
    }
    return base;
  }

  int _montoSugerido(ResumenCompromiso c) {
    switch (c.tipo) {
      case TipoCompromiso.gastoFijo:
        return c.pendiente;
      case TipoCompromiso.deuda:
        return c.pendiente > c.apartado ? c.pendiente : c.apartado;
      case TipoCompromiso.tarjeta:
        if (c.apartado <= 0) return c.pendiente;
        final minimo = c.pagoMinimo < c.pendiente ? c.pagoMinimo : c.pendiente;
        return c.apartado > minimo ? c.apartado : minimo;
    }
  }

  Future<void> _pagar(
    BuildContext context,
    WidgetRef ref,
    ResumenCompromiso c,
  ) async {
    final cuentas = await ref.read(cuentasProvider.future);
    final elegibles = [
      for (final cuenta in cuentas)
        if (cuenta.tipo != TipoCuenta.tarjeta) cuenta,
    ];
    if (!context.mounted) return;
    if (elegibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agrega una cuenta de efectivo o débito para pagar'),
        ),
      );
      return;
    }

    final resultado = await showDialog<({int monto, String cuentaId})>(
      context: context,
      builder: (_) => _DialogoPago(
        titulo: 'Pagar ${c.nombre}',
        montoInicial: formatearCentavos(_montoSugerido(c)),
        cuentas: elegibles,
      ),
    );
    if (resultado == null) return;

    final repo = ref.read(repositorioProvider);
    await repo.registrarGasto(
      monto: resultado.monto,
      cuentaId: resultado.cuentaId,
      fecha: ref.read(relojProvider)(),
      gastoFijoId: c.tipo == TipoCompromiso.gastoFijo ? c.id : null,
      deudaId: c.tipo != TipoCompromiso.gastoFijo ? c.id : null,
    );
    refrescarDatos(ref);

    if (c.tipo != TipoCompromiso.gastoFijo) {
      final saldo = await repo.saldoDeuda(c.id);
      if (saldo <= 0 && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text('¡Liquidaste ${c.nombre}!'),
            content: const Text('Ya no debes nada de esta deuda.'),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Listo'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _borrar(
    BuildContext context,
    WidgetRef ref,
    ResumenCompromiso c,
  ) async {
    final ok = await confirmarBorrado(context, c.nombre);
    if (!ok) return;
    final repo = ref.read(repositorioProvider);
    if (c.tipo == TipoCompromiso.gastoFijo) {
      await repo.borrarGastoFijo(c.id);
    } else {
      await repo.borrarDeuda(c.id);
    }
    refrescarDatos(ref);
  }

  Widget _renglon(BuildContext context, WidgetRef ref, ResumenCompromiso c) {
    return ListTile(
      title: Text(c.nombre),
      subtitle: Text(_subtitulo(c)),
      onTap: c.tipo != TipoCompromiso.gastoFijo
          ? () => context.push('/deudas/${c.id}')
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_montoSugerido(c) > 0)
            TextButton(
              onPressed: () => _pagar(context, ref, c),
              child: const Text('Pagar'),
            ),
          if (c.tipo != TipoCompromiso.tarjeta)
            IconButton(
              tooltip: 'Borrar ${c.nombre}',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _borrar(context, ref, c),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compromisosAsync = ref.watch(compromisosProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compromisos'),
        actions: [
          IconButton(
            tooltip: 'Mi plan',
            icon: const Icon(Icons.route_outlined),
            onPressed: () => context.push('/plan'),
          ),
          IconButton(
            tooltip: 'Agregar gasto fijo',
            icon: const Icon(Icons.repeat),
            onPressed: () => context.push('/compromisos/gasto-fijo'),
          ),
          IconButton(
            tooltip: 'Agregar préstamo',
            icon: const Icon(Icons.account_balance),
            onPressed: () => context.push('/compromisos/prestamo'),
          ),
        ],
      ),
      body: compromisosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (lista) {
          if (lista.isEmpty) {
            return const Center(child: Text('Sin compromisos'));
          }

          final gastosFijos = [
            for (final c in lista)
              if (c.tipo == TipoCompromiso.gastoFijo) c,
          ];
          final deudas = [
            for (final c in lista)
              if (c.tipo != TipoCompromiso.gastoFijo) c,
          ];

          return ListView(
            children: [
              if (gastosFijos.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    'Gastos fijos',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                for (final c in gastosFijos) _renglon(context, ref, c),
              ],
              if (deudas.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text('Deudas', style: theme.textTheme.titleMedium),
                ),
                for (final c in deudas) _renglon(context, ref, c),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DialogoPago extends StatefulWidget {
  const _DialogoPago({
    required this.titulo,
    required this.montoInicial,
    required this.cuentas,
  });

  final String titulo;
  final String montoInicial;
  final List<Cuenta> cuentas;

  @override
  State<_DialogoPago> createState() => _DialogoPagoState();
}

class _DialogoPagoState extends State<_DialogoPago> {
  late final TextEditingController _montoController;
  late String _cuentaId;
  String? _errorMonto;

  @override
  void initState() {
    super.initState();
    _montoController = TextEditingController(text: widget.montoInicial);
    _cuentaId = widget.cuentas.first.id;
  }

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }

  void _confirmar() {
    final centavos = parsearPesos(_montoController.text);
    if (centavos == null || centavos <= 0) {
      setState(() {
        _errorMonto = 'Escribe un monto válido';
      });
      return;
    }
    Navigator.of(context).pop((monto: centavos, cuentaId: _cuentaId));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('montoPago'),
            controller: _montoController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Monto',
              errorText: _errorMonto,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('cuentaPago'),
            initialValue: _cuentaId,
            decoration: const InputDecoration(labelText: 'Cuenta'),
            items: [
              for (final c in widget.cuentas)
                DropdownMenuItem(value: c.id, child: Text(c.nombre)),
            ],
            onChanged: (id) {
              if (id == null) return;
              setState(() {
                _cuentaId = id;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirmar, child: const Text('Pagar')),
      ],
    );
  }
}
