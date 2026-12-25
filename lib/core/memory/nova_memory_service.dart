import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// User-controlled local memory. Nothing is uploaded or synced by this service.
class AurevaMemoryEntry {
  const AurevaMemoryEntry({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  factory AurevaMemoryEntry.fromJson(Map<String, dynamic> json) {
    return AurevaMemoryEntry(
      id: json['id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    );
  }
}

class AurevaMemoryService {
  AurevaMemoryService(this._preferences);

  static const storageKey = 'nova.memory.entries.v1';
  final SharedPreferences _preferences;

  List<AurevaMemoryEntry> getAll() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => AurevaMemoryEntry.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList(growable: false);
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<AurevaMemoryEntry> remember(String text) async {
    final normalized = text.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(text, 'text', 'Memory cannot be empty.');
    }
    final entry = AurevaMemoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: normalized,
      createdAt: DateTime.now(),
    );
    final entries = [...getAll(), entry];
    await _save(entries);
    return entry;
  }

  Future<bool> forget(String id) async {
    final entries = getAll();
    final updated = entries.where((entry) => entry.id != id).toList();
    if (updated.length == entries.length) return false;
    await _save(updated);
    return true;
  }

  Future<void> clear() => _preferences.remove(storageKey);

  Future<void> _save(List<AurevaMemoryEntry> entries) async {
    await _preferences.setString(
      storageKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }
}
