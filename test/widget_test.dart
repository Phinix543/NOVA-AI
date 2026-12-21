import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/main.dart';

void main() {
  testWidgets('NOVA AI opens with its home screen', (tester) async {
    await tester.pumpWidget(const NovaApp());
    expect(find.text('NOVA AI'), findsOneWidget);
    expect(find.text('NOVA'), findsOneWidget);
    expect(find.text('Operating Mode'), findsOneWidget);
  });

  testWidgets('Device Center opens and shows offline handoff information', (tester) async {
    await tester.pumpWidget(const NovaApp());
    await tester.tap(find.byTooltip('Devices'));
    await tester.pumpAndSettle();
    expect(find.text('Device Center'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Offline handoff'), 300,
      scrollable: find.byType(Scrollable).first);
    expect(find.text('Offline handoff'), findsOneWidget);
  });

  testWidgets('Dress Up opens with hairstyle choices', (tester) async {
    await tester.pumpWidget(const NovaApp());
    await tester.tap(find.byTooltip('Dress Up'));
    await tester.pumpAndSettle();
    expect(find.text('NOVA Dress Up'), findsOneWidget);
    expect(find.text('Hair Style'), findsOneWidget);
    final hairChip = find.ancestor(
      of: find.text('High Ponytail'),
      matching: find.byType(ChoiceChip),
    ).first;
    await tester.scrollUntilVisible(hairChip, 250,
      scrollable: find.byType(Scrollable).first);
    await tester.tap(hairChip);
    await tester.pumpAndSettle();
    expect(find.text('High Ponytail • Gaming Streetwear'), findsOneWidget);
  });

  testWidgets('NOVA mode can be switched', (tester) async {
    await tester.pumpWidget(const NovaApp());
    expect(find.text('Interactive Mode'), findsOneWidget);
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(find.text('System Mode'), findsOneWidget);
  });
}
