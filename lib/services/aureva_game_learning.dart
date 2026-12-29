import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum GameLearningSource { gameplayNotes, videoLink }

class GameLearningEntry {
  const GameLearningEntry({
    required this.id,
    required this.game,
    required this.source,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String game;
  final GameLearningSource source;
  final String content;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'game': game,
        'source': source.name,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GameLearningEntry.fromJson(Map<String, dynamic> json) {
    final sourceName = json['source'] as String? ?? '';
    return GameLearningEntry(
      id: json['id'] as String? ?? '',
      game: json['game'] as String? ?? '',
      source: GameLearningSource.values.firstWhere(
        (item) => item.name == sourceName,
        orElse: () => GameLearningSource.gameplayNotes,
      ),
      content: json['content'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Local learning journal. It stores user-provided observations and video URLs;
/// it does not claim to watch videos or capture/control a live game.
class AurevaGameLearningService {
  static const storageKey = 'aureva_game_learning_v1';

  Future<List<GameLearningEntry>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final values = jsonDecode(raw) as List<dynamic>;
      return values
          .map((value) =>
              GameLearningEntry.fromJson(value as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  Future<void> add({
    required String game,
    required GameLearningSource source,
    required String content,
  }) async {
    final cleanGame = game.trim();
    final cleanContent = content.trim();
    if (cleanGame.isEmpty || cleanContent.isEmpty) {
      throw ArgumentError('Nama game dan materi belajar wajib diisi.');
    }
    if (source == GameLearningSource.videoLink) {
      final uri = Uri.tryParse(cleanContent);
      if (uri == null ||
          !uri.hasScheme ||
          !{'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
          uri.host.isEmpty) {
        throw ArgumentError('Masukkan tautan video http atau https yang valid.');
      }
    }

    final entries = await load();
    entries.insert(
      0,
      GameLearningEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        game: cleanGame,
        source: source,
        content: cleanContent,
        createdAt: DateTime.now(),
      ),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      storageKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }

  Future<void> delete(String id) async {
    final entries = await load();
    entries.removeWhere((entry) => entry.id == id);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      storageKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }

  String coachPrompt({
    required String game,
    required String situation,
    required List<GameLearningEntry> knowledge,
  }) {
    final relevant = knowledge
        .where((entry) => entry.game.toLowerCase() == game.trim().toLowerCase())
        .take(8)
        .map((entry) => '- ${entry.content}')
        .join('\n');
    return 'Bertindak sebagai pelatih game untuk $game. Berikan saran yang aman, '
        'ringkas, dan dapat diuji berdasarkan situasi yang dijelaskan. '
        'Pisahkan fakta dari dugaan dan jangan mengarang bahwa kamu melihat layar.\n'
        'Situasi: ${situation.trim()}\n'
        'Catatan belajar pengguna:\n${relevant.isEmpty ? '(Belum ada catatan)' : relevant}';
  }
}
