import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/main.dart';

void main() {
  testWidgets('NOVA AI opens with its home screen', (tester) async {
    await tester.pumpWidget(const NovaApp());
    expect(find.text('NOVA AI'), findsOneWidget);
    expect(find.text('NOVA'), findsOneWidget);
    expect(find.text('Operating Mode'), findsOneWidget);
  });

  testWidgets('NOVA mode can be switched', (tester) async {
    await tester.pumpWidget(const NovaApp());
    expect(find.text('Interactive Mode'), findsOneWidget);
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(find.text('System Mode'), findsOneWidget);
  });
}
