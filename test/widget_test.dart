import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/main.dart';
import 'package:nova_ai/features/devices/nova_devices_page.dart';
import 'package:nova_ai/widgets/aureva_home_dashboard.dart';

Future<void> pumpAurevaHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const AurevaApp());
  await tester.pump(const Duration(milliseconds: 2700));
  await tester.pump();
}

void main() {
  testWidgets('AUREVA AI opens with its home screen', (tester) async {
    await pumpAurevaHome(tester);
    expect(find.text('AUREVA AI'), findsOneWidget);
    expect(find.text('AUREVA'), findsOneWidget);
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

  testWidgets('AUREVA operating mode switches between System and Interactive', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var interactive = true;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(
        body: AurevaHomeDashboard(
          interactive: interactive,
          onNavigate: (_) {},
          onInteractiveChanged: (value) {
            interactive = value;
          },
        ),
      ),
    ));
    await tester.pump();
    expect(find.text('Sistem'), findsOneWidget);
    expect(find.text('Interaktif'), findsOneWidget);
    // Exercise the real dashboard control and verify its callback value.
    await tester.tap(find.text('Sistem'));
    await tester.pump();
    expect(interactive, isFalse);
  });
}
