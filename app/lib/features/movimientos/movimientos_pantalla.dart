import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/modelos.dart';
import '../../domain/dinero.dart';
import '../comun/confirmar.dart';
import '../comun/formato.dart';

class MovimientosPantalla extends ConsumerWidget {
  const MovimientosPantalla({super.key});

  String _montoConSigno(Movimiento m) {
    return switch (m.tipo) {
      TipoMovimiento.gasto => formatearCentavos(-m.monto),
      TipoMovimiento.ingreso => '+${formatearCentavos(m.monto)}',
      TipoMovimiento.transferencia => formatearCentavos(m.monto),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movimientosAsync = ref.watch(movimientosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos')),
      body: movimientosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (movimientos) {
          if (movimientos.isEmpty) {
            return const Center(child: Text('Sin movimientos'));
          }

          return ListView.builder(
            itemCount: movimientos.length,
            itemBuilder: (context, index) {
              final m = movimientos[index];
              return ListTile(
                onTap: m.tipo == TipoMovimiento.gasto
                    ? () => context.push('/gasto/${m.id}')
                    : null,
                title: Text(m.titulo),
                subtitle: Text('${m.subtitulo} · ${fechaCorta(m.fecha)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_montoConSigno(m)),
                    IconButton(
                      tooltip: 'Borrar',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmado = await confirmarBorrado(
                          context,
                          m.titulo,
                        );
                        if (!confirmado) return;
                        await ref
                            .read(repositorioProvider)
                            .borrarMovimiento(m.tipo, m.id);
                        refrescarDatos(ref);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-movimientos',
        tooltip: 'Nueva transferencia',
        onPressed: () => context.push('/transferencia'),
        child: const Icon(Icons.swap_horiz),
      ),
    );
  }
}
