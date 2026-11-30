import 'package:flutter/material.dart';

class PantallaPendiente extends StatelessWidget {
  const PantallaPendiente({super.key, required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: const Center(child: Text('Próximamente')),
    );
  }
}
