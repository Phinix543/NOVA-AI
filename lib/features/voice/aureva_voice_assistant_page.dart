import 'dart:math' as math;
import 'package:flutter/material.dart';

const _bg = Color(0xFF020806), _panel = Color(0xE6091712);
const _green = Color(0xFF00D98B), _mint = Color(0xFF9BFFE0), _white = Color(0xFFF1FFF8);

class AurevaVoiceAssistantPage extends StatefulWidget {
  const AurevaVoiceAssistantPage({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;
  @override
  State<AurevaVoiceAssistantPage> createState() => _AurevaVoiceAssistantPageState();
}

class _AurevaVoiceAssistantPageState extends State<AurevaVoiceAssistantPage> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  bool _preview = false, _output = true, _handsFree = false;
  int _style = 0;
  double _volume = .8, _speed = 1;
  final _styles = const ['Cozy', 'Playful', 'Stray', 'Energetic', 'Motivational', 'Bonus'];
  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final wide = c.maxWidth >= 980, compact = c.maxWidth < 650;
    return Container(color: _bg, child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _VoiceGridPainter())),
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -.12), radius: 1, colors: [_green.withOpacity(.11), Colors.transparent, _bg])))),
      Column(children: [
        _header(compact),
        Expanded(child: wide
          ? Row(children: [_sideRail(), Expanded(child: _center()), SizedBox(width: 250, child: SingleChildScrollView(child: _controls()))])
          : compact
            ? SingleChildScrollView(padding: const EdgeInsets.all(10), child: Column(children: [SizedBox(height: 350, child: _center()), const SizedBox(height: 10), _controls()]))
            : Row(children: [SizedBox(width: 57, child: _sideRail(compact: true)), Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(9), child: Column(children: [SizedBox(height: 380, child: _center()), const SizedBox(height: 10), _controls()])))])
        ),
        _commandBar(compact),
        _dock(compact),
      ]),
    ]));
  });

  Widget _header(bool compact) => Container(height: compact ? 56 : 68, padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 16),
    decoration: BoxDecoration(color: Colors.black.withOpacity(.8), border: Border(bottom: BorderSide(color: _green.withOpacity(.6)))),
    child: Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _mint), color: Colors.white.withOpacity(.05)), child: const Icon(Icons.person, color: _white)),
      if (!compact) ...[const SizedBox(width: 9), const Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('User', style: TextStyle(color: _white, fontWeight: FontWeight.w800, fontSize: 12)), Text('AUREVA User', style: TextStyle(color: Colors.white60, fontSize: 9)), Text('● Online', style: TextStyle(color: _green, fontSize: 8))]), const SizedBox(width: 16), Text(TimeOfDay.now().format(context), style: const TextStyle(color: _white, fontWeight: FontWeight.w700))],
      const Spacer(),
      Flexible(child: Container(constraints: const BoxConstraints(maxWidth: 380), height: 38, padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: _green.withOpacity(.8))),
        child: Row(children: [const Icon(Icons.graphic_eq, color: _mint, size: 20), const SizedBox(width: 9), Expanded(child: Text(_preview ? 'Listening preview…' : 'How can I help you today?', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _white, fontSize: 10))), const Icon(Icons.chevron_right, color: _mint)]))),
      const Spacer(),
      IconButton(onPressed: () => setState(() => _output = !_output), icon: Icon(_output ? Icons.volume_up : Icons.volume_off, color: _mint)),
      IconButton(onPressed: () => widget.onNavigate(5), icon: const Icon(Icons.settings, color: _mint)),
    ]));

  Widget _sideRail({bool compact = false}) {
    final items = [(Icons.home, 'Home', 0), (Icons.chat_bubble_outline, 'Chat', 2), (Icons.mic, 'Voice', 11), (Icons.checkroom, 'Dress Up', 6), (Icons.favorite_border, 'Care', 8), (Icons.sports_esports, 'Game Assistant', 10), (Icons.play_circle_outline, 'Live', 3), (Icons.settings_outlined, 'Settings', 5)];
    return Container(width: compact ? 57 : 170, margin: const EdgeInsets.fromLTRB(9, 11, 7, 9), padding: const EdgeInsets.all(6), decoration: _decoration(),
      child: Column(children: [...items.map((e) => Padding(padding: const EdgeInsets.only(bottom: 5), child: InkWell(onTap: () => widget.onNavigate(e.$3), borderRadius: BorderRadius.circular(10),
        child: Container(height: 41, padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 8), decoration: BoxDecoration(color: e.$3 == 11 ? _green.withOpacity(.15) : Colors.transparent, borderRadius: BorderRadius.circular(10), border: Border.all(color: e.$3 == 11 ? _green : Colors.transparent)),
          child: Row(mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start, children: [Icon(e.$1, color: e.$3 == 11 ? _mint : Colors.white70, size: 18), if (!compact) ...[const SizedBox(width: 8), Expanded(child: Text(e.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: e.$3 == 11 ? _white : Colors.white70, fontSize: 10, fontWeight: FontWeight.w700)))]]))))), const Spacer(), const Icon(Icons.wifi_tethering, color: _green)]);
  }

  Widget _center() => LayoutBuilder(builder: (context, c) {
    final size = math.min(c.maxWidth, c.maxHeight).clamp(215.0, 520.0).toDouble();
    return Stack(alignment: Alignment.center, children: [
      Center(child: SizedBox(width: size, height: size, child: AnimatedBuilder(animation: _pulse, builder: (_, __) => Stack(alignment: Alignment.center, children: [
        _ring(size*.98, _green.withOpacity(.13), 1),
        Transform.rotate(angle: _pulse.value*math.pi*2, child: _ring(size*.84, _mint.withOpacity(.9), 3)),
        Transform.rotate(angle: -_pulse.value*math.pi*2, child: _ring(size*.68, _green.withOpacity(.95), 2)),
        Transform.rotate(angle: _pulse.value*math.pi, child: _ring(size*.54, Colors.white.withOpacity(.75), 1.3)),
        Container(width: size*.43, height: size*.43, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(colors: [Color(0xFF0D3527), Color(0xFF010604)]), border: Border.all(color: _preview ? _mint : _green, width: 2.3), boxShadow: [BoxShadow(color: _green.withOpacity(_preview ? .55 : .3), blurRadius: _preview ? 52 : 30, spreadRadius: _preview ? 10 : 4)]),
          child: Material(color: Colors.transparent, child: InkWell(customBorder: const CircleBorder(), onTap: () => setState(() => _preview = !_preview), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(_preview ? Icons.graphic_eq : Icons.mic_none, color: _mint, size: size*.105), const SizedBox(height: 7), Text(_preview ? 'STOP' : 'TAP TO TALK', style: const TextStyle(color: _white, letterSpacing: 1.5, fontSize: 9, fontWeight: FontWeight.w900))])))),
        Positioned(top: size*.01, child: _tick()), Positioned(bottom: size*.01, child: _tick()),
      ])))),
      Positioned(top: 10, child: Column(children: [const Text('A U R E V A', style: TextStyle(color: _white, fontSize: 22, fontWeight: FontWeight.w300, letterSpacing: 5)), const SizedBox(height: 5), Text(_preview ? 'VOICE PREVIEW ACTIVE' : 'VOICE ASSISTANT', style: const TextStyle(color: _mint, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 2))])),
      Positioned(bottom: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: _decoration(), child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 7, height: 7, decoration: BoxDecoration(color: _preview ? _mint : _green, shape: BoxShape.circle)), const SizedBox(width: 7), Text(_preview ? 'LISTENING PREVIEW' : 'VOICE ENGINE NOT CONNECTED', style: const TextStyle(color: _white, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: .7))]))),
    ]);
  });

  Widget _ring(double d, Color color, double width) => Container(width: d, height: d, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: width), boxShadow: [BoxShadow(color: color.withOpacity(.17), blurRadius: 16)]));
  Widget _tick() => Container(width: 4, height: 12, decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(5), boxShadow: [BoxShadow(color: _green, blurRadius: 10)]));

  Widget _controls() => Column(children: [
    _panel('VOICE IDENTITY', Icons.fingerprint, [const Text('AUREVA MASTER VOICE', style: TextStyle(color: _white, fontSize: 10, fontWeight: FontWeight.w900)), const SizedBox(height: 5), const Text('Satu profil karakter suara untuk berbagai model TTS.', style: TextStyle(color: Colors.white60, fontSize: 9, height: 1.4)), const SizedBox(height: 8), Container(padding: const EdgeInsets.all(8), decoration: _inner(), child: const Row(children: [Icon(Icons.graphic_eq, color: _mint, size: 18), SizedBox(width: 7), Expanded(child: Text('Shared AUREVA Voice Profile', style: TextStyle(color: _mint, fontSize: 9, fontWeight: FontWeight.w800)))]))]),
    const SizedBox(height: 9),
    _panel('VOICE STYLE', Icons.tune, [Wrap(spacing: 4, runSpacing: 4, children: List.generate(_styles.length, (i) => ChoiceChip(label: Text(_styles[i]), selected: _style == i, onSelected: (_) => setState(() => _style = i), labelStyle: TextStyle(color: _style == i ? _white : Colors.white70, fontSize: 8), selectedColor: _green.withOpacity(.27), backgroundColor: Colors.black.withOpacity(.22), side: BorderSide(color: _style == i ? _mint : Colors.white24), visualDensity: VisualDensity.compact)))]),
    const SizedBox(height: 9),
    _panel('VOICE TUNING', Icons.equalizer, [_slider('Volume', _volume, (v) => setState(() => _volume = v), '${(_volume * 100).round()}%'), _slider('Speech speed', (_speed-.7)/.9, (v) => setState(() => _speed=.7+v*.9), '${_speed.toStringAsFixed(1)}x'), SwitchListTile(dense: true, contentPadding: EdgeInsets.zero, value: _output, onChanged: (v) => setState(() => _output = v), title: const Text('Voice output', style: TextStyle(color: _white, fontSize: 9)), activeColor: _mint), SwitchListTile(dense: true, contentPadding: EdgeInsets.zero, value: _handsFree, onChanged: (v) => setState(() => _handsFree = v), title: const Text('Hands-free mode', style: TextStyle(color: _white, fontSize: 9)), activeColor: _mint)]),
    const SizedBox(height: 9),
    _panel('SESSION STATUS', Icons.monitor_heart_outlined, [_status('Voice identity', 'AUREVA master'), _status('Expression', _styles[_style]), _status('Audio engine', 'Not connected'), _status('Mode', _handsFree ? 'Hands-free preview' : 'Push to talk')]),
  ]);

  Widget _slider(String label, double v, ValueChanged<double> change, String value) => Column(children: [Row(children: [Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9))), Text(value, style: const TextStyle(color: _mint, fontSize: 9, fontWeight: FontWeight.w800))]), Slider(value: v.clamp(0.0, 1.0), onChanged: change, activeColor: _mint, inactiveColor: Colors.white24)]);
  Widget _status(String a, String b) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [Expanded(child: Text(a, style: const TextStyle(color: Colors.white60, fontSize: 9))), Flexible(child: Text(b, textAlign: TextAlign.right, style: const TextStyle(color: _white, fontSize: 9, fontWeight: FontWeight.w700)))]));
  Widget _panel(String title, IconData icon, List<Widget> children) => Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: _decoration(), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(icon, color: _mint, size: 15), const SizedBox(width: 7), Text(title, style: const TextStyle(color: _mint, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1))]), const SizedBox(height: 9), ...children]));
  Widget _commandBar(bool compact) => Container(height: compact ? 62 : 73, margin: const EdgeInsets.fromLTRB(9, 0, 9, 6), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: _decoration(), child: Row(children: [if (!compact) const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('VOICE CONTROL', style: TextStyle(color: _white, fontWeight: FontWeight.w900, fontSize: 9))), _command(Icons.mic, 'Talk', () => setState(() => _preview = !_preview)), _command(Icons.stop_circle_outlined, 'Stop', () => setState(() => _preview = false)), _command(Icons.volume_up, 'Output', () => setState(() => _output = !_output)), _command(Icons.headphones, 'Hands-free', () => setState(() => _handsFree = !_handsFree)), _command(Icons.history, 'History', () => widget.onNavigate(2))]));
  Widget _command(IconData icon, String label, VoidCallback tap) => Expanded(child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(9), child: Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: _mint, size: 19), const SizedBox(height: 3), Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.w700))]))));
  Widget _dock(bool compact) => Container(height: compact ? 46 : 51, margin: const EdgeInsets.fromLTRB(8, 0, 8, 6), decoration: _decoration(), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [(Icons.grid_view,0),(Icons.folder_open,4),(Icons.language,3),(Icons.dashboard_customize,1),(Icons.sports_esports,10),(Icons.chat_bubble_outline,2),(Icons.mic,11),(Icons.settings,5)].map((e) => IconButton(onPressed: () => widget.onNavigate(e.$2), icon: Icon(e.$1, color: e.$2 == 11 ? _mint : Colors.white70, size: compact ? 16 : 19))).toList()));
  BoxDecoration _decoration() => BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: _green.withOpacity(.62)), boxShadow: [BoxShadow(color: _green.withOpacity(.08), blurRadius: 15)]);
  BoxDecoration _inner() => BoxDecoration(color: Colors.black.withOpacity(.24), borderRadius: BorderRadius.circular(9), border: Border.all(color: _green.withOpacity(.25)));
}

class _VoiceGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = _mint.withOpacity(.06)..strokeWidth = .6;
    for (double x = 0; x < size.width; x += 34) { canvas.drawLine(Offset(x,0), Offset(x,size.height), p); }
    for (double y = 0; y < size.height; y += 34) { canvas.drawLine(Offset(0,y), Offset(size.width,y), p); }
    canvas.drawCircle(Offset(size.width*.5,size.height*.48), math.min(size.width,size.height)*.37, Paint()..color=_green.withOpacity(.08)..style=PaintingStyle.stroke);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
