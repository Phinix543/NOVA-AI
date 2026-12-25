import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nova_ai/core/memory/nova_memory_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('memory is persisted and can be read', () async {
    final preferences = await SharedPreferences.getInstance();
    final memory = AurevaMemoryService(preferences);

    final saved = await memory.remember('  Suka tema emerald  ');

    expect(saved.text, 'Suka tema emerald');
    expect(memory.getAll(), hasLength(1));
    expect(memory.getAll().single.id, saved.id);
  });

  test('a memory can be forgotten by id', () async {
    final preferences = await SharedPreferences.getInstance();
    final memory = AurevaMemoryService(preferences);
    final saved = await memory.remember('Preferensi karakter 2D');

    expect(await memory.forget(saved.id), isTrue);
    expect(memory.getAll(), isEmpty);
    expect(await memory.forget(saved.id), isFalse);
  });

  test('clear removes all saved memories', () async {
    final preferences = await SharedPreferences.getInstance();
    final memory = AurevaMemoryService(preferences);
    await memory.remember('Satu');
    await memory.remember('Dua');

    await memory.clear();

    expect(memory.getAll(), isEmpty);
  });

  test('blank memory is rejected', () async {
    final preferences = await SharedPreferences.getInstance();
    final memory = AurevaMemoryService(preferences);

    await expectLater(memory.remember('   '), throwsArgumentError);
  });
}
