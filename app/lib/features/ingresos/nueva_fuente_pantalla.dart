import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../domain/dinero.dart';
import '../../domain/ingresos.dart';
import '../comun/formato.dart';

class NuevaFuentePantalla extends ConsumerStatefulWidget {
  const NuevaFuentePantalla({super.key});

  @override
  ConsumerState<NuevaFuentePantalla> createState() =>
      _NuevaFuentePantallaState();
}

class _NuevaFuentePantallaState extends ConsumerState<NuevaFuentePantalla> {
  final _nombreController = TextEditingController();
  final _montoController = TextEditingController();
  final _diaController = TextEditingController();
  final _diasController = TextEditingController();

  FrecuenciaIngreso _frecuencia = FrecuenciaIngreso.quincenal;
  String? _errorNombre;
  String? _errorMonto;
  String? _errorDia;
  String? _errorDias;
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _montoController.dispose();
    _diaController.dispose();
    _diasController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    final errorNombre = nombre.isEmpty ? 'Escribe un nombre' : null;

    final montoTexto = _montoController.text.trim();
    final monto = montoTexto.isEmpty ? 0 : parsearPesos(montoTexto);
    final errorMonto = monto == null ? 'Monto inválido' : null;

    int? dia;
    String? errorDia;
    DateTime? proximaFecha;
    String? errorDias;

    if (_frecuencia == FrecuenciaIngreso.mensual) {
      dia = leerDia(_diaController.text);
      errorDia = dia == null ? 'Día inválido (1 a 31)' : null;
    } else if (_frecuencia == FrecuenciaIngreso.irregular) {
      final diasTexto = _diasController.text.trim();
      if (diasTexto.isNotEmpty) {
        final dias = int.tryParse(diasTexto);
        if (dias == null || dias <= 0) {
          errorDias = 'Escribe en cuántos días';
        } else {
          final hoy = ref.read(relojProvider)();
          proximaFecha = DateTime(hoy.year, hoy.month, hoy.day + dias);
        }
      }
    }

    if (errorNombre != null ||
        errorMonto != null ||
        errorDia != null ||
        errorDias != null) {
      setState(() {
        _errorNombre = errorNombre;
        _errorMonto = errorMonto;
        _errorDia = errorDia;
        _errorDias = errorDias;
      });
      return;
    }

    setState(() {
      _errorNombre = null;
      _errorMonto = null;
      _errorDia = null;
      _errorDias = null;
      _guardando = true;
    });

    try {
      await ref
          .read(repositorioProvider)
          .crearFuenteIngreso(
            nombre: nombre,
            frecuencia: _frecuencia,
            montoEstimado: monto!,
            diaPago: dia,
            proximaFecha: proximaFecha,
          );
      refrescarDatos(ref);
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/fuentes');
      }
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva fuente de ingreso')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('nombre'),
            controller: _nombreController,
            decoration: InputDecoration(
              isDense: true,
              labelText: 'Nombre',
              errorText: _errorNombre,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<FrecuenciaIngreso>(
            key: const Key('frecuencia'),
            initialValue: _frecuencia,
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Frecuencia',
            ),
            items: const [
              DropdownMenuItem(
                value: FrecuenciaIngreso.quincenal,
                child: Text('Quincenal'),
              ),
              DropdownMenuItem(
                value: FrecuenciaIngreso.mensual,
                child: Text('Mensual'),
              ),
              DropdownMenuItem(
                value: FrecuenciaIngreso.irregular,
                child: Text('Irregular'),
              ),
            ],
            onChanged: _guardando
                ? null
                : (nueva) {
                    if (nueva == null) return;
                    setState(() {
                      _frecuencia = nueva;
                    });
                  },
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('monto'),
            controller: _montoController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              isDense: true,
              labelText: 'Monto estimado (opcional)',
              errorText: _errorMonto,
            ),
          ),
          if (_frecuencia == FrecuenciaIngreso.mensual) ...[
            const SizedBox(height: 8),
            TextField(
              key: const Key('dia'),
              controller: _diaController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Día de pago (1 a 31)',
                errorText: _errorDia,
              ),
            ),
          ],
          if (_frecuencia == FrecuenciaIngreso.irregular) ...[
            const SizedBox(height: 8),
            TextField(
              key: const Key('dias'),
              controller: _diasController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                isDense: true,
                labelText: '¿En cuántos días? (opcional)',
                errorText: _errorDias,
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _guardando ? null : _guardar,
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
