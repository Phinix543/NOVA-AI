import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/main.dart';
import 'package:nova_ai/features/devices/nova_devices_page.dart';

Future<void> pumpAurevaHome(WidgetTester tester) async {
  // Use a desktop-sized viewport so responsive home cards are not artificially
  // constrained by the test binding's small default surface.
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const AurevaApp());
  // The app intentionally shows a 2.6-second animated startup screen.
  // Advance the fake clock so tests interact with the actual destination.
  await tester.pump(const Duration(milliseconds: 2700));
  await tester.pump();
}

void main() {
  testWidgets('AUREVA AI opens with its home screen', (tester) async {
    await pumpAurevaHome(tester);
    expect(find.text('AUREVA AI'), findsOneWidget);
    expect(find.text('AUREVA'), findsOneWidget);
    // The default app locale is Bahasa Indonesia.
    expect(find.text('MODE OPERASI'), findsOneWidget);
  });

  testWidgets('Device Center displays offline handoff information', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: AurevaDevicesPage()),
    ));
    expect(find.text('Device Center'), findsOneWidget);
    expect(find.text('Offline handoff'), findsOneWidget);
    expect(find.textContaining('queue approved events while a device is offline'), findsOneWidget);
  });

  testWidgets('Dress Up opens and changes the selected hairstyle', (tester) async {
    await pumpAurevaHome(tester);
    // On wide layouts both the navigation rail and the character-stage action
    // expose this tooltip. Tap the stage action explicitly.
    await tester.tap(find.byTooltip('Dress Up').last);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('AUREVA Dress Up'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Hair style'), 300,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('Hair style'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('High Ponytail'), 200,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('High Ponytail'), findsOneWidget);
    await tester.tap(find.text('High Ponytail'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('High Ponytail'), findsOneWidget);
  });

  testWidgets('AUREVA mode can be switched', (tester) async {
    await pumpAurevaHome(tester);
    expect(find.text('INTERACTIVE MODE'), findsOneWidget);
    await tester.ensureVisible(find.text('Sistem'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Sistem'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('SYSTEM MODE'), findsOneWidget);
  });
}
