import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nova_ai/services/aureva_game_learning.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('stores gameplay notes and video links locally', () async {
    final service = AurevaGameLearningService();
    await service.add(
      game: 'Example Game',
      source: GameLearningSource.gameplayNotes,
      content: 'Perhatikan cooldown sebelum menyerang.',
    );
    await service.add(
      game: 'Example Game',
      source: GameLearningSource.videoLink,
      content: 'https://www.youtube.com/watch?v=example',
    );

    final entries = await service.load();
    expect(entries, hasLength(2));
    expect(entries.first.source, GameLearningSource.videoLink);
    expect(entries.last.content, contains('cooldown'));
  });

  test('rejects invalid video URLs', () async {
    final service = AurevaGameLearningService();
    expect(
      () => service.add(
        game: 'Example Game',
        source: GameLearningSource.videoLink,
        content: 'not a URL',
      ),
      throwsArgumentError,
    );
  });

  test('coach prompt uses notes for the matching game', () async {
    final service = AurevaGameLearningService();
    await service.add(
      game: 'Example Game',
      source: GameLearningSource.gameplayNotes,
      content: 'Gunakan cover saat reload.',
    );
    final prompt = service.coachPrompt(
      game: 'Example Game',
      situation: 'Amunisi hampir habis.',
      knowledge: await service.load(),
    );
    expect(prompt, contains('Gunakan cover saat reload.'));
    expect(prompt, contains('Amunisi hampir habis.'));
    expect(prompt, contains('jangan mengarang bahwa kamu melihat layar'));
  });
}
