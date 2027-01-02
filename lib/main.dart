import 'features/settings/nova_settings_page.dart';
import 'features/care/nova_care_page.dart';
import 'features/agent/nova_agent_page.dart';
import 'features/chat/nova_chat_page.dart';
import 'features/devices/nova_devices_page.dart';
import 'features/studio/nova_studio_page.dart';
import 'features/memory/nova_memory_page.dart';
import 'features/focus/aureva_focus_page.dart';
import 'features/game/aureva_game_learning_page.dart';
import 'features/voice/aureva_voice_assistant_page.dart';
import 'widgets/nova_character.dart';
import 'widgets/aureva_home_dashboard.dart';
import 'widgets/aureva_windows_hud.dart';
import 'widgets/nova_loading_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/nova_language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadAurevaLanguage();
  runApp(const AurevaApp());
}

const Color emerald = Color(0xFF00D68F);
const Color cyan = Color(0xFF00D9E8);
const Color panel = Color(0xFF101B20);

class AurevaApp extends StatelessWidget {
  const AurevaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: novaLocale,
      builder: (context, locale, _) => MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('id'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        title: 'AUREVA AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF050B0F),
          colorScheme: ColorScheme.fromSeed(seedColor: emerald, brightness: Brightness.dark),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const AurevaLoadingPage(destination: AurevaHome()),
      ),
    );
  }
}

class AurevaHome extends StatefulWidget {
  const AurevaHome({super.key});

  @override
  State<AurevaHome> createState() => _AurevaHomeState();
}

class _AurevaHomeState extends State<AurevaHome> with SingleTickerProviderStateMixin {
  int selected = 0;
  late final AnimationController _breathController;
  late final Animation<double> _breath;
  bool interactive = true;
  bool sound = true;
  bool launcherMode = false;
  List<String> get sections => [novaText(context, 'Beranda', 'Home'), 'Agent', 'Chat', 'Live', novaText(context, 'Perangkat', 'Devices'), novaText(context, 'Pengaturan', 'Settings'), 'Dress Up', novaText(context, 'Memori', 'Memory'), 'Care', 'Focus', 'Game Learning', 'Voice Assistant'];
  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
    _breath = Tween<double>(begin: -3.0, end: 3.0).animate(CurvedAnimation(parent: _breathController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  final List<IconData> icons = [
    Icons.home_rounded, Icons.auto_awesome, Icons.forum_rounded,
    Icons.bolt_rounded, Icons.devices_rounded, Icons.settings_rounded, Icons.checkroom_rounded, Icons.psychology_alt_rounded, Icons.favorite_rounded, Icons.timer_rounded, Icons.sports_esports_rounded, Icons.mic_rounded,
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
            if (wide && selected != 11) _navigation(rail: true),
            Expanded(
              child: Column(children: [
                if (selected != 11) _topBar(),
                Expanded(child: selected == 11 ? AurevaVoiceAssistantPage(onNavigate: (index) => setState(() => selected = index)) : selected == 0 ? _home(wide) : selected == 1 ? const AurevaAgentPage() : selected == 2 ? const AurevaChatPage() : selected == 4 ? const AurevaDevicesPage() : selected == 5 ? const AurevaSettingsPage() : selected == 6 ? const AurevaStudioPage() : selected == 7 ? const AurevaMemoryPage() : selected == 8 ? const AurevaCarePage() : selected == 9 ? const AurevaFocusPage() : selected == 10 ? const AurevaGameLearningPage() : _sectionPage()),
                if (!wide && selected != 11) _navigation(rail: false),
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
      const Text('AUREVA AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2)),
      const Spacer(),
      IconButton(
        tooltip: launcherMode ? 'Kembali ke Home Page' : 'Buka Launcher Mode',
        onPressed: () => setState(() { launcherMode = !launcherMode; selected = 0; }),
        icon: Icon(launcherMode ? Icons.home_rounded : Icons.dashboard_customize_rounded,
          color: cyan)),
      IconButton(tooltip: novaText(context, 'Suara', 'Sound'), onPressed: () => setState(() => sound = !sound),
        icon: Icon(sound ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: cyan)),
      IconButton(tooltip: novaText(context, 'Pengaturan', 'Settings'), onPressed: () => setState(() => selected = 5),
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(mainAxisSize: MainAxisSize.min,
          children: List.generate(sections.length, (i) => _navButton(i, false))),
      ),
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

  Widget _home(bool wide) {
    if (defaultTargetPlatform == TargetPlatform.windows || launcherMode) {
      return AurevaWindowsHud(
        onNavigate: (index) => setState(() => selected = index),
      );
    }
    return AurevaHomeDashboard(
      onNavigate: (index) => setState(() => selected = index),
      interactive: interactive,
      onInteractiveChanged: (value) => setState(() => interactive = value),
    );
  }

  Widget _welcomeStrip(bool compact) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(novaText(context, 'SELAMAT DATANG KEMBALI', 'WELCOME BACK'), style: TextStyle(color: cyan.withOpacity(.75), fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(novaText(context, 'Duniamu bersama AUREVA.', 'Your world, with AUREVA.'), style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -.4)),
    ])),
    _statusPill('APP READY'),
  ]);

  Widget _systemOverview(bool compact) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: panel.withOpacity(.72),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: cyan.withOpacity(.14)),
    ),
    child: Row(children: [
      Expanded(child: _overviewItem(Icons.layers_rounded, 'APP STATE', defaultTargetPlatform == TargetPlatform.windows ? 'Windows Desktop' : 'Android App')),
      Container(width: 1, height: 34, color: Colors.white12),
      Expanded(child: _overviewItem(Icons.link_off_rounded, 'DEVICE LINK', 'Not paired')),
      Container(width: 1, height: 34, color: Colors.white12),
      Expanded(child: _overviewItem(Icons.timer_outlined, 'FOCUS', 'Ready to open')),
    ]),
  );

