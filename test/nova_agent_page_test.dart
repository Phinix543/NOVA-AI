import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nova_ai/features/agent/nova_agent_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('agent tasks persist locally after the page is recreated',
      (tester) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SizedBox(height: 850, child: AurevaAgentPage()),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Siapkan rencana AUREVA');
    await tester.tap(find.byTooltip('Tambah tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Siapkan rencana AUREVA'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SizedBox(height: 850, child: AurevaAgentPage()),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Siapkan rencana AUREVA'), findsOneWidget);
  });

  testWidgets('agent task filters show only matching task states',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'nova_agent_tasks_v1':
          '[{"id":"a","title":"Tugas aktif","done":false,"priority":"high"},'
          '{"id":"b","title":"Tugas selesai","done":true,"priority":"low"}]',
    });
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SizedBox(height: 850, child: AurevaAgentPage()),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tugas aktif'), findsOneWidget);
    expect(find.text('Tugas selesai'), findsOneWidget);
    await tester.tap(find.text('Aktif'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas aktif'), findsOneWidget);
    expect(find.text('Tugas selesai'), findsNothing);
  });
}
