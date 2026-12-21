import 'package:flutter/material.dart';

const Color settingsGreen = Color(0xFF00D68F);
const Color settingsCyan = Color(0xFF00D9E8);
const Color settingsPanel = Color(0xFF101B20);

class NovaSettingsPage extends StatefulWidget {
  const NovaSettingsPage({super.key});

  @override
  State<NovaSettingsPage> createState() => _NovaSettingsPageState();
}

class _NovaSettingsPageState extends State<NovaSettingsPage> {
  double voiceVolume = 0.8;
  double musicVolume = 0.55;
  String orientation = 'Auto';
  bool liveWallpaper = false;
  bool dynamicIsland = false;
  bool notifications = false;
  bool syncTasks = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Row(children: [
          Icon(Icons.settings_rounded, color: settingsCyan),
          SizedBox(width: 10),
          Text('Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        const Text('Atur pengalaman NOVA di perangkat ini.', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 18),
        _section('Sound', Icons.volume_up_rounded, [
          _slider('Voice volume', voiceVolume, (v) => setState(() => voiceVolume = v)),
          _slider('Music volume', musicVolume, (v) => setState(() => musicVolume = v)),
        ]),
        _section('Screen', Icons.display_settings_rounded, [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Text('Orientation', style: TextStyle(fontWeight: FontWeight.w600)),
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
              onSelectionChanged: (value) => setState(() => orientation = value.first),
              showSelectedIcon: false,
            ),
          ),
          _switch('Dynamic Island', 'Floating NOVA panel (permission required later)', dynamicIsland,
            (v) => setState(() => dynamicIsland = v)),
          _switch('Live Wallpaper', 'Use NOVA as device wallpaper (service not connected)', liveWallpaper,
            (v) => setState(() => liveWallpaper = v)),
        ]),
        _section('Devices & Privacy', Icons.shield_outlined, [
          _switch('Notification sync', 'Share selected notifications with paired devices', notifications,
            (v) => setState(() => notifications = v)),
          _switch('Task sync', 'Sync NOVA task status between paired devices', syncTasks,
            (v) => setState(() => syncTasks = v)),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Text(
              'Pairing and system permissions are not active yet. These switches currently store only this screen session and do not access device data.',
              style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.45),
            ),
          ),
        ]),
        _section('About', Icons.info_outline, const [
          ListTile(
            dense: true,
            title: Text('NOVA AI'),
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
