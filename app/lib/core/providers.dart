import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/repositorio.dart';
import '../domain/libre.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('databaseProvider debe sobrescribirse');
});

final repositorioProvider = Provider<LanaRepositorio>((ref) {
  return LanaRepositorio(ref.watch(databaseProvider));
});

final relojProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final numeroPrincipalProvider = FutureProvider<NumeroPrincipal?>((ref) {
  final repositorio = ref.watch(repositorioProvider);
  final reloj = ref.watch(relojProvider);
  return repositorio.numeroPrincipal(hoy: reloj());
});

final cuentasProvider = FutureProvider<List<Cuenta>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.cuentas)
        ..where((c) => c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
      .get();
});

final categoriasProvider = FutureProvider<List<Categoria>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.categorias)
        ..where((c) => c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.orden)]))
      .get();
});

final movimientosProvider = FutureProvider<List<Movimiento>>((ref) {
  return ref.watch(repositorioProvider).movimientos();
});

final resumenCuentasProvider = FutureProvider<List<ResumenCuenta>>((ref) {
  return ref.watch(repositorioProvider).resumenCuentas();
});

final compromisosProvider = FutureProvider<List<ResumenCompromiso>>((ref) {
  final repositorio = ref.watch(repositorioProvider);
  final reloj = ref.watch(relojProvider);
  return repositorio.resumenCompromisos(hoy: reloj());
});

void refrescarDatos(WidgetRef ref) {
  ref.invalidate(numeroPrincipalProvider);
  ref.invalidate(cuentasProvider);
  ref.invalidate(categoriasProvider);
  ref.invalidate(movimientosProvider);
  ref.invalidate(resumenCuentasProvider);
  ref.invalidate(compromisosProvider);
}
