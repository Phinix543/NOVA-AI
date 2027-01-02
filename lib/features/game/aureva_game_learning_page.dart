import 'package:flutter/material.dart';

import '../../services/aureva_game_learning.dart';

const _gameGreen = Color(0xFF00D68F);
const _gameCyan = Color(0xFF00D9E8);
const _gamePanel = Color(0xFF101B20);

class AurevaGameLearningPage extends StatefulWidget {
  const AurevaGameLearningPage({super.key});

  @override
  State<AurevaGameLearningPage> createState() => _AurevaGameLearningPageState();
}

class _AurevaGameLearningPageState extends State<AurevaGameLearningPage> {
  final _service = AurevaGameLearningService();
  final _game = TextEditingController();
  final _content = TextEditingController();
  final _situation = TextEditingController();
  List<GameLearningEntry> _entries = [];
  GameLearningSource _source = GameLearningSource.gameplayNotes;
  bool _loading = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _game.dispose();
    _content.dispose();
    _situation.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final entries = await _service.load();
    if (mounted) setState(() { _entries = entries; _loading = false; });
  }

  Future<void> _save() async {
    try {
      await _service.add(game: _game.text, source: _source, content: _content.text);
      _content.clear();
      await _reload();
      if (mounted) setState(() => _message = 'Materi belajar tersimpan di perangkat.');
    } catch (error) {
      if (mounted) setState(() => _message = error.toString().replaceFirst('Invalid argument(s): ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prompt = _service.coachPrompt(
      game: _game.text,
      situation: _situation.text,
      knowledge: _entries,
    );
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Row(children: [
          Icon(Icons.sports_esports_rounded, color: _gameCyan, size: 26),
          SizedBox(width: 10),
          Text('AUREVA Game Learning', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        const Text('Belajar dari gameplay dan referensi video, lalu susun strategi.',
            style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 16),
        _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('1. Tambahkan materi belajar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 12),
          TextField(controller: _game, onChanged: (_) => setState(() {}), decoration: _decoration('Nama game')),
          const SizedBox(height: 10),
          DropdownButtonFormField<GameLearningSource>(
            value: _source,
            decoration: _decoration('Sumber belajar'),
            items: const [
              DropdownMenuItem(value: GameLearningSource.gameplayNotes, child: Text('Gameplay saya / catatan pengamatan')),
              DropdownMenuItem(value: GameLearningSource.videoLink, child: Text('Tautan video tutorial / gameplay')),
            ],
            onChanged: (value) => setState(() => _source = value ?? GameLearningSource.gameplayNotes),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _content,
            minLines: 2,
            maxLines: 4,
            decoration: _decoration(_source == GameLearningSource.videoLink
                ? 'Tempel tautan video https://...'
                : 'Tuliskan langkah, situasi, atau strategi dari gameplay...'),
          ),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Simpan materi belajar'),
            style: FilledButton.styleFrom(backgroundColor: _gameGreen, foregroundColor: Colors.black),
          )),
          if (_message != null) Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_message!, style: const TextStyle(color: _gameCyan, fontSize: 12)),
          ),
        ])),
        const SizedBox(height: 12),
        _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('2. Game Coach', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 6),
          const Text('Siapkan konteks untuk meminta saran dari AI yang terhubung.',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 10),
          TextField(controller: _situation, onChanged: (_) => setState(() {}), minLines: 2, maxLines: 4,
              decoration: _decoration('Jelaskan situasi game yang sedang kamu hadapi...')),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _game.text.trim().isEmpty || _situation.text.trim().isEmpty
                ? null
                : () => _showPrompt(prompt),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Lihat instruksi Coach'),
          ),
        ])),
        const SizedBox(height: 12),
        _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('3. Materi tersimpan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
            Text('${_entries.length}', style: const TextStyle(color: _gameCyan)),
          ]),
          const SizedBox(height: 8),
          if (_loading) const Center(child: CircularProgressIndicator())
          else if (_entries.isEmpty) const Text('Belum ada materi belajar.', style: TextStyle(color: Colors.white54))
          else ..._entries.map((entry) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(entry.source == GameLearningSource.videoLink
                ? Icons.ondemand_video_rounded : Icons.sports_esports_rounded, color: _gameGreen),
            title: Text(entry.game),
            subtitle: Text(entry.content, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              tooltip: 'Hapus materi',
              icon: const Icon(Icons.delete_outline, color: Colors.white54),
              onPressed: () async { await _service.delete(entry.id); await _reload(); },
            ),
          )),
        ])),
        const SizedBox(height: 12),
        const Text('Batas versi ini: materi disimpan lokal. AUREVA belum otomatis menonton video, menangkap layar, atau mengendalikan game. Integrasi analisis video dan screen capture memerlukan modul izin serta pemrosesan tambahan.',
            style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.45)),
      ],
    );
  }

  Widget _panel({required Widget child}) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: _gamePanel, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _gameGreen.withOpacity(.2))),
    child: child,
  );

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.black26,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
  );

  void _showPrompt(String prompt) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Instruksi Game Coach'),
        content: SingleChildScrollView(child: SelectableText(prompt)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }
}
