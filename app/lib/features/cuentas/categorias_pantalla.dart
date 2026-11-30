import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

class CategoriasPantalla extends ConsumerWidget {
  const CategoriasPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriasAsync = ref.watch(categoriasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      body: categoriasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (categorias) {
          return ListView.builder(
            itemCount: categorias.length,
            itemBuilder: (context, index) {
              final c = categorias[index];
              return ListTile(
                title: Text(c.nombre),
                trailing: c.nombre == 'Otros'
                    ? null
                    : IconButton(
                        tooltip: 'Borrar ${c.nombre}',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await ref
                              .read(repositorioProvider)
                              .borrarCategoria(c.id);
                          refrescarDatos(ref);
                        },
                      ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-categorias',
        tooltip: 'Agregar categoría',
        onPressed: () async {
          final nombre = await showDialog<String>(
            context: context,
            builder: (_) => const _DialogoNuevaCategoria(),
          );
          if (nombre == null || nombre.trim().isEmpty) return;
          await ref.read(repositorioProvider).crearCategoria(nombre);
          refrescarDatos(ref);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _DialogoNuevaCategoria extends StatefulWidget {
  const _DialogoNuevaCategoria();

  @override
  State<_DialogoNuevaCategoria> createState() => _DialogoNuevaCategoriaState();
}

class _DialogoNuevaCategoriaState extends State<_DialogoNuevaCategoria> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva categoría'),
      content: TextField(
        key: const Key('nombreCategoria'),
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nombre'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Agregar'),
        ),
      ],
    );
  }
}
