import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

const _mint = Color(0xFF00D68F);
const _cyan = Color(0xFF00D9E8);
const _surface = Color(0xFF101B20);

/// Local-first focus tools. Timers run while this page is mounted; OS-level
/// background notifications are intentionally not claimed by this first slice.
class AurevaFocusPage extends StatefulWidget {
  const AurevaFocusPage({super.key});

  @override
  State<AurevaFocusPage> createState() => _AurevaFocusPageState();
}

class _AurevaFocusPageState extends State<AurevaFocusPage> {
  static const _focusPresets = [15, 25, 45, 60];
  int _focusMinutes = 25;
  static const _breakMinutes = 5;

  Duration get _focusLength => Duration(minutes: _focusMinutes);
  Timer? _focusTicker;
  Timer? _stopwatchTicker;
  Duration _remaining = const Duration(minutes: 25);
  Duration _elapsed = Duration.zero;
  bool _running = false;
  bool _stopwatchRunning = false;
  bool _breakMode = false;

  @override
  void dispose() {
    _focusTicker?.cancel();
    _stopwatchTicker?.cancel();
    super.dispose();
  }

  void _startFocus() {
    if (_running) return;
    setState(() => _running = true);
    _focusTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remaining <= Duration.zero) {
        _focusTicker?.cancel();
        setState(() => _running = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_breakMode
              ? 'Waktu istirahat selesai. Siap fokus lagi?'
              : 'Sesi fokus selesai. Saatnya istirahat.')),
        );
        return;
      }
      setState(() => _remaining -= const Duration(seconds: 1));
    });
  }

  void _pauseFocus() {
    _focusTicker?.cancel();
    setState(() => _running = false);
  }

  void _selectFocusLength(int minutes) {
    if (_running || _breakMode) return;
    setState(() {
      _focusMinutes = minutes;
      _remaining = Duration(minutes: minutes);
    });
  }

  void _resetFocus() {
    _focusTicker?.cancel();
    setState(() {
      _running = false;
      _breakMode = false;
      _remaining = _focusLength;
    });
  }

  void _startStopwatch() {
    if (_stopwatchRunning) return;
    setState(() => _stopwatchRunning = true);
    _stopwatchTicker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_stopwatchRunning) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  void _pauseStopwatch() => setState(() => _stopwatchRunning = false);

  void _resetStopwatch() => setState(() {
    _stopwatchRunning = false;
    _elapsed = Duration.zero;
  });

  String _clock(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    final seconds = value.inSeconds.remainder(60);
    return hours > 0
        ? '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}'
        : '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = (_breakMode ? _breakMinutes : _focusMinutes) * 60;
    final progress = 1 - (_remaining.inSeconds / totalSeconds);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('FOCUS CENTER',
                style: TextStyle(color: _cyan, letterSpacing: 2, fontSize: 10,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            const Text('Waktu & produktivitas',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _panel(
              child: Column(children: [
                Row(children: [
                  const Expanded(child: Text('Pomodoro',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                  Chip(
                    label: Text(_breakMode ? 'ISTIRAHAT' : 'FOKUS'),
                    backgroundColor: _mint.withOpacity(.12),
                    labelStyle: const TextStyle(color: _mint, fontSize: 10),
                  ),
                ]),
                const SizedBox(height: 18),
                SizedBox(
                  width: 190,
                  height: 190,
                  child: Stack(alignment: Alignment.center, children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress.clamp(0.0, 1.0).toDouble(),
                        strokeWidth: 8,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation(_mint),
                      ),
                    ),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_clock(_remaining),
                          style: const TextStyle(fontSize: 38,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()])),
                      Text('${_breakMode ? _breakMinutes : _focusMinutes} menit', style: const TextStyle(color: Colors.white54)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 16),
                if (!_breakMode)
                  Wrap(spacing: 7, runSpacing: 7, alignment: WrapAlignment.center,
                    children: _focusPresets.map((minutes) => ChoiceChip(
                      label: Text('$minutes m'),
                      selected: _focusMinutes == minutes,
                      onSelected: _running ? null : (_) => _selectFocusLength(minutes),
                      selectedColor: _mint.withOpacity(.2),
                    )).toList()),
                const SizedBox(height: 14),
                Wrap(spacing: 10, children: [
                  FilledButton.icon(
                    onPressed: _running ? _pauseFocus : _startFocus,
                    icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    label: Text(_running ? 'Jeda' : 'Mulai'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _resetFocus,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Reset'),
                  ),
                ]),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    _focusTicker?.cancel();
                    setState(() {
                      _running = false;
                      _breakMode = !_breakMode;
                      _remaining = Duration(minutes: _breakMode ? _breakMinutes : _focusMinutes);
                    });
                  },
                  child: Text(_breakMode ? 'Kembali ke fokus $_focusMinutes menit' : 'Ganti ke istirahat $_breakMinutes menit'),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            _panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Stopwatch',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Center(child: Text(_clock(_elapsed),
                    style: const TextStyle(fontSize: 34,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()]))),
                const SizedBox(height: 12),
                Center(child: Wrap(spacing: 10, children: [
                  FilledButton.icon(
                    onPressed: _stopwatchRunning ? _pauseStopwatch : _startStopwatch,
                    icon: Icon(_stopwatchRunning ? Icons.pause : Icons.play_arrow),
                    label: Text(_stopwatchRunning ? 'Jeda' : 'Mulai'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _resetStopwatch,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset'),
                  ),
                ])),
              ]),
            ),
            const SizedBox(height: 14),
            _panel(
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Status integrasi',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                _StatusLine(label: 'Timer Pomodoro & stopwatch', status: 'Aktif saat halaman terbuka'),
                _StatusLine(label: 'Notifikasi saat aplikasi ditutup', status: 'Belum terhubung'),
                _StatusLine(label: 'Notifikasi latar belakang & sinkronisasi', status: 'Belum terhubung'),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel({required Widget child}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _surface.withOpacity(.94),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: _mint.withOpacity(.18)),
    ),
    child: child,
  );
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.status});
  final String label;
  final String status;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      const Icon(Icons.circle, color: _mint, size: 7),
      const SizedBox(width: 9),
      Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
      Text(status, style: const TextStyle(color: Colors.white38, fontSize: 10)),
    ]),
  );
}
