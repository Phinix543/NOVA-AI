import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _careGreen = Color(0xFF00D68F);
const _careCyan = Color(0xFF00D9E8);
const _carePanel = Color(0xFF101B20);

class AurevaCarePage extends StatefulWidget {
  const AurevaCarePage({super.key});

  @override
  State<AurevaCarePage> createState() => _AurevaCarePageState();
}

class _AurevaCarePageState extends State<AurevaCarePage> {
  static const _routineIds = ['water', 'eyes', 'stretch', 'tidy'];
  static const _routineLabels = {
    'water': ('Minum air', 'Ambil jeda untuk minum air.'),
    'eyes': ('Istirahatkan mata', 'Alihkan pandangan dari layar sejenak.'),
    'stretch': ('Peregangan ringan', 'Gerakkan badan setelah duduk lama.'),
    'tidy': ('Rapikan ruang', 'Bereskan area kerja atau belajar.'),
  };

  Set<String> _completed = {};
  bool _loading = true;
  Timer? _timer;
  int _remaining = 25 * 60;
  int _selectedMinutes = 25;
  bool _running = false;
  bool _breakMode = false;

  String get _todayKey {
    final now = DateTime.now();
    return 'nova_care_${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadToday() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_todayKey) ?? [];
      if (mounted) setState(() {
        _completed = saved.toSet().intersection(_routineIds.toSet());
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleRoutine(String id, bool checked) async {
    setState(() {
      if (checked) {
        _completed.add(id);
      } else {
        _completed.remove(id);
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_todayKey, _completed.toList());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perubahan belum berhasil disimpan.')),
        );
      }
    }
  }

  void _selectDuration(int minutes) {
    if (_running) return;
    setState(() {
      _selectedMinutes = minutes;
      _remaining = minutes * 60;
      _breakMode = false;
    });
  }

  void _startTimer() {
    if (_running) return;
    setState(() => _running = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remaining <= 1) {
        timer.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_breakMode
              ? 'Waktu istirahat selesai.'
              : 'Sesi fokus selesai. Saatnya istirahat.')),
        );
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = (_breakMode ? 5 : _selectedMinutes) * 60;
    });
  }

  void _startBreak() {
    _timer?.cancel();
    setState(() {
      _breakMode = true;
      _running = false;
      _remaining = 5 * 60;
    });
    _startTimer();
  }

  String get _timeText {
    final minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / _routineIds.length;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Row(children: [
          Icon(Icons.favorite_rounded, color: _careCyan),
          SizedBox(width: 10),
          Text('AUREVA Care', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        const Text('Jaga ritme aktivitas dan waktu istirahatmu.', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 18),
        _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('Rutinitas hari ini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
            Text('${_completed.length}/${_routineIds.length}', style: const TextStyle(color: _careGreen, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress, minHeight: 7,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation(_careGreen),
            ),
          ),
          const SizedBox(height: 8),
          if (_loading)
            const Center(child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: _careGreen),
            ))
          else
            ..._routineIds.map((id) {
              final item = _routineLabels[id]!;
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _completed.contains(id),
                activeColor: _careGreen,
                onChanged: (value) => _toggleRoutine(id, value ?? false),
                title: Text(item.$1),
                subtitle: Text(item.$2, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),
          const Text('Checklist tersimpan lokal dan otomatis dimulai ulang setiap hari.',
            style: TextStyle(color: Colors.white38, fontSize: 11)),
        ])),
        const SizedBox(height: 14),
        _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.timer_outlined, color: _careCyan),
            const SizedBox(width: 9),
            const Expanded(child: Text('Focus timer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
            Text(_breakMode ? 'BREAK' : 'FOCUS',
              style: const TextStyle(color: _careCyan, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 16),
          Center(child: Text(_timeText, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()]))),
          const SizedBox(height: 12),
          if (!_breakMode)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [15, 25, 45].map((minutes) => ChoiceChip(
                label: Text('$minutes menit'),
                selected: _selectedMinutes == minutes,
                onSelected: (_) => _selectDuration(minutes),
                selectedColor: _careGreen.withOpacity(.22),
              )).toList(),
            )
          else
            const Center(child: Text('Istirahat singkat 5 menit', style: TextStyle(color: Colors.white54))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: FilledButton.icon(
              onPressed: _running ? _pauseTimer : _startTimer,
              icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
              label: Text(_running ? 'Jeda' : 'Mulai'),
              style: FilledButton.styleFrom(backgroundColor: _careGreen, foregroundColor: Colors.black),
            )),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Reset timer',
              onPressed: _resetTimer,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ]),
          if (!_breakMode && !_running)
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                onPressed: _startBreak,
                icon: const Icon(Icons.self_improvement_rounded),
                label: const Text('Mulai istirahat 5 menit'),
              ),
            ),
          const Text('Timer berjalan selama halaman/aplikasi aktif. Belum mengirim notifikasi saat aplikasi ditutup.',
            style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.4)),
        ])),
      ],
    );
  }

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: _carePanel,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _careGreen.withOpacity(.17)),
    ),
    child: Material(
      color: Colors.transparent,
      child: child,
    ),
  );
}
