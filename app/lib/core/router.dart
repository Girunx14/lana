import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/asistente/asistente_pantalla.dart';
import '../features/compromisos/compromisos_pantalla.dart';
import '../features/compromisos/nuevo_compromiso_pantalla.dart';
import '../features/cuentas/categorias_pantalla.dart';
import '../features/cuentas/cuentas_pantalla.dart';
import '../features/cuentas/nueva_cuenta_pantalla.dart';
import '../features/gasto/gasto_rapido_pantalla.dart';
import '../features/ingresos/fuentes_pantalla.dart';
import '../features/ingresos/ingreso_pantalla.dart';
import '../features/ingresos/nueva_fuente_pantalla.dart';
import '../features/inicio/inicio_pantalla.dart';
import '../features/movimientos/movimientos_pantalla.dart';
import '../features/movimientos/transferencia_pantalla.dart';
import '../features/plan/ajustes_plan_pantalla.dart';
import '../features/plan/editar_deuda_pantalla.dart';
import '../features/plan/mi_plan_pantalla.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellPrincipal(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const InicioPantalla(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/movimientos',
                builder: (context, state) => const MovimientosPantalla(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/compromisos',
                builder: (context, state) => const CompromisosPantalla(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cuentas',
                builder: (context, state) => const CuentasPantalla(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/gasto',
        builder: (context, state) => const GastoRapidoPantalla(),
      ),
      GoRoute(
        path: '/gasto/:id',
        builder: (context, state) =>
            GastoRapidoPantalla(gastoId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/transferencia',
        builder: (context, state) => const TransferenciaPantalla(),
      ),
      GoRoute(
        path: '/cuentas/nueva',
        builder: (context, state) => const NuevaCuentaPantalla(),
      ),
      GoRoute(
        path: '/categorias',
        builder: (context, state) => const CategoriasPantalla(),
      ),
      GoRoute(
        path: '/compromisos/gasto-fijo',
        builder: (context, state) =>
            const NuevoCompromisoPantalla(esPrestamo: false),
      ),
      GoRoute(
        path: '/compromisos/prestamo',
        builder: (context, state) =>
            const NuevoCompromisoPantalla(esPrestamo: true),
      ),
      GoRoute(
        path: '/ingreso',
        builder: (context, state) => const IngresoPantalla(),
      ),
      GoRoute(
        path: '/fuentes',
        builder: (context, state) => const FuentesPantalla(),
      ),
      GoRoute(
        path: '/fuentes/nueva',
        builder: (context, state) => const NuevaFuentePantalla(),
      ),
      GoRoute(
        path: '/bienvenida',
        builder: (context, state) => const AsistentePantalla(),
      ),
      GoRoute(
        path: '/plan',
        builder: (context, state) => const MiPlanPantalla(),
      ),
      GoRoute(
        path: '/plan/ajustes',
        builder: (context, state) => const AjustesPlanPantalla(),
      ),
      GoRoute(
        path: '/deudas/:id',
        builder: (context, state) =>
            EditarDeudaPantalla(deudaId: state.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class ShellPrincipal extends StatelessWidget {
  const ShellPrincipal({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Movimientos',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Compromisos',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Cuentas',
          ),
        ],
      ),
    );
  }
}
