import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../domain/dinero.dart';
import '../../domain/pago_mensual.dart';
import '../comun/formato.dart';

class InicioPantalla extends ConsumerWidget {
  const InicioPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuentasAsync = ref.watch(cuentasProvider);
    final numeroAsync = ref.watch(numeroPrincipalProvider);
    final miPlanAsync = ref.watch(miPlanProvider);
    final hoy = ref.watch(relojProvider)();
    final theme = Theme.of(context);
    final sinCuentas = cuentasAsync.asData?.value.isEmpty ?? false;
    final mesesPlan = miPlanAsync.asData?.value?.comparacion.plan.meses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('lana'),
        actions: [
          IconButton(
            tooltip: 'Registrar ingreso',
            icon: const Icon(Icons.savings_outlined),
            onPressed: () => context.push('/ingreso'),
          ),
        ],
      ),
      body: sinCuentas
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Bienvenido a lana',
                      style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Organiza tus ingresos, cubre tus compromisos y conoce cuánto puedes gastar al día.',
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => context.push('/bienvenida'),
                      child: const Text('Empezar'),
                    ),
                  ],
                ),
              ),
            )
          : numeroAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (numero) {
                if (numero == null) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Registra tu primer ingreso para ver cuánto puedes gastar.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final esNegativo = numero.libre < 0;
                final textoDias = numero.dias == 1
                    ? 'Queda 1 día'
                    : 'Quedan ${numero.dias} días';

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Libre hasta tu próximo ingreso',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              formatearCentavos(numero.libre),
                              key: const Key('libre'),
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: esNegativo
                                    ? theme.colorScheme.error
                                    : null,
                              ),
                            ),
                            if (esNegativo) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Te pasaste ${formatearCentavos(-numero.libre)}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Text(
                              'Puedes gastar al día',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatearCentavos(numero.alDia),
                              key: const Key('alDia'),
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              textoDias,
                              key: const Key('dias'),
                              style: theme.textTheme.bodyMedium,
                            ),
                            if (numero.esperandoIngreso) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Esperando tu ingreso',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (mesesPlan != null && mesesPlan > 0) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.route_outlined),
                          title: Text(
                            'Libre de deudas en ${mesAnio(mesDelPlan(hoy, mesesPlan))}',
                            key: const Key('libreDeDeudas'),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/plan'),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-inicio',
        tooltip: 'Registrar gasto',
        onPressed: () => context.push('/gasto'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
