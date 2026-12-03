import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/database.dart';
import '../../domain/dinero.dart';
import '../../domain/pago_mensual.dart';
import '../comun/formato.dart';

class MiPlanPantalla extends ConsumerWidget {
  const MiPlanPantalla({super.key});

  Future<void> _agregarMontoFuente(
    BuildContext context,
    WidgetRef ref,
    FuenteIngreso fuente,
  ) async {
    final monto = await showDialog<int>(
      context: context,
      builder: (_) => _DialogoMontoFuente(nombre: fuente.nombre),
    );
    if (monto == null) return;
    await ref.read(repositorioProvider).actualizarMontoFuente(fuente.id, monto);
    refrescarDatos(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(miPlanProvider);
    final hoy = ref.watch(relojProvider)();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi plan'),
        actions: [
          IconButton(
            tooltip: 'Ajustes del plan',
            icon: const Icon(Icons.tune),
            onPressed: () => context.push('/plan/ajustes'),
          ),
        ],
      ),
      body: planAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (plan) {
          if (plan == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Define cuánto necesitas para vivir y lana arma tu plan',
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push('/plan/ajustes'),
                      child: const Text('Configurar'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (plan.deudas.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No tienes deudas', textAlign: TextAlign.center),
              ),
            );
          }

          final resultado = plan.comparacion.plan;
          final soloMinimos = plan.comparacion.soloMinimos;
          final meses = resultado.meses;
          final ambosAlcanzan = resultado.alcanza && soloMinimos.alcanza;
          final ahorroIntereses = plan.comparacion.interesesAhorrados;
          final ahorroMeses = plan.comparacion.mesesAhorrados;
          final primerMes = resultado.calendario.isNotEmpty
              ? resultado.calendario.first.pagos
              : const <String, int>{};

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meses != null
                            ? 'Libre de deudas en ${mesAnio(mesDelPlan(hoy, meses))}'
                            : 'Con ${formatearCentavos(plan.pagoMensual)} al mes no alcanzas a salir de deudas',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pago mensual para deudas: ${formatearCentavos(plan.pagoMensual)}',
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (resultado.alcanza &&
                          resultado.interesesTotales > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Pagarás ${formatearCentavos(resultado.interesesTotales)} de intereses',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      if (resultado.alcanza && !soloMinimos.alcanza) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Pagando solo mínimos nunca terminarías',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      if (ambosAlcanzan && ahorroIntereses > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Ahorras ${formatearCentavos(ahorroIntereses)} de intereses',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      if (ambosAlcanzan &&
                          ahorroMeses != null &&
                          ahorroMeses > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          ahorroMeses == 1
                              ? 'Terminas 1 mes antes que pagando solo mínimos'
                              : 'Terminas $ahorroMeses meses antes que pagando solo mínimos',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      if (plan.faltaFondo > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Primero juntas tu fondo de emergencia: faltan ${formatearCentavos(plan.faltaFondo)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              for (final fuente in plan.fuentesSinMonto) ...[
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    title: Text('${fuente.nombre} no tiene monto estimado'),
                    trailing: TextButton(
                      onPressed: () =>
                          _agregarMontoFuente(context, ref, fuente),
                      child: const Text('Agregar monto'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('Orden de pago', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              for (var i = 0; i < plan.deudas.length; i++) ...[
                Builder(
                  builder: (_) {
                    final deuda = plan.deudas[i];
                    final esteMes = primerMes[deuda.id] ?? 0;
                    final mesLiq = resultado.mesLiquidacion[deuda.id];
                    final subtitulo = mesLiq != null
                        ? 'Debes ${formatearCentavos(deuda.saldo)} · este mes ${formatearCentavos(esteMes)} · termina en ${mesAnio(mesDelPlan(hoy, mesLiq))}'
                        : 'Debes ${formatearCentavos(deuda.saldo)} · este mes ${formatearCentavos(esteMes)}';
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: Text('${i + 1}. ${deuda.nombre}'),
                      subtitle: Text(subtitulo),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/deudas/${deuda.id}'),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DialogoMontoFuente extends StatefulWidget {
  const _DialogoMontoFuente({required this.nombre});

  final String nombre;

  @override
  State<_DialogoMontoFuente> createState() => _DialogoMontoFuenteState();
}

class _DialogoMontoFuenteState extends State<_DialogoMontoFuente> {
  final _montoController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }

  void _guardar() {
    final centavos = parsearPesos(_montoController.text);
    if (centavos == null || centavos <= 0) {
      setState(() {
        _error = 'Monto inválido';
      });
      return;
    }
    Navigator.of(context).pop(centavos);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.nombre),
      content: TextField(
        key: const Key('montoEstimado'),
        controller: _montoController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Monto estimado',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
