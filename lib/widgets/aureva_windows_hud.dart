import 'package:flutter/material.dart';
import 'nova_character.dart';

const _bg = Color(0xFF030806);
const _panel = Color(0xE6091712);
const _green = Color(0xFF00D98B);
const _mint = Color(0xFF9BFFE0);
const _white = Color(0xFFF1FFF8);

class AurevaWindowsHud extends StatefulWidget {
  const AurevaWindowsHud({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  State<AurevaWindowsHud> createState() => _AurevaWindowsHudState();
}

class _AurevaWindowsHudState extends State<AurevaWindowsHud>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 4200),
  )..repeat();
  bool _gameMode = true;
  bool _voiceActive = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _pulse.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _notConnected(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$feature belum terhubung ke kontrol Windows.'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF10271D),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 1050;
      return Container(
        color: _bg,
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _GridPainter())),
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
            gradient: RadialGradient(center: Alignment.center, radius: 1.0,
              colors: [_green.withOpacity(.10), Colors.transparent, _bg]),
          ))),
          Column(children: [
            _topBar(compact),
            Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _leftRail(compact),
              Expanded(child: Stack(children: [
                Positioned.fill(child: _centerCore()),
                if (!compact) Positioned(right: 14, top: 12, bottom: 12,
                  child: SizedBox(width: 218, child: _rightPanels())),
                if (compact) Positioned(right: 10, top: 10,
                  child: _miniSystem()),
                Positioned(left: 12, bottom: 12, child: _statusCard()),
                Positioned(left: compact ? 12 : 0, right: compact ? 12 : 238,
                  bottom: 12, child: _gameBar(compact)),
              ])),
            ])),
            _bottomDock(compact),
          ]),
        ]),
      );
    });
  }

  Widget _topBar(bool compact) => Container(
    height: 68, padding: const EdgeInsets.symmetric(horizontal: 18),
    decoration: BoxDecoration(color: Colors.black.withOpacity(.78),
      border: Border(bottom: BorderSide(color: _green.withOpacity(.48)))),
    child: Row(children: [
      _userProfile(compact),
      const SizedBox(width: 14),
      if (!compact) const VerticalDivider(color: Colors.white12, indent: 14, endIndent: 14),
      if (!compact) const SizedBox(width: 12),
      const Icon(Icons.access_time, color: _mint, size: 17),
      const SizedBox(width: 7),
      Text(TimeOfDay.now().format(context), style: const TextStyle(color: _white, fontWeight: FontWeight.w700)),
      const Spacer(),
      SizedBox(width: compact ? 150 : 270, height: 38,
        child: TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: _routeSearch,
          style: const TextStyle(color: _white, fontSize: 11),
          decoration: InputDecoration(
            hintText: 'Cari aplikasi atau fitur…',
            hintStyle: const TextStyle(color: Colors.white38, fontSize: 10),
            prefixIcon: const Icon(Icons.search_rounded, color: _mint, size: 17),
            filled: true, fillColor: Colors.white.withOpacity(.055),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _green.withOpacity(.35))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _green.withOpacity(.35))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _mint)),
          ),
        )),
      IconButton(tooltip: 'Notifikasi', onPressed: () => _notConnected('Notifikasi Windows'),
        icon: const Icon(Icons.notifications_none_rounded, color: _mint, size: 19)),
      IconButton(tooltip: 'Buka Chat', onPressed: () => widget.onNavigate(2),
        icon: const Icon(Icons.mail_outline_rounded, color: _mint, size: 19)),
      IconButton(tooltip: 'Status sesi', onPressed: () => _notConnected('Kontrol sesi Windows'),
        icon: const Icon(Icons.power_settings_new_rounded, color: _mint, size: 19)),
    ]),
  );

  void _routeSearch(String raw) {
    final query = raw.trim().toLowerCase();
    if (query.isEmpty) return;
    final routes = <String, int>{
      'home': 0, 'beranda': 0, 'launcher': 0,
      'chat': 2, 'voice': 11, 'suara': 11,
      'agent': 1, 'game': 10, 'gaming': 10, 'game assistant': 10, 'game learning': 10,
      'dress up': 6, 'skin': 6,
      'care': 8, 'perangkat': 4, 'devices': 4, 'technology': 4,
      'settings': 5, 'pengaturan': 5, 'memory': 7, 'memori': 7,
      'focus': 9, 'timer': 9, 'live': 3,
    };
    final match = routes.entries.where((entry) => query == entry.key || entry.key.contains(query) || query.contains(entry.key)).firstOrNull;
    if (match == null) {
      _notConnected('Fitur "$raw" tidak ditemukan');
    } else {
      widget.onNavigate(match.value);
      _searchController.clear();
    }
  }

  Widget _userProfile(bool compact) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 42, height: 42,
      decoration: BoxDecoration(shape: BoxShape.circle,
        color: Colors.white.withOpacity(.08), border: Border.all(color: _mint, width: 1.5)),
      child: const Icon(Icons.person_rounded, color: _white, size: 27)),
    if (!compact) ...[
      const SizedBox(width: 10),
      const Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('User', style: TextStyle(color: _white, fontWeight: FontWeight.w800, fontSize: 13)),
        Text('AUREVA User', style: TextStyle(color: Colors.white60, fontSize: 10)),
        Text('● Online', style: TextStyle(color: _green, fontSize: 9)),
      ]),
    ],
  ]);

  Widget _leftRail(bool compact) => Container(
    width: compact ? 64 : 176,
    margin: const EdgeInsets.fromLTRB(10, 12, 8, 12),
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 7),
    decoration: _panelDecoration(),
    child: Column(children: [
      for (final item in [
        (Icons.home_rounded, 'Home', 0), (Icons.chat_bubble_outline, 'Chat', 2),
        (Icons.mic_none_rounded, 'Voice', 11), (Icons.checkroom_rounded, 'Dress Up', 6),
        (Icons.favorite_border, 'Care', 8), (Icons.sports_esports, 'Game Assistant', 10),
        (Icons.play_circle_outline, 'Live', 3), (Icons.image_outlined, 'Wallpaper', 5),
        (Icons.settings_outlined, 'Settings', 5),
      ]) ...[
        _navItem(item.$1, item.$2, item.$3, compact),
        const SizedBox(height: 5),
      ],
      const Spacer(),
      Icon(Icons.wifi_tethering, color: _green.withOpacity(.8), size: 19),
    ]),
  );

  Widget _navItem(IconData icon, String label, int page, bool compact) =>
    InkWell(onTap: () => widget.onNavigate(page), borderRadius: BorderRadius.circular(12),
      child: Container(height: 43, padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
          color: page == 0 ? _green.withOpacity(.13) : Colors.transparent,
          border: Border.all(color: page == 0 ? _green : Colors.transparent)),
        child: Row(mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
          Icon(icon, color: page == 0 ? _mint : Colors.white70, size: 19),
          if (!compact) ...[const SizedBox(width: 10),
            Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: page == 0 ? _white : Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)))],
        ]),
      ));

  Widget _centerCore() => Center(child: LayoutBuilder(builder: (context, c) {
    final size = (c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight).clamp(230.0, 590.0).toDouble();
    return SizedBox(width: size, height: size, child: AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) => Stack(alignment: Alignment.center, children: [
        Container(width: size * .98, height: size * .98,
          decoration: BoxDecoration(shape: BoxShape.circle,
            border: Border.all(color: _green.withOpacity(.12)),
            boxShadow: [BoxShadow(color: _green.withOpacity(.08), blurRadius: 50, spreadRadius: 8)])),
        Transform.rotate(angle: _pulse.value * 6.283, child: _ring(size * .84, _mint.withOpacity(.8), 3)),
        Transform.rotate(angle: -_pulse.value * 6.283, child: _ring(size * .70, _green.withOpacity(.95), 2)),
        Transform.rotate(angle: _pulse.value * 3.141, child: _ring(size * .57, Colors.white.withOpacity(.8), 1.4)),
        Transform.scale(
          scale: _voiceActive ? 1.0 + ((_pulse.value - .5).abs() * .22) : 1.0,
          child: InkWell(
            onTap: () => setState(() => _voiceActive = !_voiceActive),
            customBorder: const CircleBorder(),
            child: Container(width: size * .46, height: size * .46,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [const Color(0xFF0C3324), const Color(0xFF020806)]),
                border: Border.all(color: _voiceActive ? _mint : _green, width: 2.2),
                boxShadow: [BoxShadow(color: _green.withOpacity(_voiceActive ? .55 : .34),
                  blurRadius: _voiceActive ? 48 : 34, spreadRadius: _voiceActive ? 9 : 4)]),
              child: const Center(
                child: Text('AUREVA', style: TextStyle(
                  color: _white, fontSize: 23, letterSpacing: 4,
                  fontWeight: FontWeight.w300)),
              ),
            ),
          ),
        ),
        Positioned(top: size * .02, child: _marker()),
        Positioned(bottom: size * .02, child: _marker()),
      ]),
    ));
  }));

  Widget _ring(double size, Color color, double width) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle,
      border: Border.all(color: color, width: width),
      boxShadow: [BoxShadow(color: color.withOpacity(.18), blurRadius: 16)]),
  );

  Widget _marker() => Container(width: 4, height: 11,
    decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(4),
      boxShadow: [BoxShadow(color: _green, blurRadius: 9)]));

  Widget _rightPanels() => Column(children: [
    Row(children: [
      Expanded(child: _metric('CPU', '—')),
      const SizedBox(width: 8),
      Expanded(child: _metric('RAM', '—')),
    ]),
    const SizedBox(height: 10),
    _infoPanel('SYSTEM INFO', ['Device     Windows PC', 'OS           Windows', 'AUREVA     Desktop']),
    const SizedBox(height: 10),
    _infoPanel('QUICK TOOLS', ['Screenshot', 'Record', 'Calculator', 'Notepad', 'Timer', 'More']),
    const SizedBox(height: 10),
    _infoPanel('WEATHER', ['Weather data unavailable']),
    const SizedBox(height: 10),
    _infoPanel('MUSIC', ['No music session connected']),
  ]);

  Widget _miniSystem() => _metric('SYSTEM', 'READY');

  Widget _metric(String title, String value) => Container(
    padding: const EdgeInsets.all(10), decoration: _panelDecoration(),
    child: Column(children: [Text(title, style: const TextStyle(color: _mint, fontSize: 9, letterSpacing: 1.2)),
      const SizedBox(height: 5), Text(value, style: const TextStyle(color: _white, fontSize: 15, fontWeight: FontWeight.w800))]),
  );

  Widget _infoPanel(String title, List<String> lines) => Container(
    width: double.infinity, padding: const EdgeInsets.all(11),
    decoration: _panelDecoration(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: _mint, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 9),
      for (final line in lines) Padding(padding: const EdgeInsets.only(bottom: 5),
        child: Text(line, style: const TextStyle(color: Colors.white70, fontSize: 9))),
    ]),
  );

  Widget _statusCard() => Container(
    width: 248, height: 84, padding: const EdgeInsets.all(8),
    decoration: _panelDecoration(),
    child: Row(children: [
      SizedBox(width: 62, height: 68, child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: const FittedBox(fit: BoxFit.contain, child: AurevaCharacter(width: 90, height: 110)))),
      const SizedBox(width: 8),
      const Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('AUREVA STATUS', style: TextStyle(color: _mint, fontWeight: FontWeight.w900, fontSize: 10)),
        SizedBox(height: 5),
        Text('Companion ready', style: TextStyle(color: _white, fontSize: 10)),
        Text('Voice interface standby', style: TextStyle(color: Colors.white54, fontSize: 9)),
      ])),
    ]),
  );

  Widget _gameBar(bool compact) => Container(
    height: 78, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: _panelDecoration(),
    child: Row(children: [
      if (!compact) const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
        child: Text('GAME BAR', style: TextStyle(color: _white, fontSize: 11, fontWeight: FontWeight.w900))),
      for (final item in [
        (Icons.sports_esports, 'Game Mode'), (Icons.speed, 'Performance'),
        (Icons.monitor_heart_outlined, 'FPS'), (Icons.fiber_manual_record, 'Record'),
        (Icons.camera_alt_outlined, 'Screenshot'), (Icons.layers_outlined, 'Overlay'),
        (Icons.more_horiz, 'More'),
      ]) Expanded(child: InkWell(onTap: () {
        if (item.$2 == 'Game Mode') setState(() => _gameMode = !_gameMode);
        else _notConnected(item.$2);
      }, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(item.$1, color: item.$2 == 'Game Mode' && _gameMode ? _mint : Colors.white70, size: 19),
        const SizedBox(height: 4),
        Text(item.$2, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: item.$2 == 'Game Mode' && _gameMode ? _mint : Colors.white70, fontSize: 8)),
      ]))),
    ]),
  );

  Widget _bottomDock(bool compact) => Container(
    height: 54, margin: const EdgeInsets.fromLTRB(8, 0, 8, 7), padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: _panelDecoration(),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
      for (final item in [(Icons.grid_view, 0), (Icons.folder_open, 4), (Icons.sports_esports, 10),
        (Icons.chat_bubble_outline, 2), (Icons.mic_none_rounded, 11), (Icons.settings, 5), (Icons.power_settings_new, -1)])
        IconButton(onPressed: () => item.$2 < 0 ? _notConnected('Power action') : widget.onNavigate(item.$2),
          icon: Icon(item.$1, color: _mint, size: compact ? 17 : 20)),
    ]),
  );

  BoxDecoration _panelDecoration() => BoxDecoration(
    color: _panel, borderRadius: BorderRadius.circular(12),
    border: Border.all(color: _green.withOpacity(.62), width: 1),
    boxShadow: [BoxShadow(color: _green.withOpacity(.08), blurRadius: 15)],
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = _mint.withOpacity(.07)..strokeWidth = .6;
    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
