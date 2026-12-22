import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/main.dart';
import 'package:nova_ai/features/devices/nova_devices_page.dart';

void main() {
  testWidgets('NOVA AI opens with its home screen', (tester) async {
    await tester.pumpWidget(const NovaApp());
    expect(find.text('NOVA AI'), findsOneWidget);
    expect(find.text('NOVA'), findsOneWidget);
    expect(find.text('Operating Mode'), findsOneWidget);
  });

  testWidgets('Device Center displays offline handoff information', (tester) async {
    // Test the feature page directly to avoid coupling this check to responsive navigation.
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: NovaDevicesPage()),
    ));
    expect(find.text('Device Center'), findsOneWidget);
    expect(find.text('Offline handoff'), findsOneWidget);
    expect(find.textContaining('queue approved events while a device is offline'), findsOneWidget);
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
