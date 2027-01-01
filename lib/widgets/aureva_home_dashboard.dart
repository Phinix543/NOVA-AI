import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'nova_character.dart';

const Color _mint = Color(0xFF00D68F);
const Color _ice = Color(0xFF00D9E8);
const Color _surface = Color(0xFF101B20);

class AurevaHomeDashboard extends StatefulWidget {
  const AurevaHomeDashboard({
    super.key,
    required this.onNavigate,
    required this.interactive,
    required this.onInteractiveChanged,
  });

  final ValueChanged<int> onNavigate;
  final bool interactive;
  final ValueChanged<bool> onInteractiveChanged;

  @override
  State<AurevaHomeDashboard> createState() => _AurevaHomeDashboardState();
}

class _AurevaHomeDashboardState extends State<AurevaHomeDashboard>
    with SingleTickerProviderStateMixin {
  String _orientationMode = 'auto';
  double _characterScale = 1.0;

  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final height = media.size.height;
    final compact = width < 620;
    final medium = width >= 620 && width < 1050;
    final deviceLandscape = media.orientation == Orientation.landscape;
    final landscape = _orientationMode == 'landscape' ||
        (_orientationMode == 'auto' && deviceLandscape);
    final wide = landscape && width >= 760;

    return LayoutBuilder(builder: (context, constraints) {
      final heroHeight = landscape
          ? (height * (wide ? .70 : .62)).clamp(300.0, 500.0).toDouble()
          : (height * .54).clamp(350.0, 510.0).toDouble();
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 1500 : 980),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(compact ? 10 : 22, 8, compact ? 10 : 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(compact),
                const SizedBox(height: 10),
                _orientationSelector(),
                const SizedBox(height: 10),
                if (!wide) _systemStrip(compact),
                if (!wide) const SizedBox(height: 10),
                if (wide)
                  SizedBox(
                    height: heroHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(width: 180, child: SingleChildScrollView(
                          child: _leftControlPanel(),
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _hero(compact: false, tall: true)),
                        const SizedBox(width: 10),
                        SizedBox(width: 180, child: SingleChildScrollView(
                          child: _rightDressUpPanel(),
                        )),
                      ],
                    ),
                  )
                else ...[
                  SizedBox(height: heroHeight, child: _hero(compact: compact, tall: landscape)),
                  const SizedBox(height: 10),
                  if (landscape)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _leftControlPanel(includeMode: false)),
                        const SizedBox(width: 10),
                        Expanded(child: _rightDressUpPanel()),
                      ],
                    )
                  else ...[
                    _leftControlPanel(includeMode: false),
                    const SizedBox(height: 10),
                    _rightDressUpPanel(),
                  ],
                  const SizedBox(height: 10),
                  _modeCard(),
                ],
                if (wide) ...[
                  const SizedBox(height: 10),
                  _systemStrip(compact),
                ],
                const SizedBox(height: 12),
                _sectionHeader('QUICK ACCESS', 'Akses fitur utama'),
                const SizedBox(height: 8),
                _quickGrid(compact: compact, columns: wide ? 6 : landscape ? 4 : medium ? 3 : 2),
                const SizedBox(height: 12),
                _connectionCard(),
                const SizedBox(height: 8),
                _footerNote(),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _orientationSelector() => _card(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.screen_rotation_rounded, color: _ice, size: 18),
            SizedBox(width: 9),
            Text('ORIENTASI HOME PAGE',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .8)),
          ]),
          const SizedBox(height: 9),
          SizedBox(width: double.infinity, child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'auto', icon: Icon(Icons.autorenew_rounded), label: Text('Auto')),
              ButtonSegment(value: 'landscape', icon: Icon(Icons.stay_current_landscape_rounded), label: Text('Landscape')),
              ButtonSegment(value: 'portrait', icon: Icon(Icons.stay_current_portrait_rounded), label: Text('Portrait')),
            ],
            selected: {_orientationMode},
            onSelectionChanged: (values) => _applyOrientation(values.first),
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
          )),
        ]),
      );

  Future<void> _applyOrientation(String mode) async {
    setState(() => _orientationMode = mode);
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final orientations = switch (mode) {
      'landscape' => const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
      'portrait' => const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ],
      _ => const <DeviceOrientation>[],
    };
    await SystemChrome.setPreferredOrientations(orientations);
  }

  Widget _heading(bool compact) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('AUREVA / PERSONAL AI',
                  style: TextStyle(color: _ice, fontSize: 9, letterSpacing: 2.1, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text(compact ? 'Selamat datang.' : 'Selamat datang kembali.',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.5)),
              const SizedBox(height: 3),
              const Text('Satu ruang untuk aktivitas digitalmu.',
                  style: TextStyle(color: Colors.white60, fontSize: 11)),
            ]),
          ),
          _statusBadge(),
        ],
      );

  Widget _statusBadge() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: _mint.withOpacity(.09),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _mint.withOpacity(.32)),
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, color: _mint, size: 7),
          SizedBox(width: 7),
          Text('APP READY', style: TextStyle(color: _mint, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
        ]),
      );

  Widget _systemStrip(bool compact) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: _surface.withOpacity(.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _ice.withOpacity(.15)),
        ),
        child: Row(children: [
          Expanded(child: _systemItem(Icons.devices_rounded, 'PLATFORM',
              defaultTargetPlatform == TargetPlatform.windows ? 'Windows' : 'Android')),
          _verticalDivider(),
          Expanded(child: _systemItem(Icons.link_rounded, 'DEVICE LINK', 'Belum terhubung')),
          _verticalDivider(),
          Expanded(child: _systemItem(Icons.timer_outlined, 'FOCUS', 'Siap digunakan')),
        ]),
      );

  Widget _verticalDivider() => Container(width: 1, height: 31, color: Colors.white12);

  Widget _systemItem(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: _ice, size: 13),
            const SizedBox(width: 5),
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 8, letterSpacing: .7, fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 6),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _hero({required bool compact, required bool tall}) => Container(
        height: tall ? 420 : compact ? 440 : 500,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _ice.withOpacity(.22)),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF071923), Color(0xFF0A2528), Color(0xFF03090E)]),
          boxShadow: [BoxShadow(color: _mint.withOpacity(.10), blurRadius: 30, spreadRadius: 1)],
        ),
        child: Stack(children: [
          const Positioned.fill(child: CustomPaint(painter: _SpacecraftBackdropPainter())),
          Positioned(left: -75, top: 110, child: _orb(190, _mint.withOpacity(.10))),
          Positioned(right: -65, top: -70, child: _orb(210, _ice.withOpacity(.09))),
          Positioned(top: 20, left: 0, right: 0,
              child: Column(children: [
                const Text('YOUR DIGITAL COMPANION',
                    style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 2.4)),
                const SizedBox(height: 5),
                const Text('A U R E V A',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 3)),
              ])),
          Positioned.fill(
            top: 66,
            bottom: 76,
            child: Center(
              child: AnimatedBuilder(
                animation: _float,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, -3 + _float.value * 6),
                  child: child,
                ),
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Transform.scale(
                    scale: _characterScale,
                    child: const AurevaCharacter(width: 285, height: 350),
                  ),
                ),
              ),
            ),
          ),

          Positioned(left: 14, bottom: 82, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.38),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(.14)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: 'Perkecil karakter',
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() =>
                    _characterScale = (_characterScale - .1).clamp(.7, 1.5).toDouble()),
                icon: const Icon(Icons.zoom_out_rounded, color: _ice, size: 19),
              ),
              Text('${(_characterScale * 100).round()}%',
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800)),
              IconButton(
                tooltip: 'Perbesar karakter',
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() =>
                    _characterScale = (_characterScale + .1).clamp(.7, 1.5).toDouble()),
                icon: const Icon(Icons.zoom_in_rounded, color: _ice, size: 19),
              ),
            ]),
          )),
          Positioned(left: 14, right: 14, bottom: 13,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(.34),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(.10)),
                ),
                child: Row(children: [
                  const Icon(Icons.touch_app_rounded, color: _mint, size: 18),
                  const SizedBox(width: 9),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.interactive ? 'INTERACTIVE MODE' : 'SYSTEM MODE',
                        style: const TextStyle(color: _ice, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                    const SizedBox(height: 3),
                    Text('Pilih fitur atau sentuh karakter untuk mulai.',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withOpacity(.65), fontSize: 10)),
                  ])),
                  const Icon(Icons.graphic_eq_rounded, color: _mint, size: 19),
                ]),
              )),
        ]),
      );

  Widget _leftControlPanel({bool includeMode = true}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _panelCard(
            title: 'SKIN & CONTROL',
            icon: Icons.palette_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _controlTile(Icons.checkroom_rounded, 'Pilih Skin', 'Buka koleksi outfit',
                    () => widget.onNavigate(6)),
                const SizedBox(height: 8),
                _controlTile(Icons.zoom_out_rounded, 'Perkecil', 'Atur skala karakter',
                    () => setState(() => _characterScale =
                        (_characterScale - .1).clamp(.7, 1.5).toDouble())),
                const SizedBox(height: 8),
                _controlTile(Icons.zoom_in_rounded, 'Perbesar', 'Atur skala karakter',
                    () => setState(() => _characterScale =
                        (_characterScale + .1).clamp(.7, 1.5).toDouble())),
                const SizedBox(height: 8),
                _controlTile(Icons.forum_outlined, 'Chat', 'Mulai percakapan',
                    () => widget.onNavigate(2)),
                const SizedBox(height: 8),
                _controlTile(Icons.auto_awesome_outlined, 'Agent', 'Asisten AUREVA',
                    () => widget.onNavigate(1)),
              ],
            ),
          ),
          if (includeMode) ...[
            const SizedBox(height: 10),
            _modeCard(),
          ],
        ],
      );

  Widget _rightDressUpPanel() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _panelCard(
            title: 'DRESS UP',
            icon: Icons.checkroom_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 76,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: LinearGradient(
                      colors: [_mint.withOpacity(.20), _ice.withOpacity(.08)],
                    ),
                    border: Border.all(color: _ice.withOpacity(.18)),
                  ),
                  child: const Center(
                    child: Icon(Icons.person_rounded, color: _ice, size: 38),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Atur penampilan AUREVA',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                const Text('Pilih skin dan tampilan karakter.',
                    style: TextStyle(color: Colors.white54, fontSize: 9, height: 1.4)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: FilledButton.icon(
                    onPressed: () => widget.onNavigate(6),
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: const Text('Buka Dress Up'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _mint.withOpacity(.18),
                      foregroundColor: _mint,
                      textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _panelCard(
            title: 'SHORTCUT',
            icon: Icons.bolt_rounded,
            child: Column(children: [
              _controlTile(Icons.devices_rounded, 'Devices', 'Pasangkan perangkat',
                  () => widget.onNavigate(4)),
              const SizedBox(height: 8),
              _controlTile(Icons.timer_rounded, 'Focus', 'Timer dan fokus',
                  () => widget.onNavigate(9)),
              const SizedBox(height: 8),
              _controlTile(Icons.graphic_eq_rounded, 'AUREVA Live', 'Fitur live',
                  () => widget.onNavigate(3)),
            ]),
          ),
        ],
      );

  Widget _controlTile(IconData icon, String title, String subtitle, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(.20),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: Colors.white.withOpacity(.08)),
          ),
          child: Row(children: [
            Icon(icon, color: _ice, size: 17),
            const SizedBox(width: 8),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 8)),
              ],
            )),
            const Icon(Icons.chevron_right_rounded, color: Colors.white30, size: 15),
          ]),
        ),
      );

  Widget _actionColumn(List<Widget> children) => Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) const SizedBox(height: 10),
        ],
      ]);

  Widget _action(int index, IconData icon, String label) => Tooltip(
        message: label,
        child: InkWell(
          onTap: () => widget.onNavigate(index),
          borderRadius: BorderRadius.circular(15),
          child: Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.34),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withOpacity(.17)),
            ),
            child: Icon(icon, color: _ice, size: 21),
          ),
        ),
      );

  Widget _orb(double size, Color color) => Container(width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: color, blurRadius: 65, spreadRadius: 22)]));

  Widget _sideColumn() => Column(children: [
        _resourcePanel(),
        const SizedBox(height: 12),
        _systemInfoPanel(),
        const SizedBox(height: 12),
        _quickToolsPanel(),
        const SizedBox(height: 12),
        _weatherPanel(),
        const SizedBox(height: 12),
        _musicPanel(),
        const SizedBox(height: 12),
        _modeCard(),
      ]);

  Widget _rightInfoPanels({required bool compact}) => Column(children: [
        _resourcePanel(),
        const SizedBox(height: 12),
        _systemInfoPanel(),
        const SizedBox(height: 12),
        _quickToolsPanel(),
        const SizedBox(height: 12),
        _weatherPanel(),
        const SizedBox(height: 12),
        _musicPanel(),
      ]);

  Widget _panelCard({required String title, required IconData icon, required Widget child}) =>
      _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: _mint, size: 16),
          const SizedBox(width: 7),
          Text(title, style: const TextStyle(color: _mint, fontSize: 10,
              fontWeight: FontWeight.w900, letterSpacing: 1)),
        ]),
        const SizedBox(height: 12),
        child,
      ]));

  Widget _resourcePanel() => _panelCard(
        title: 'SYSTEM MONITOR', icon: Icons.memory_rounded,
        child: Row(children: [
          Expanded(child: _resourceGauge('CPU', '—')),
          const SizedBox(width: 10),
          Expanded(child: _resourceGauge('RAM', '—')),
        ]),
      );

  Widget _resourceGauge(String label, String value) => Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(.22),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _mint.withOpacity(.22)),
        ),
        child: Column(children: [
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 9, letterSpacing: 1)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          const Text('Belum tersedia', style: TextStyle(color: Colors.white38, fontSize: 8)),
        ]),
      );

  Widget _systemInfoPanel() => _panelCard(
        title: 'SYSTEM INFO', icon: Icons.devices_rounded,
        child: Column(children: [
          _infoLine('Device', defaultTargetPlatform == TargetPlatform.android ? 'Android' : 'Windows'),
          _infoLine('Platform', defaultTargetPlatform.name),
          _infoLine('App', 'AUREVA'),
          _infoLine('Status', 'Ready'),
        ]),
      );

  Widget _infoLine(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10))),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _quickToolsPanel() => _panelCard(
        title: 'QUICK TOOLS', icon: Icons.dashboard_customize_rounded,
        child: Wrap(spacing: 8, runSpacing: 10, children: [
          _quickTool(Icons.camera_alt_outlined, 'Screenshot', () => _showToolNotice('Screenshot')),
          _quickTool(Icons.videocam_outlined, 'Record', () => _showToolNotice('Screen recording')),
          _quickTool(Icons.calculate_outlined, 'Calculator', () => _showToolNotice('Calculator')),
          _quickTool(Icons.note_alt_outlined, 'Notepad', () => _showToolNotice('Notepad')),
          _quickTool(Icons.timer_outlined, 'Timer', () => widget.onNavigate(9)),
          _quickTool(Icons.more_horiz, 'More', () => widget.onNavigate(5)),
        ]),
      );

  Widget _quickTool(IconData icon, String label, VoidCallback onTap) => SizedBox(
        width: 76,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
            child: Column(children: [
              Icon(icon, color: _ice, size: 21),
              const SizedBox(height: 5),
              Text(label, textAlign: TextAlign.center, maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 9)),
            ]),
          ),
        ),
      );

  Widget _weatherPanel() => _panelCard(
        title: 'WEATHER', icon: Icons.cloud_outlined,
        child: const Row(children: [
          Icon(Icons.cloud_queue_rounded, color: _ice, size: 32),
          SizedBox(width: 12),
          Expanded(child: Text('Data cuaca belum tersedia. Aktifkan lokasi/cuaca untuk melihat kondisi lokal.',
              style: TextStyle(color: Colors.white70, fontSize: 10, height: 1.4))),
        ]),
      );

  Widget _musicPanel() => _panelCard(
        title: 'MUSIC', icon: Icons.music_note_rounded,
        child: Row(children: [
          const Icon(Icons.music_note_rounded, color: _ice, size: 30),
          const SizedBox(width: 10),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('No Music Playing', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            SizedBox(height: 3),
            Text('Media session belum terhubung', style: TextStyle(color: Colors.white54, fontSize: 9)),
          ])),
          IconButton(onPressed: () => _showToolNotice('Media controls'),
              icon: const Icon(Icons.play_arrow_rounded, color: _mint)),
        ]),
      );

  void _showToolNotice(String tool) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$tool belum terhubung pada build ini.'),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Widget _modeCard() => _card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.tune_rounded, color: _ice, size: 18),
            SizedBox(width: 8),
            Text('MODE OPERASI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ]),
          const SizedBox(height: 10),
          // Two full-width choices remain usable inside the narrow side panel
          // on desktop layouts and on small mobile screens.
          SizedBox(
            width: double.infinity,
            child: widget.interactive
                ? FilledButton.icon(
                    onPressed: () => widget.onInteractiveChanged(false),
                    icon: const Icon(Icons.settings_suggest_rounded, size: 16),
                    label: const Text('Sistem'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _mint.withOpacity(.18),
                      foregroundColor: _mint,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () => widget.onInteractiveChanged(false),
                    icon: const Icon(Icons.settings_suggest_rounded, size: 16),
                    label: const Text('Sistem'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
          ),
          const SizedBox(height: 7),
          SizedBox(
            width: double.infinity,
            child: widget.interactive
                ? FilledButton.icon(
                    onPressed: () => widget.onInteractiveChanged(true),
                    icon: const Icon(Icons.face_retouching_natural, size: 16),
                    label: const Text('Interaktif'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _mint.withOpacity(.18),
                      foregroundColor: _mint,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () => widget.onInteractiveChanged(true),
                    icon: const Icon(Icons.face_retouching_natural, size: 16),
                    label: const Text('Interaktif'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
          ),
        ]),
      );

  Widget _sideInfoCard(IconData icon, String title, String description) => _card(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 38, height: 38,
              decoration: BoxDecoration(color: _ice.withOpacity(.10), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: _ice, size: 20)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
            const SizedBox(height: 5),
            Text(description, style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.45)),
          ])),
        ]),
      );

  Widget _sectionHeader(String eyebrow, String title) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(eyebrow, style: const TextStyle(color: _ice, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ])),
          const Text('5 MODULES', style: TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 1)),
        ],
      );

  Widget _quickGrid({required bool compact, required int columns}) {
    final items = [
      ('AUREVA Care', 'Rutinitas & pengingat', Icons.favorite_outline_rounded, 8),
      ('Technology', 'Kontrol perangkat', Icons.memory_rounded, 4),
      ('AUREVA Live', 'Utilitas harian', Icons.graphic_eq_rounded, 3),
      ('Game Assistant', 'Ruang gaming', Icons.sports_esports_rounded, 10),
      ('Focus Center', 'Pomodoro & stopwatch', Icons.timer_rounded, 9),
      ('Memory', 'Preferensi tersimpan', Icons.psychology_alt_rounded, 7),
    ];
    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: compact ? 1.75 : 2.05,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: () => widget.onNavigate(item.$4),
          borderRadius: BorderRadius.circular(17),
          child: _card(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              Container(width: 36, height: 36,
                  decoration: BoxDecoration(color: _mint.withOpacity(.10), borderRadius: BorderRadius.circular(11)),
                  child: Icon(item.$3, color: _mint, size: 19)),
              const SizedBox(width: 9),
              Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.$1, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(item.$2, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9, color: Colors.white54)),
              ])),
              const Icon(Icons.chevron_right_rounded, color: Colors.white30, size: 17),
            ]),
          ),
        );
      },
    );
  }

  Widget _connectionCard() => _card(
        child: Row(children: [
          Container(width: 42, height: 42,
              decoration: BoxDecoration(color: _ice.withOpacity(.10), borderRadius: BorderRadius.circular(13)),
              child: const Icon(Icons.devices_other_rounded, color: _ice)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Hubungkan perangkat', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
            SizedBox(height: 4),
            Text('Pasangkan ponsel dan laptop Windows.', style: TextStyle(fontSize: 10, color: Colors.white54)),
          ])),
          IconButton(
            tooltip: 'Buka Device Center',
            onPressed: () => widget.onNavigate(4),
            icon: const Icon(Icons.arrow_forward_rounded, color: _mint),
          ),
        ]),
      );

  Widget _footerNote() => const Row(children: [
        Icon(Icons.info_outline_rounded, color: Colors.white30, size: 13),
        SizedBox(width: 6),
        Expanded(child: Text('Status perangkat ditampilkan sesuai koneksi yang benar-benar tersedia.',
            style: TextStyle(color: Colors.white38, fontSize: 9))),
      ]);

  Widget _card({required Widget child, EdgeInsets padding = const EdgeInsets.all(14)}) =>
      Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: _surface.withOpacity(.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _mint.withOpacity(.15)),
        ),
        child: child,
      );
}


