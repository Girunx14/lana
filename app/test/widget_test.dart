import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lana/app.dart';

void main() {
  testWidgets('LanaApp arranca dentro de ProviderScope y muestra "lana"', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: LanaApp()));
    await tester.pumpAndSettle();

    expect(find.text('lana'), findsWidgets);
  });
}
