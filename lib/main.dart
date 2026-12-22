import 'features/settings/nova_settings_page.dart';
import 'features/agent/nova_agent_page.dart';
import 'features/chat/nova_chat_page.dart';
import 'features/devices/nova_devices_page.dart';
import 'features/studio/nova_studio_page.dart';
import 'package:flutter/material.dart';

void main() => runApp(const NovaApp());

const Color emerald = Color(0xFF00D68F);
const Color cyan = Color(0xFF00D9E8);
const Color panel = Color(0xFF101B20);
const Color night = Color(0xFF03090D);

class NovaApp extends StatelessWidget {
  const NovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOVA AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: night,
        colorScheme: ColorScheme.fromSeed(seedColor: emerald, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const NovaHome(),
    );
  }
}

class NovaHome extends StatefulWidget {
  const NovaHome({super.key});

  @override
  State<NovaHome> createState() => _NovaHomeState();
}

class _NovaHomeState extends State<NovaHome> {
  int selected = 0;
  bool interactive = true;
  bool sound = true;

  final List<String> sections = ['Home', 'Agent', 'Chat', 'Live', 'Devices', 'Settings', 'Dress Up'];
  final List<IconData> icons = [
    Icons.home_rounded,
    Icons.auto_awesome_rounded,
    Icons.forum_rounded,
    Icons.bolt_rounded,
    Icons.devices_rounded,
    Icons.settings_rounded,
    Icons.checkroom_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    if (selected == 0) return _homeExperience();

    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      body: _backdrop(
        child: SafeArea(
          child: Row(
            children: [
              if (wide) _navigation(rail: true),
              Expanded(
                child: Column(
                  children: [
                    _innerTopBar(),
                    Expanded(child: _selectedPage()),
                    if (!wide) _navigation(rail: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _backdrop({required Widget child}) => Container(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0.0, -0.28),
        radius: 1.25,
        colors: [Color(0xFF12342F), Color(0xFF09151A), night],
      ),
    ),
    child: child,
  );

  Widget _homeExperience() {
    return Scaffold(
      backgroundColor: night,
      body: _backdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final landscape = constraints.maxWidth > constraints.maxHeight;
              return Stack(
                children: [
                  Positioned.fill(
                    child: Row(
                      children: [
                        _navigation(rail: true, compact: true),
                        Expanded(
                          child: Stack(
                            children: [
                              Positioned.fill(child: _characterStage(landscape)),
                              Positioned(
                                left: 18,
                                top: 14,
                                child: _brandMark(),
                              ),
                              Positioned(
                                top: 10,
                                right: 12,
                                child: _homeUtilities(),
                              ),
                              Positioned(
                                right: 12,
                                top: landscape ? 96 : constraints.maxHeight * 0.36,
                                child: _dressUpShortcut(),
                              ),
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: landscape ? 78 : 104,
                                child: _quickFeatureDock(landscape),
                              ),
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: 12,
                                child: _modeControl(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _brandMark() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: const [
      Text('NOVA AI', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 3, color: Colors.white)),
      SizedBox(height: 2),
      Text('PERSONAL AI COMPANION', style: TextStyle(fontSize: 8, letterSpacing: 1.5, color: cyan)),
    ],
  );

  Widget _homeUtilities() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _utilityButton(
        tooltip: sound ? 'Mute sound' : 'Enable sound',
        icon: sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        onTap: () => setState(() => sound = !sound),
      ),
      const SizedBox(width: 7),
      _utilityButton(
        tooltip: 'Settings',
        icon: Icons.settings_outlined,
        onTap: () => setState(() => selected = 5),
      ),
    ],
  );

  Widget _utilityButton({required String tooltip, required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: const Color(0xB9101B20),
      shape: const CircleBorder(side: BorderSide(color: Color(0x5500D9E8))),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, color: cyan, size: 19),
        constraints: const BoxConstraints.tightFor(width: 42, height: 42),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _characterStage(bool landscape) => Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: CustomPaint(painter: _NovaStagePainter()),
      ),
      Positioned(
        bottom: landscape ? 72 : 145,
        child: Container(
          width: landscape ? 260 : 210,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            gradient: RadialGradient(
              colors: [cyan.withOpacity(.25), emerald.withOpacity(.10), Colors.transparent],
            ),
            border: Border.all(color: cyan.withOpacity(.28)),
            boxShadow: [BoxShadow(color: cyan.withOpacity(.12), blurRadius: 28, spreadRadius: 5)],
          ),
        ),
      ),
      Positioned(
        bottom: landscape ? 118 : 190,
        child: Column(
          children: [
            Text('NOVA', style: TextStyle(fontSize: landscape ? 34 : 30, fontWeight: FontWeight.w900, letterSpacing: 8, color: Colors.white.withOpacity(.92))),
            const SizedBox(height: 5),
            Text(
              interactive ? 'INTERACTIVE MODE' : 'SYSTEM MODE',
              style: const TextStyle(fontSize: 9, color: cyan, letterSpacing: 2),
            ),
          ],
        ),
      ),
      Positioned(
        top: landscape ? 74 : 100,
        left: 12,
        child: _statusPill('SYSTEM ONLINE'),
      ),
      Positioned(
        bottom: landscape ? 160 : 230,
        left: 18,
        child: _ambientLabel('AI AGENT', Icons.auto_awesome_rounded),
      ),
    ],
  );

  Widget _ambientLabel(String label, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0x66101B20),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: emerald.withOpacity(.22)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: emerald),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 9, letterSpacing: 1.2, color: Colors.white70)),
      ],
    ),
  );

  Widget _dressUpShortcut() => Tooltip(
    message: 'Dress Up',
    child: Material(
    color: const Color(0xD9101B20),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: () => setState(() => selected = 6),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cyan.withOpacity(.38)),
          boxShadow: [BoxShadow(color: cyan.withOpacity(.08), blurRadius: 18)],
        ),
        child: Column(
          children: const [
            Icon(Icons.checkroom_rounded, color: cyan, size: 22),
            SizedBox(height: 5),
            Text('DRESS', style: TextStyle(fontSize: 8, letterSpacing: 1.1, color: Colors.white)),
            Text('UP', style: TextStyle(fontSize: 8, letterSpacing: 1.1, color: Colors.white)),
          ],
        ),
      ),
    ),
  ));

  Widget _quickFeatureDock(bool landscape) {
    final features = <({String label, IconData icon, int target})>[
      (label: 'Agent', icon: Icons.auto_awesome_rounded, target: 1),
      (label: 'Chat', icon: Icons.forum_rounded, target: 2),
      (label: 'Live', icon: Icons.graphic_eq_rounded, target: 3),
      (label: 'Devices', icon: Icons.devices_rounded, target: 4),
    ];
    return Align(
      alignment: Alignment.center,
      child: Container(
        constraints: BoxConstraints(maxWidth: landscape ? 420 : 460),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xE9101B20),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: emerald.withOpacity(.28)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.28), blurRadius: 18, offset: const Offset(0, 7))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: features.map((feature) => _dockButton(feature.label, feature.icon, () {
            setState(() => selected = feature.target);
          })).toList(),
        ),
      ),
    );
  }

  Widget _dockButton(String label, IconData icon, VoidCallback onTap) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: emerald, size: 20),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 9, color: Colors.white70)),
          ],
        ),
      ),
    ),
  );

  Widget _modeControl() => Align(
    alignment: Alignment.center,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xB9101B20),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: emerald.withOpacity(.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Operating Mode', style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(.65))),
          const SizedBox(width: 9),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('System')),
              ButtonSegment(value: true, label: Text('Interactive')),
            ],
            selected: {interactive},
            onSelectionChanged: (value) => setState(() => interactive = value.first),
            showSelectedIcon: false,
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 9)),
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8, vertical: 5)),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _navigation({required bool rail, bool compact = false}) {
    if (rail) {
      final navItems = [0, 1, 2, 3, 4];
      return Container(
        width: compact ? 58 : 78,
        margin: EdgeInsets.fromLTRB(compact ? 5 : 12, 12, compact ? 3 : 10, 12),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xC9101B20),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: emerald.withOpacity(.20)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...navItems.map((i) => _navButton(i, true)),
            const Spacer(),
            _navButton(5, true),
          ],
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: emerald.withOpacity(.18))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(sections.length, (i) => _navButton(i, false)),
      ),
    );
  }

  Widget _navButton(int i, bool rail) => IconButton(
    tooltip: sections[i],
    onPressed: () => setState(() => selected = i),
    icon: Icon(icons[i], color: selected == i ? emerald : Colors.white54, size: rail ? 21 : 20),
    style: IconButton.styleFrom(
      backgroundColor: selected == i ? emerald.withOpacity(.13) : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: EdgeInsets.zero,
    ),
  );

  Widget _innerTopBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(
      children: [
        const Icon(Icons.blur_on_rounded, color: cyan, size: 27),
        const SizedBox(width: 9),
        const Text('NOVA AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2)),
        const Spacer(),
        IconButton(tooltip: 'Sound', onPressed: () => setState(() => sound = !sound), icon: Icon(sound ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: cyan)),
        IconButton(tooltip: 'Home', onPressed: () => setState(() => selected = 0), icon: const Icon(Icons.home_outlined, color: cyan)),
      ],
    ),
  );

  Widget _selectedPage() => switch (selected) {
    1 => const NovaAgentPage(),
    2 => const NovaChatPage(),
    4 => const NovaDevicesPage(),
    5 => const NovaSettingsPage(),
    6 => const NovaStudioPage(),
    _ => _sectionPage(),
  };

  Widget _sectionPage() => Padding(
    padding: const EdgeInsets.all(22),
    child: _panelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(sections[selected], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(_sectionDescription(), style: const TextStyle(color: Colors.white70, height: 1.5)),
          const SizedBox(height: 18),
          const Text('Foundation module', style: TextStyle(color: cyan, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('This screen is the starting point. Live AI, voice, permissions and device integrations will be connected in later development stages.', style: TextStyle(color: Colors.white54)),
        ],
      ),
    ),
  );

  String _sectionDescription() => switch (selected) {
    3 => 'Daily utilities, media controls and reminders.',
    _ => 'Welcome to NOVA AI.',
  };

  Widget _panelCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel.withOpacity(.92), borderRadius: BorderRadius.circular(18), border: Border.all(color: emerald.withOpacity(.16))),
    child: child,
  );

  Widget _statusPill(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(30), border: Border.all(color: emerald.withOpacity(.35))),
    child: Text(label, style: const TextStyle(color: emerald, fontSize: 9, letterSpacing: 1)),
  );
}

class _NovaStagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .52, size.height * .48);
    final shortest = size.shortestSide;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 4; i++) {
      final radius = shortest * (.18 + i * .075);
      ringPaint.color = (i.isEven ? cyan : emerald).withOpacity(.10 - i * .012);
      canvas.drawOval(Rect.fromCenter(center: center, width: radius * 1.28, height: radius * .42), ringPaint);
    }
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [emerald.withOpacity(.10), cyan.withOpacity(.035), Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: shortest * .48));
    canvas.drawCircle(center, shortest * .48, glow);

    final line = Paint()
      ..color = cyan.withOpacity(.07)
      ..strokeWidth = 1;
    for (var i = 0; i < 7; i++) {
      final y = size.height * (.18 + i * .105);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(covariant _NovaStagePainter oldDelegate) => false;
}
