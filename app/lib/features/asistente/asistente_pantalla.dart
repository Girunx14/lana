import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/database.dart';
import '../../domain/ingresos.dart';
import '../comun/formato.dart';

class AsistentePantalla extends ConsumerStatefulWidget {
  const AsistentePantalla({super.key});

  @override
  ConsumerState<AsistentePantalla> createState() => _AsistentePantallaState();
}

class _AsistentePantallaState extends ConsumerState<AsistentePantalla> {
  static const _titulos = [
    'Tus cuentas',
    'Tus ingresos',
    'Tus compromisos',
    'Tu último ingreso',
  ];

  int _paso = 0;

  String _detalleFuente(FuenteIngreso f) {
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
  Widget build(BuildContext context) {
    final cuentasAsync = ref.watch(resumenCuentasProvider);
    final fuentesAsync = ref.watch(fuentesProvider);
    final compromisosAsync = ref.watch(compromisosProvider);

    final cuentas = cuentasAsync.asData?.value ?? const [];
    final tieneCuentaSinTarjeta = cuentas.any(
      (r) => r.cuenta.tipo != TipoCuenta.tarjeta,
    );

    Widget contenido;
    switch (_paso) {
      case 0:
        contenido = cuentasAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (lista) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Todavía no tienes cuentas.'),
                )
              else
                for (final r in lista) ListTile(title: Text(r.cuenta.nombre)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/cuentas/nueva'),
                child: const Text('Agregar cuenta'),
              ),
            ],
          ),
        );
      case 1:
        contenido = fuentesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (lista) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Sin fuentes: se supone un ingreso cada 15 días.',
                  ),
                )
              else
                for (final f in lista)
                  ListTile(title: Text('${f.nombre} · ${_detalleFuente(f)}')),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/fuentes/nueva'),
                child: const Text('Agregar fuente'),
              ),
            ],
          ),
        );
      case 2:
        contenido = compromisosAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (lista) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Sin compromisos.'),
                )
              else
                for (final c in lista) ListTile(title: Text(c.nombre)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/compromisos/gasto-fijo'),
                child: const Text('Agregar gasto fijo'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.push('/compromisos/prestamo'),
                child: const Text('Agregar préstamo'),
              ),
            ],
          ),
        );
      default:
        contenido = Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FilledButton(
              onPressed: () => context.push('/ingreso'),
              child: const Text('Registrar mi último ingreso'),
            ),
          ),
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Paso ${_paso + 1} de 4 · ${_titulos[_paso]}'),
      ),
      body: Column(
        children: [
          Expanded(child: contenido),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (_paso > 0)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _paso--;
                      });
                    },
                    child: const Text('Atrás'),
                  ),
                const Spacer(),
                if (_paso < 3)
                  FilledButton(
                    onPressed: (_paso == 0 && !tieneCuentaSinTarjeta)
                        ? null
                        : () {
                            setState(() {
                              _paso++;
                            });
                          },
                    child: const Text('Siguiente'),
                  )
                else
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Terminar'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
