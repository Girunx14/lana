import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/tablas.dart';
import '../../domain/dinero.dart';
import '../comun/confirmar.dart';

class CuentasPantalla extends ConsumerWidget {
  const CuentasPantalla({super.key});

  String _etiquetaTipo(TipoCuenta tipo) {
    return switch (tipo) {
      TipoCuenta.efectivo => 'Efectivo',
      TipoCuenta.debito => 'Débito',
      TipoCuenta.tarjeta => 'Tarjeta de crédito',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumenAsync = ref.watch(resumenCuentasProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuentas'),
        actions: [
          IconButton(
            tooltip: 'Fuentes de ingreso',
            icon: const Icon(Icons.payments_outlined),
            onPressed: () => context.push('/fuentes'),
          ),
          IconButton(
            tooltip: 'Categorías',
            icon: const Icon(Icons.category_outlined),
            onPressed: () => context.push('/categorias'),
          ),
        ],
      ),
      body: resumenAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cuentas) {
          if (cuentas.isEmpty) {
            return const Center(child: Text('Agrega tu primera cuenta'));
          }

          return ListView.builder(
            itemCount: cuentas.length,
            itemBuilder: (context, index) {
              final r = cuentas[index];
              final textoSaldo = r.cuenta.tipo == TipoCuenta.tarjeta
                  ? 'Debes ${formatearCentavos(r.saldo)}'
                  : formatearCentavos(r.saldo);
              return ListTile(
                title: Text(r.cuenta.nombre),
                subtitle: Text(_etiquetaTipo(r.cuenta.tipo)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(textoSaldo),
                    IconButton(
                      tooltip: 'Borrar ${r.cuenta.nombre}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final ok = await confirmarBorrado(
                          context,
                          r.cuenta.nombre,
                        );
                        if (!ok) return;
                        await ref
                            .read(repositorioProvider)
                            .borrarCuenta(r.cuenta.id);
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
        heroTag: 'fab-cuentas',
        tooltip: 'Agregar cuenta',
        onPressed: () => context.push('/cuentas/nueva'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
