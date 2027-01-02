import 'package:flutter/material.dart';

const _green = Color(0xFF00D68F);
const _cyan = Color(0xFF00D9E8);
const _panel = Color(0xFF101B20);

class AurevaDevicesPage extends StatefulWidget {
  const AurevaDevicesPage({super.key});

  @override
  State<AurevaDevicesPage> createState() => _AurevaDevicesPageState();
}

class _AurevaDevicesPageState extends State<AurevaDevicesPage> {
  bool pairingStarted = false;
  bool syncTasks = true;
  bool syncNotifications = false;
  bool syncSettings = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Row(children: [
          Icon(Icons.devices_rounded, color: _cyan),
          SizedBox(width: 10),
          Text('Device Center', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        const Text('Satu ekosistem AUREVA untuk Android dan Windows 11.', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 18),
        _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.phonelink_setup_rounded, color: _green),
            SizedBox(width: 9),
            Text('Pair a device', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          const Text('Hubungkan ponsel dan laptop menggunakan QR atau kode sekali pakai. Pairing sungguhan memerlukan layanan aman dan belum diaktifkan pada build ini.',
            style: TextStyle(color: Colors.white60, height: 1.45, fontSize: 12)),
          const SizedBox(height: 14),
          if (!pairingStarted)
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: () => setState(() => pairingStarted = true),
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: const Text('Mulai pairing (pratinjau)'),
              style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.black),
            ))
          else ...[
            Container(width: double.infinity, padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(14)),
              child: const Column(children: [
                Icon(Icons.qr_code_2_rounded, size: 76, color: _cyan),
                SizedBox(height: 8),
                Text('PAIRING PREVIEW', style: TextStyle(color: _cyan, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
                SizedBox(height: 5),
                Text('Kode dan QR belum aktif', style: TextStyle(color: Colors.white70)),
              ])),
            Align(alignment: Alignment.centerRight, child: TextButton(
              onPressed: () => setState(() => pairingStarted = false),
              child: const Text('Tutup pratinjau'),
            )),
          ],
        ])),
        const SizedBox(height: 14),
        _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Sync preferences', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          SwitchListTile(contentPadding: EdgeInsets.zero, value: syncTasks,
            onChanged: (v) => setState(() => syncTasks = v), activeColor: _green,
            title: const Text('Agent tasks'), subtitle: const Text('Task status across paired devices')),
          SwitchListTile(contentPadding: EdgeInsets.zero, value: syncSettings,
            onChanged: (v) => setState(() => syncSettings = v), activeColor: _green,
            title: const Text('Selected settings'), subtitle: const Text('Sync approved AUREVA preferences')),
          SwitchListTile(contentPadding: EdgeInsets.zero, value: syncNotifications,
            onChanged: (v) => setState(() => syncNotifications = v), activeColor: _green,
            title: const Text('Notifications'), subtitle: const Text('Requires notification access and pairing')),
        ])),
        const SizedBox(height: 14),
        _card(child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.cloud_off_rounded, color: Colors.orange),
          SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Offline handoff', style: TextStyle(fontWeight: FontWeight.w800)),
            SizedBox(height: 5),
            Text('Target design: queue approved events while a device is offline, then deliver after it reconnects. A powered-off device cannot receive live updates. Secure queue service is not connected yet.',
              style: TextStyle(color: Colors.white60, height: 1.45, fontSize: 12)),
          ])),
        ])),
        const Padding(padding: EdgeInsets.only(top: 12),
          child: Text('This screen is a functional local preview only. No device is paired, no QR is issued, and no notifications or files are transferred.',
            style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.45))),
      ],
    );
  }

  Widget _card({required Widget child}) => Material(
    color: _panel,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _green.withOpacity(.17)),
      ),
      child: child,
    ),
  );
}
