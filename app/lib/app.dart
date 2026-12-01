import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/router.dart';
import 'core/tema.dart';

class LanaApp extends ConsumerWidget {
  const LanaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(recordatoriosProvider, (_, siguiente) {
      final lista = siguiente.asData?.value;
      if (lista != null) {
        ref.read(notificadorProvider).programar(lista);
      }
    });

    return MaterialApp.router(
      title: 'lana',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: temaClaro(),
      darkTheme: temaOscuro(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
