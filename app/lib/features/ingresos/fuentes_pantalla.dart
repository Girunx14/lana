import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/database.dart';
import '../../domain/ingresos.dart';
import '../comun/confirmar.dart';
import '../comun/formato.dart';

class FuentesPantalla extends ConsumerWidget {
  const FuentesPantalla({super.key});

  String _subtitulo(FuenteIngreso f) {
    return switch (f.frecuencia) {
      FrecuenciaIngreso.quincenal => 'Quincenal (15 y último)',
      FrecuenciaIngreso.mensual => 'Mensual, día ${f.diaPago}',
      FrecuenciaIngreso.irregular =>
        f.proximaFecha == null
            ? 'Irregular'
            : 'Irregular, próximo ${fechaCorta(f.proximaFecha!)}',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fuentesAsync = ref.watch(fuentesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Fuentes de ingreso')),
      body: fuentesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (fuentes) {
          if (fuentes.isEmpty) {
            return const Center(child: Text('Agrega de dónde te llega dinero'));
          }

          return ListView.builder(
            itemCount: fuentes.length,
            itemBuilder: (context, index) {
              final f = fuentes[index];
              return ListTile(
                title: Text(f.nombre),
                subtitle: Text(_subtitulo(f)),
                trailing: IconButton(
                  tooltip: 'Borrar ${f.nombre}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await confirmarBorrado(context, f.nombre);
                    if (!ok) return;
                    await ref
                        .read(repositorioProvider)
                        .borrarFuenteIngreso(f.id);
                    refrescarDatos(ref);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-fuentes',
        tooltip: 'Agregar fuente',
        onPressed: () => context.push('/fuentes/nueva'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
