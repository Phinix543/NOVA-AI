import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/memory/nova_memory_service.dart';

const Color _memoryGreen = Color(0xFF00D68F);
const Color _memoryCyan = Color(0xFF00D9E8);
const Color _memoryPanel = Color(0xFF101B20);

class AurevaMemoryPage extends StatefulWidget {
  const AurevaMemoryPage({super.key});

  @override
  State<AurevaMemoryPage> createState() => _AurevaMemoryPageState();
}

class _AurevaMemoryPageState extends State<AurevaMemoryPage> {
  final TextEditingController _controller = TextEditingController();
  AurevaMemoryService? _service;
  List<AurevaMemoryEntry> _entries = const [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final service = AurevaMemoryService(preferences);
      if (!mounted) return;
      setState(() {
        _service = service;
        _entries = service.getAll().reversed.toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _loading = false;
        _error = 'Penyimpanan memori tidak dapat dibuka.';
      });
    }
  }

  Future<void> _addMemory() async {
    final text = _controller.text.trim();
    final service = _service;
    if (text.isEmpty || service == null || _saving) return;
    setState(() { _saving = true; _error = null; });
    try {
      await service.remember(text);
      if (!mounted) return;
      _controller.clear();
      setState(() => _entries = service.getAll().reversed.toList());
    } catch (_) {
      if (mounted) setState(() => _error = 'Memori gagal disimpan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteMemory(AurevaMemoryEntry entry) async {
    final service = _service;
    if (service == null) return;
    try {
      await service.forget(entry.id);
      if (mounted) setState(() => _entries = service.getAll().reversed.toList());
    } catch (_) {
      if (mounted) setState(() => _error = 'Memori gagal dihapus.');
    }
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua memori?'),
        content: const Text('Tindakan ini menghapus seluruh memori lokal AUREVA di perangkat ini.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );
    if (confirmed != true || _service == null) return;
    try {
      await _service!.clear();
      if (mounted) setState(() { _entries = const []; _error = null; });
    } catch (_) {
      if (mounted) setState(() => _error = 'Semua memori gagal dihapus.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.psychology_alt_rounded, color: _memoryCyan),
          SizedBox(width: 10),
          Text('AUREVA Memory', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        const Text('Kendalikan informasi yang disimpan AUREVA di perangkat ini.',
          style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _memoryPanel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _memoryGreen.withOpacity(.2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Tambah memori', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 9),
            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addMemory(),
              decoration: InputDecoration(
                hintText: 'Contoh: Saya suka antarmuka gelap dan aksen cyan.',
                filled: true,
                fillColor: Colors.black26,
                contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _saving ? null : _addMemory,
                icon: _saving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.add),
                label: const Text('Simpan memori'),
                style: FilledButton.styleFrom(backgroundColor: _memoryGreen, foregroundColor: Colors.black),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Text('Memori tersimpan (${_entries.length})',
            style: const TextStyle(fontWeight: FontWeight.w700))),
          if (_entries.isNotEmpty)
            TextButton.icon(
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_sweep_outlined, size: 18),
              label: const Text('Hapus semua'),
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            ),
        ]),
        if (_error != null)
          Padding(padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error!, style: const TextStyle(color: Colors.orangeAccent, fontSize: 12))),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: _memoryGreen))
              : _entries.isEmpty
                  ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.inventory_2_outlined, size: 46, color: Colors.white30),
                      SizedBox(height: 10),
                      Text('Belum ada memori tersimpan', style: TextStyle(color: Colors.white70)),
                      SizedBox(height: 4),
                      Text('Memori dapat dilihat dan dihapus kapan saja.',
                        style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ]))
                  : ListView.separated(
                      itemCount: _entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final entry = _entries[index];
                        return Container(
                          padding: const EdgeInsets.fromLTRB(14, 11, 6, 11),
                          decoration: BoxDecoration(
                            color: _memoryPanel,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _memoryCyan.withOpacity(.13)),
                          ),
                          child: Row(children: [
                            const Icon(Icons.bookmark_outline, color: _memoryCyan, size: 19),
                            const SizedBox(width: 10),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(entry.text, style: const TextStyle(height: 1.35)),
                              const SizedBox(height: 4),
                              Text(entry.createdAt.toLocal().toString().substring(0, 16),
                                style: const TextStyle(color: Colors.white38, fontSize: 10)),
                            ])),
                            IconButton(
                              tooltip: 'Hapus memori',
                              onPressed: () => _deleteMemory(entry),
                              icon: const Icon(Icons.delete_outline, color: Colors.white54),
                            ),
                          ]),
                        );
                      },
                    ),
        ),
        const Text('Disimpan lokal di perangkat ini. Saat ini memori belum otomatis dimasukkan ke konteks AI.',
          style: TextStyle(color: Colors.white38, fontSize: 11)),
      ]),
    );
  }
}
