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

  testWidgets('Device Center opens and exposes offline handoff information', (tester) async {
    await tester.pumpWidget(const NovaApp());
    await tester.tap(find.byTooltip('Devices'));
    await tester.pumpAndSettle();
    expect(find.text('Device Center'), findsOneWidget);
    // ListView(children: ...) builds its children eagerly, so no scroll gesture is needed.
    expect(find.text('Offline handoff'), findsOneWidget);
  });

  testWidgets('Dress Up opens and changes the selected hairstyle', (tester) async {
    await tester.pumpWidget(const NovaApp());
    await tester.tap(find.byTooltip('Dress Up'));
    await tester.pumpAndSettle();
    expect(find.text('NOVA Dress Up'), findsOneWidget);
    expect(find.text('Hair Style'), findsOneWidget);
    expect(find.text('High Ponytail'), findsOneWidget);
    await tester.tap(find.text('High Ponytail'));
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
