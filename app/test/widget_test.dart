import 'package:flutter_test/flutter_test.dart';

import 'features/lana_de_prueba.dart';

void main() {
  testWidgets('LanaApp arranca dentro de ProviderScope y muestra "lana"', (
    tester,
  ) async {
    await abrirLana(tester, hoy: DateTime(2026, 12, 5));

    expect(find.text('lana'), findsWidgets);
  });
}
