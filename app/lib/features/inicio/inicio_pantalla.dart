import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../domain/dinero.dart';

class InicioPantalla extends ConsumerWidget {
  const InicioPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numeroAsync = ref.watch(numeroPrincipalProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('lana')),
      body: numeroAsync.when(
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
                          color: esNegativo ? theme.colorScheme.error : null,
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