/// Immersive spacecraft viewport and observation-deck floor for the Companion
/// Home. Kept vector-based so the room scales cleanly across phone and desktop.
class _SpacecraftBackdropPainter extends CustomPainter {
  const _SpacecraftBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final glow = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -.28),
        radius: .95,
        colors: [Color(0x5532E8D0), Color(0x1823A9C2), Color(0x00030A10)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glow);

    // Panoramic spacecraft window with a distant planetary horizon.
    final window = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * .075, h * .115, w * .85, h * .58),
      Radius.circular(w * .075),
    );
    final glass = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF102E43), Color(0xFF164B56), Color(0xFF071A2A)],
      ).createShader(window.outerRect);
    canvas.drawRRect(window, glass);

    final stars = Paint()..color = const Color(0x99C7F8F3);
    final starPoints = <Offset>[
      Offset(w * .14, h * .19), Offset(w * .22, h * .28),
      Offset(w * .31, h * .17), Offset(w * .43, h * .31),
      Offset(w * .55, h * .20), Offset(w * .66, h * .29),
      Offset(w * .78, h * .18), Offset(w * .86, h * .34),
      Offset(w * .18, h * .49), Offset(w * .72, h * .47),
      Offset(w * .83, h * .56),
    ];
    for (var i = 0; i < starPoints.length; i++) {
      canvas.drawCircle(starPoints[i], i.isEven ? 1.5 : 1, stars);
    }

    final planet = Rect.fromCenter(
      center: Offset(w * .72, h * .43),
      width: w * .22,
      height: w * .22,
    );
    canvas.drawCircle(
      planet.center,
      planet.width / 2,
      Paint()..color = const Color(0x5537D9C8),
    );
    canvas.drawArc(
      Rect.fromCenter(center: planet.center, width: planet.width * 1.5, height: planet.height * .42),
      -.25,
      3.2,
      false,
      Paint()
        ..color = const Color(0xAA63E9D9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final horizon = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x0024DCCB), Color(0xAA24DCCB), Color(0x0024DCCB)],
      ).createShader(Rect.fromLTWH(0, h * .58, w, 2));
    canvas.drawRect(Rect.fromLTWH(0, h * .58, w, 2), horizon);

    // Thick structural ribs and lower observation-deck floor.
    final frame = Paint()
      ..color = const Color(0xAA4AD8D0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(window, frame);
    final rib = Paint()
      ..color = const Color(0x5536C7C0)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(w * .5, h * .115), Offset(w * .5, h * .695), rib);
    canvas.drawLine(Offset(w * .075, h * .40), Offset(w * .925, h * .40), rib);

    final floor = Path()
      ..moveTo(0, h * .72)
      ..lineTo(w, h * .72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      floor,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x2200D9C8), Color(0x00030A10)],
        ).createShader(Rect.fromLTWH(0, h * .72, w, h * .28)),
    );
    final grid = Paint()
      ..color = const Color(0x2238D6C9)
      ..strokeWidth = 1;
    for (var i = 0; i < 7; i++) {
      final y = h * (.76 + i * .035);
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }
    for (var i = -4; i <= 4; i++) {
      canvas.drawLine(
        Offset(w * .5, h * .72),
        Offset(w * (.5 + i * .19), h),
        grid,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpacecraftBackdropPainter oldDelegate) => false;
}
