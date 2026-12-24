import 'features/settings/nova_settings_page.dart';
import 'features/agent/nova_agent_page.dart';
import 'features/chat/nova_chat_page.dart';
import 'features/devices/nova_devices_page.dart';
import 'features/studio/nova_studio_page.dart';
import 'widgets/nova_character.dart';
import 'package:flutter/material.dart';

void main() => runApp(const NovaApp());

const Color emerald = Color(0xFF00D68F);
const Color cyan = Color(0xFF00D9E8);
const Color panel = Color(0xFF101B20);

class NovaApp extends StatelessWidget {
  const NovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOVA AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050B0F),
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
    Icons.home_rounded, Icons.auto_awesome, Icons.forum_rounded,
    Icons.bolt_rounded, Icons.devices_rounded, Icons.settings_rounded, Icons.checkroom_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.15, -0.35), radius: 1.2,
            colors: [Color(0xFF12342F), Color(0xFF09151A), Color(0xFF050B0F)],
          ),
        ),
        child: SafeArea(
          child: Row(children: [
            if (wide) _navigation(rail: true),
            Expanded(
              child: Column(children: [
                _topBar(),
                Expanded(child: selected == 0 ? _home(wide) : selected == 1 ? const NovaAgentPage() : selected == 2 ? const NovaChatPage() : selected == 4 ? const NovaDevicesPage() : selected == 5 ? const NovaSettingsPage() : selected == 6 ? const NovaStudioPage() : _sectionPage()),
                if (!wide) _navigation(rail: false),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(children: [
      const Icon(Icons.blur_on_rounded, color: cyan, size: 27),
      const SizedBox(width: 9),
      const Text('NOVA AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2)),
      const Spacer(),
      IconButton(tooltip: 'Sound', onPressed: () => setState(() => sound = !sound),
        icon: Icon(sound ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: cyan)),
      IconButton(tooltip: 'Settings', onPressed: () => setState(() => selected = 5),
        icon: const Icon(Icons.settings_outlined, color: cyan)),
    ]),
  );

  Widget _navigation({required bool rail}) {
    if (rail) {
      return Container(
        width: 82, margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: panel.withOpacity(.85), borderRadius: BorderRadius.circular(24),
          border: Border.all(color: emerald.withOpacity(.2))),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            ...List.generate(sections.length, (i) => _navButton(i, true)),
            const Padding(padding: EdgeInsets.all(16), child: Icon(Icons.wifi_tethering, color: emerald)),
          ],
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 12), padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: emerald.withOpacity(.18))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(sections.length, (i) => _navButton(i, false))),
    );
  }

  Widget _navButton(int i, bool rail) => IconButton(
    tooltip: sections[i],
    onPressed: () => setState(() => selected = i),
    icon: Icon(icons[i], color: selected == i ? emerald : Colors.white54),
    style: IconButton.styleFrom(
      backgroundColor: selected == i ? emerald.withOpacity(.12) : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );

  Widget _home(bool wide) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
    child: wide
      ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 6, child: _characterPanel(wide: true)),
          const SizedBox(width: 14),
          Expanded(flex: 4, child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 8),
            child: _homeControls(wide: true),
          )),
        ])
      : ListView(padding: EdgeInsets.zero, children: [
          SizedBox(height: 410, child: _characterPanel(wide: false)),
          const SizedBox(height: 12),
          _homeControls(wide: false),
        ]),
  );

  // Mora-inspired companion stage: character in the center, quick navigation
  // on the left and Dress Up on the right, while keeping NOVA's own identity.
  Widget _characterPanel({required bool wide}) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: cyan.withOpacity(.25)),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xCC16433B), Color(0xCC0A1B20), Color(0xEE050B0F)]),
      boxShadow: [BoxShadow(color: emerald.withOpacity(.08), blurRadius: 28, spreadRadius: 1)],
    ),
    child: Stack(children: [
      Positioned(top: -55, right: -30, child: Container(
        width: 190, height: 190,
        decoration: BoxDecoration(shape: BoxShape.circle, color: cyan.withOpacity(.045)),
      )),
      Positioned(top: 16, left: 16, child: Row(children: [
        const Icon(Icons.circle, color: emerald, size: 8),
        const SizedBox(width: 7),
        _statusPill('NOVA ONLINE'),
      ])),
      Positioned(top: 18, right: 18, child: Text(
        'NOVA / COMPANION',
        style: TextStyle(color: Colors.white.withOpacity(.42), fontSize: 9, letterSpacing: 1.5),
      )),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 54, 8, 12),
        child: Row(children: [
          SizedBox(width: wide ? 62 : 48, child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _quickNav(1, Icons.auto_awesome_rounded, 'Agent'),
              const SizedBox(height: 12),
              _quickNav(2, Icons.forum_rounded, 'Chat'),
              const SizedBox(height: 12),
              _quickNav(3, Icons.graphic_eq_rounded, 'Live'),
              const SizedBox(height: 12),
              _quickNav(4, Icons.devices_rounded, 'Devices'),
            ],
          )),
          Expanded(child: Center(child: FittedBox(
            fit: BoxFit.contain,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const NovaCharacter(width: 220, height: 265),
              const SizedBox(height: 2),
              const Text('N O V A', style: TextStyle(
                fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 3.5)),
              const SizedBox(height: 5),
              Text(interactive ? 'Interactive Mode' : 'System Mode',
                style: const TextStyle(color: cyan, fontSize: 11, letterSpacing: 1.1)),
              const SizedBox(height: 7),
              Text('Your personal AI Agent',
                style: TextStyle(color: Colors.white.withOpacity(.55), fontSize: 10)),
            ]),
          ))),
          SizedBox(width: wide ? 76 : 58, child: Center(child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => setState(() => selected = 6),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: wide ? 18 : 13, horizontal: 8),
              decoration: BoxDecoration(
                color: emerald.withOpacity(.10),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: emerald.withOpacity(.32)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.checkroom_rounded, color: cyan, size: 24),
                const SizedBox(height: 7),
                Text('DRESS\nUP', textAlign: TextAlign.center,
                  style: TextStyle(color: emerald, fontSize: wide ? 10 : 8,
                    fontWeight: FontWeight.w900, letterSpacing: 1)),
              ]),
            ),
          ))),
        ]),
      ),
      Positioned(bottom: 10, left: 0, right: 0, child: Center(
        child: Text('TAP NOVA TO INTERACT',
          style: TextStyle(color: Colors.white.withOpacity(.28), fontSize: 8, letterSpacing: 1.8)),
      )),
    ]),
  );

  Widget _quickNav(int index, IconData icon, String label) => Tooltip(
    message: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => setState(() => selected = index),
      child: Container(
        width: 40, height: 42,
        decoration: BoxDecoration(
          color: selected == index ? emerald.withOpacity(.18) : Colors.black.withOpacity(.20),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: selected == index ? emerald.withOpacity(.55) : Colors.white12),
        ),
        child: Icon(icon, size: 19, color: selected == index ? emerald : Colors.white70),
      ),
    ),
  );

  Widget _homeControls({required bool wide}) => Column(mainAxisSize: MainAxisSize.min, children: [
    _panelCard(child: wide
      ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Operating Mode', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('System')),
              ButtonSegment(value: true, label: Text('Interactive')),
            ],
            selected: {interactive},
            onSelectionChanged: (v) => setState(() => interactive = v.first),
            showSelectedIcon: false,
          ),
        ])
      : Row(children: [
      const Expanded(child: Text('Operating Mode', style: TextStyle(fontWeight: FontWeight.w700))),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('System')),
          ButtonSegment(value: true, label: Text('Interactive')),
        ],
        selected: {interactive},
        onSelectionChanged: (v) => setState(() => interactive = v.first),
        showSelectedIcon: false,
      ),
    ])),
    const SizedBox(height: 10),
    GridView.count(
      crossAxisCount: wide ? 1 : 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.15,
      children: [
        _feature('NOVA Care', Icons.favorite_outline, 'Wellbeing tools'),
        _feature('Technology', Icons.memory_rounded, 'Device insights'),
        _feature('NOVA Live', Icons.graphic_eq_rounded, 'Daily utilities'),
        _feature('Game Assistant', Icons.center_focus_strong, 'Display tools'),
      ],
    ),
    const SizedBox(height: 10),
    _panelCard(child: Row(children: [
      const Icon(Icons.devices_other, color: cyan),
      const SizedBox(width: 10),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Device pairing', style: TextStyle(fontWeight: FontWeight.w700)),
        Text('Connect Android and Windows', style: TextStyle(fontSize: 12, color: Colors.white54)),
      ])),
      IconButton(tooltip: 'Open Device Center', onPressed: () => setState(() => selected = 4), icon: const Icon(Icons.chevron_right, color: emerald)),
    ])),
  ]);

  Widget _feature(String title, IconData icon, String subtitle) => InkWell(
    onTap: () => setState(() => selected = title == 'NOVA Live' ? 3 : 1),
    borderRadius: BorderRadius.circular(18),
    child: _panelCard(child: Row(children: [
      Icon(icon, color: emerald, size: 25), const SizedBox(width: 9),
      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.white54))])),
    ])),
  );

  Widget _panelCard({required Widget child}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel.withOpacity(.92), borderRadius: BorderRadius.circular(18),
      border: Border.all(color: emerald.withOpacity(.16))),
    child: child,
  );

  Widget _statusPill(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(30),
      border: Border.all(color: emerald.withOpacity(.35))),
    child: Text(label, style: const TextStyle(color: emerald, fontSize: 10, letterSpacing: 1)),
  );

  Widget _sectionPage() => Padding(
    padding: const EdgeInsets.all(22),
    child: _panelCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(sections[selected], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Text(_sectionDescription(), style: const TextStyle(color: Colors.white70, height: 1.5)),
      const SizedBox(height: 18),
      const Text('Foundation module', style: TextStyle(color: cyan, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      const Text('This screen is the starting point. Live AI, voice, permissions and device integrations will be connected in later development stages.',
        style: TextStyle(color: Colors.white54)),
    ])),
  );

  String _sectionDescription() => switch (selected) {
    1 => 'Agent workspace for planning tasks, reviewing actions and tracking progress.',
    2 => 'Bahasa Indonesia chat and voice assistant workspace.',
    3 => 'Daily utilities, media controls and reminders.',
    4 => 'Pair your Android phone and Windows laptop with approval-based synchronization.',
    5 => 'Manage appearance, sound, orientation, privacy and platform permissions.',
    6 => 'Customize NOVA hair style, outfit and expressions.',
    _ => 'Welcome to NOVA AI.',
  };
}
