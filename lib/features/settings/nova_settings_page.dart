import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io' show Platform;
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/nova_language.dart';
import 'nova_ai_connection_card.dart';

const Color settingsGreen = Color(0xFF00D68F);
const Color settingsCyan = Color(0xFF00D9E8);
const Color settingsPanel = Color(0xFF101B20);

class AurevaSettingsPage extends StatefulWidget {
  const AurevaSettingsPage({super.key});

  @override
  State<AurevaSettingsPage> createState() => _AurevaSettingsPageState();
}

class _AurevaSettingsPageState extends State<AurevaSettingsPage> {
  double voiceVolume = 0.8;
  double musicVolume = 0.55;
  double voiceSpeed = 1.0;
  double voicePitch = 1.0;
  String voiceStyle = 'Cozy';
  String voiceModel = 'AUREVA Voice Profile';
  String orientation = 'Auto';
  bool liveWallpaper = false;
  bool dynamicIsland = false;
  bool notifications = false;
  bool syncTasks = true;
  bool launcherEnabled = false;
  bool _settingsLoaded = false;
  String languageCode = 'id';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      languageCode = prefs.getString('nova_language') ?? 'id';
      voiceVolume = prefs.getDouble('nova_voice_volume') ?? voiceVolume;
      musicVolume = prefs.getDouble('nova_music_volume') ?? musicVolume;
      voiceSpeed = prefs.getDouble('aureva_voice_speed') ?? voiceSpeed;
      voicePitch = prefs.getDouble('aureva_voice_pitch') ?? voicePitch;
      voiceStyle = prefs.getString('aureva_voice_style') ?? voiceStyle;
      voiceModel = prefs.getString('aureva_voice_model') ?? voiceModel;
      orientation = prefs.getString('nova_orientation') ?? orientation;
      liveWallpaper = prefs.getBool('nova_live_wallpaper') ?? liveWallpaper;
      dynamicIsland = prefs.getBool('nova_dynamic_island') ?? dynamicIsland;
      notifications = prefs.getBool('nova_notification_sync') ?? notifications;
      syncTasks = prefs.getBool('nova_task_sync') ?? syncTasks;
      launcherEnabled = prefs.getBool('aureva_launcher_enabled') ?? launcherEnabled;
      _settingsLoaded = true;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('nova_voice_volume', voiceVolume);
    await prefs.setDouble('nova_music_volume', musicVolume);
    await prefs.setDouble('aureva_voice_speed', voiceSpeed);
    await prefs.setDouble('aureva_voice_pitch', voicePitch);
    await prefs.setString('aureva_voice_style', voiceStyle);
    await prefs.setString('aureva_voice_model', voiceModel);
    await prefs.setString('nova_orientation', orientation);
    await prefs.setBool('nova_live_wallpaper', liveWallpaper);
    await prefs.setBool('nova_dynamic_island', dynamicIsland);
    await prefs.setBool('nova_notification_sync', notifications);
    await prefs.setBool('nova_task_sync', syncTasks);
    await prefs.setBool('aureva_launcher_enabled', launcherEnabled);
  }


  static const _islandChannel = MethodChannel('nova/dynamic_island');
  static const _launcherChannel = MethodChannel('nova/launcher');

  Future<void> _toggleLauncher(bool enabled) async {
    if (!Platform.isAndroid) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AUREVA Launcher Android hanya tersedia pada perangkat Android.')),
      );
      return;
    }
    try {
      await _launcherChannel.invokeMethod('setLauncherEnabled', {'enabled': enabled});
      _update(() => launcherEnabled = enabled);
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat mengubah status launcher: ${e.message ?? e.code}')),
      );
    }
  }

  Future<void> _openLauncherSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _launcherChannel.invokeMethod('openHomeSettings');
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pengaturan launcher tidak dapat dibuka: ${e.message ?? e.code}')),
      );
    }
  }

  Future<void> _toggleDynamicIsland(bool enabled) async {
    if (!Platform.isAndroid) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dynamic Island mengambang tersedia pada Android.')),
      );
      return;
    }
    try {
      if (enabled) {
        final allowed = await _islandChannel.invokeMethod<bool>('hasOverlayPermission') ?? false;
        if (!allowed) {
          await _islandChannel.invokeMethod('requestOverlayPermission');
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izinkan AUREVA tampil di atas aplikasi lain, kembali ke sini, lalu aktifkan lagi.')),
          );
          return;
        }
        await _islandChannel.invokeMethod('startIsland');
      } else {
        await _islandChannel.invokeMethod('stopIsland');
      }
      _update(() => dynamicIsland = enabled);
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dynamic Island belum dapat dijalankan: ${e.message ?? e.code}')),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dynamic Island gagal diaktifkan: $e')),
      );
    }
  }

  void _update(VoidCallback change) {
    setState(change);
    _saveSettings();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(children: [
          const Icon(Icons.settings_rounded, color: settingsCyan),
          const SizedBox(width: 10),
          Text(novaText(context, 'Pengaturan', 'Settings'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        Text(novaText(context, 'Atur pengalaman AUREVA di perangkat ini.', 'Customize your AUREVA experience on this device.'), style: const TextStyle(color: Colors.white54)),
        if (!_settingsLoaded) const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: 18),
        _section(novaText(context, 'Bahasa', 'Language'), Icons.translate_rounded, [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(novaText(context, 'Bahasa aplikasi', 'App language'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(novaText(context, 'Pilih bahasa untuk antarmuka AUREVA.',
                    'Choose the language used by AUREVA.'),
                  style: const TextStyle(color: Colors.white54, fontSize: 11)),
              ])),
              const SizedBox(width: 10),
              DropdownButton<String>(
                value: languageCode,
                items: const [
                  DropdownMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (value) async {
                  if (value == null) return;
                  setState(() => languageCode = value);
                  await setAurevaLanguage(value);
                },
              ),
            ]),
          ),
        ]),
        _section(novaText(context, 'AI Provider', 'AI Provider'), Icons.hub_rounded, const [
          AurevaAiConnectionCard(),
        ]),
        _section(novaText(context, 'Suara AUREVA', 'AUREVA Voice'), Icons.record_voice_over_rounded, [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Text('Satu identitas suara untuk berbagai model TTS. Model yang tidak mendukung referensi suara mungkin memiliki hasil kemiripan berbeda.',
              style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: DropdownButtonFormField<String>(
              value: voiceModel,
              decoration: const InputDecoration(labelText: 'Profil / model suara'),
              items: const [
                DropdownMenuItem(value: 'AUREVA Voice Profile', child: Text('AUREVA Voice Profile')),
                DropdownMenuItem(value: 'Provider default (fallback)', child: Text('Provider default (fallback)')),
              ],
              onChanged: (v) { if (v != null) _update(() => voiceModel = v); },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: DropdownButtonFormField<String>(
              value: voiceStyle,
              decoration: const InputDecoration(labelText: 'Gaya ekspresi'),
              items: const [
                DropdownMenuItem(value: 'Cozy', child: Text('Cozy')),
                DropdownMenuItem(value: 'Playful', child: Text('Playful')),
                DropdownMenuItem(value: 'Stray', child: Text('Stray')),
                DropdownMenuItem(value: 'Energetic', child: Text('Energetic')),
                DropdownMenuItem(value: 'Motivational', child: Text('Motivational')),
                DropdownMenuItem(value: 'Bonus', child: Text('Bonus')),
                DropdownMenuItem(value: 'Auto', child: Text('Otomatis')),
              ],
              onChanged: (v) { if (v != null) _update(() => voiceStyle = v); },
            ),
          ),
          _slider('Kecepatan bicara', (voiceSpeed - 0.7) / 0.9, (v) => _update(() => voiceSpeed = 0.7 + v * 0.9)),
          _slider('Tinggi nada', (voicePitch - 0.7) / 0.9, (v) => _update(() => voicePitch = 0.7 + v * 0.9)),
          _slider(novaText(context, 'Volume suara', 'Voice volume'), voiceVolume, (v) => _update(() => voiceVolume = v)),
          _slider(novaText(context, 'Volume musik', 'Music volume'), musicVolume, (v) => _update(() => musicVolume = v)),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 4, 14, 14),
            child: Text('Preferensi tersimpan. Penyamaan suara lintas model memerlukan adapter TTS dan pengujian pada setiap provider.',
              style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
          ),
        ]),
        _section('AUREVA Launcher', Icons.home_work_rounded, [
          _switch(
            'Aktifkan AUREVA Launcher',
            'Izinkan AUREVA muncul sebagai pilihan aplikasi Home Android.',
            launcherEnabled,
            _toggleLauncher,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: Platform.isAndroid ? _openLauncherSettings : null,
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Pilih sebagai Launcher Default'),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Text(
              'Setelah diaktifkan, pilih AUREVA pada pengaturan aplikasi Home Android. Anda dapat kembali ke launcher sebelumnya kapan saja melalui pengaturan sistem.',
              style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.45),
            ),
          ),
        ]),
        _section(novaText(context, 'Layar', 'Screen'), Icons.display_settings_rounded, [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Text(novaText(context, 'Orientasi', 'Orientation'),
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Auto', label: Text('Auto')),
                ButtonSegment(value: 'Portrait', label: Text('Portrait')),
                ButtonSegment(value: 'Landscape', label: Text('Landscape')),
              ],
              selected: {orientation},
              onSelectionChanged: (value) => _update(() => orientation = value.first),
              showSelectedIcon: false,
            ),
          ),
          _switch('Dynamic Island',
            novaText(context, 'Panel AUREVA mengambang di atas aplikasi lain', 'Floating AUREVA panel over other apps'),
            dynamicIsland, _toggleDynamicIsland),
          _switch(novaText(context, 'Wallpaper hidup', 'Live Wallpaper'),
            novaText(context, 'Gunakan AUREVA sebagai wallpaper (layanan belum terhubung)', 'Use AUREVA as device wallpaper (service not connected)'),
            liveWallpaper, (v) => _update(() => liveWallpaper = v)),
        ]),
        _section(novaText(context, 'Perangkat & Privasi', 'Devices & Privacy'), Icons.shield_outlined, [
          _switch(novaText(context, 'Sinkronisasi notifikasi', 'Notification sync'),
            novaText(context, 'Bagikan notifikasi terpilih ke perangkat yang dipasangkan', 'Share selected notifications with paired devices'),
            notifications, (v) => _update(() => notifications = v)),
          _switch(novaText(context, 'Sinkronisasi tugas', 'Task sync'),
            novaText(context, 'Sinkronkan status tugas AUREVA antarperangkat', 'Sync AUREVA task status between paired devices'),
            syncTasks, (v) => _update(() => syncTasks = v)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Text(novaText(context,
              'Dynamic Island memerlukan izin tampil di atas aplikasi lain. Pairing perangkat masih dalam pengembangan.',
              'Dynamic Island requires display-over-other-apps permission. Device pairing is still in development.'),
              style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.45)),
          ),
        ]),
        _section(novaText(context, 'Tentang', 'About'), Icons.info_outline, const [
          ListTile(
            dense: true,
            title: Text('AUREVA AI'),
            subtitle: Text('Foundation 0.2.1 • Android & Windows 11'),
            trailing: Icon(Icons.blur_on_rounded, color: settingsCyan),
          ),
        ]),
      ],
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: settingsPanel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: settingsGreen.withOpacity(.17)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          child: Row(children: [
            Icon(icon, color: settingsGreen, size: 19),
            const SizedBox(width: 9),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
        ),
        ...children,
      ]),
    );
  }

  Widget _slider(String label, double value, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(label)),
          Text('${(value * 100).round()}%', style: const TextStyle(color: settingsCyan, fontSize: 12)),
        ]),
        Slider(value: value, onChanged: onChanged, activeColor: settingsGreen),
      ]),
    );
  }

  Widget _switch(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: settingsGreen,
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
    );
  }
}
