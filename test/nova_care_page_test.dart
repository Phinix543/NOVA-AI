import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nova_ai/features/care/nova_care_page.dart';

void main() {
  testWidgets('AUREVA Care shows routines and focus timer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.view.setPhysicalSize(const Size(900, 1000));
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: AurevaCarePage()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('AUREVA Care'), findsOneWidget);
    expect(find.text('Rutinitas hari ini'), findsOneWidget);
    expect(find.text('Minum air'), findsOneWidget);
    expect(find.text('Focus timer'), findsOneWidget);
    expect(find.text('25 menit'), findsOneWidget);
  });
}