  Widget _overviewItem(IconData icon, String title, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 7),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: cyan, size: 14),
        const SizedBox(width: 5),
        Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white.withOpacity(.48), fontSize: 8, letterSpacing: .7, fontWeight: FontWeight.w800))),
      ]),
      const SizedBox(height: 5),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
    ]),
  );

  // A full companion stage: AUREVA is the visual focus, with floating actions
  // and a lower identity/control strip rather than a boxed side-menu layout.
  Widget _characterPanel({required bool wide}) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: cyan.withOpacity(.24)),
      gradient: const RadialGradient(center: Alignment(0, -.35), radius: 1.05,
        colors: [Color(0xFF17483F), Color(0xFF0B2427), Color(0xFF061015)]),
      boxShadow: [BoxShadow(color: emerald.withOpacity(.12), blurRadius: 32, spreadRadius: 1)],
    ),
    child: Stack(children: [
      Positioned(left: -70, top: 90, child: _glowOrb(190, emerald.withOpacity(.08))),
      Positioned(right: -60, top: -65, child: _glowOrb(220, cyan.withOpacity(.08))),
      Positioned(left: 0, right: 0, top: 24, child: Column(children: [
        Text(novaText(context, 'ASISTEN AI PRIBADIMU', 'YOUR AI COMPANION'), style: TextStyle(color: Colors.white.withOpacity(.46), fontSize: 9, letterSpacing: 2.5)),
        const SizedBox(height: 7),
        const Text('AUREVA', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: 5)),
      ])),
      // Character is painted first; floating controls are layered above it
      // so they remain visible and tappable on narrow phone layouts.
      Positioned.fill(
        top: 70, bottom: 78,
        child: Center(child: AnimatedBuilder(
          animation: _breath,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, _breath.value),
            child: child,
          ),
          child: FittedBox(fit: BoxFit.contain,
            child: const AurevaCharacter(width: 285, height: 340)),
        )),
      ),
      Positioned(left: 12, top: 90, child: Column(children: [
        _floatingAction(1, Icons.auto_awesome_rounded, 'Agent'),
        const SizedBox(height: 12),
        _floatingAction(2, Icons.forum_rounded, 'Chat'),
        const SizedBox(height: 12),
        _floatingAction(3, Icons.graphic_eq_rounded, 'Live'),
      ])),
      Positioned(right: 12, top: 90, child: Column(children: [
        Tooltip(message: 'Dress Up', child: InkWell(
          onTap: () => setState(() => selected = 6),
          borderRadius: BorderRadius.circular(22),
          child: Container(width: 54, height: 58,
            decoration: BoxDecoration(color: Colors.black.withOpacity(.28), borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cyan.withOpacity(.35))),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.checkroom_rounded, color: cyan, size: 22),
              SizedBox(height: 3),
              Text('STYLE', style: TextStyle(fontSize: 8, letterSpacing: 1, fontWeight: FontWeight.w800)),
            ]),
          ),
        )),
        const SizedBox(height: 12),
        _floatingAction(4, Icons.devices_rounded, 'Devices'),
        const SizedBox(height: 12),
        _floatingAction(9, Icons.timer_rounded, 'Focus'),
      ])),
      Positioned(left: 16, right: 16, bottom: 14, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(color: Colors.black.withOpacity(.30), borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(.10))),
        child: Row(children: [
          Container(width: 7, height: 7, decoration: const BoxDecoration(color: emerald, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(interactive ? 'INTERACTIVE MODE' : 'SYSTEM MODE',
              style: const TextStyle(color: cyan, fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(novaText(context, 'Ketuk AUREVA untuk memulai percakapan', 'Tap AUREVA to start a conversation'),
              style: TextStyle(color: Colors.white.withOpacity(.62), fontSize: 10)),
          ])),
          Icon(Icons.graphic_eq_rounded, color: emerald.withOpacity(.9), size: 20),
        ]),
      )),
    ]),
  );

  Widget _glowOrb(double size, Color color) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 65, spreadRadius: 22)]));

  Widget _floatingAction(int index, IconData icon, String label) => Tooltip(
    message: label,
    child: InkWell(onTap: () => setState(() => selected = index),
      borderRadius: BorderRadius.circular(18),
      child: Container(width: 48, height: 48,
        decoration: BoxDecoration(color: Colors.black.withOpacity(.28), borderRadius: BorderRadius.circular(17),
          border: Border.all(color: Colors.white.withOpacity(.13))),
        child: Icon(icon, color: selected == index ? emerald : Colors.white70, size: 21)),
    ),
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

  Widget _homeControls({required bool wide}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _panelCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(novaText(context, 'Mode Operasi', 'Operating Mode'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
        Icon(Icons.tune_rounded, color: cyan.withOpacity(.8), size: 18),
      ]),
      const SizedBox(height: 12),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, icon: const Icon(Icons.settings_suggest_rounded), label: Text(novaText(context, 'Sistem', 'System'))),
          ButtonSegment(value: true, icon: const Icon(Icons.face_retouching_natural), label: Text(novaText(context, 'Interaktif', 'Interactive'))),
        ],
        selected: {interactive},
        onSelectionChanged: (v) => setState(() => interactive = v.first),
        showSelectedIcon: false,
        expandedInsets: EdgeInsets.zero,
      ),
    ])),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: Text(novaText(context, 'AKSES CEPAT', 'QUICK ACCESS'), style: TextStyle(fontSize: 10, color: cyan, letterSpacing: 2, fontWeight: FontWeight.w800))),
      Text('5 MODULES', style: TextStyle(fontSize: 9, color: Colors.white.withOpacity(.38), letterSpacing: 1)),
    ]),
    const SizedBox(height: 9),
    GridView.count(
      crossAxisCount: wide ? 4 : 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: wide ? 1.55 : 1.9,
      children: [
        _feature('AUREVA Care', Icons.favorite_outline, 'Routines & reminders', 8),
        _feature('Technology', Icons.memory_rounded, 'Device insights', 4),
        _feature('AUREVA Live', Icons.graphic_eq_rounded, 'Daily utilities', 3),
        _feature('Game Assistant', Icons.sports_esports_rounded, 'Learn & coach', 10),
        _feature('Focus Center', Icons.timer_rounded, 'Pomodoro & stopwatch', 9),
      ],
    ),
    const SizedBox(height: 12),
    _panelCard(child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: cyan.withOpacity(.10), borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.devices_other_rounded, color: cyan)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(novaText(context, 'Hubungkan perangkat', 'Connect your devices'), style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(novaText(context, 'Pasangkan ponsel dan laptop Windows', 'Pair your phone and Windows laptop'), style: const TextStyle(fontSize: 11, color: Colors.white54)),
      ])),
      IconButton(tooltip: 'Open Device Center', onPressed: () => setState(() => selected = 4),
        icon: const Icon(Icons.arrow_forward_rounded, color: emerald)),
    ])),
  ]);

  Widget _feature(String title, IconData icon, String subtitle, int destination) => InkWell(
    onTap: () => setState(() => selected = destination),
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
    6 => 'Customize AUREVA hair style, outfit and expressions.',
    7 => 'Lihat, tambah, dan hapus memori yang disimpan secara lokal. Memori belum otomatis dipakai oleh AI.',
    9 => 'Pomodoro dan stopwatch lokal untuk membantu sesi fokus.',
    10 => 'Belajar dari catatan gameplay dan tautan video, menyimpan strategi, serta menyiapkan konteks untuk Game Coach.',
    _ => 'Welcome to AUREVA AI.',
  };
}
