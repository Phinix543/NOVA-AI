import 'package:flutter/material.dart';

const _green = Color(0xFF00D68F);
const _cyan = Color(0xFF00D9E8);
const _panel = Color(0xFF101B20);

class NovaStudioPage extends StatefulWidget {
  const NovaStudioPage({super.key});

  @override
  State<NovaStudioPage> createState() => _NovaStudioPageState();
}

class _NovaStudioPageState extends State<NovaStudioPage> {
  String hair = 'Layered Bob';
  String outfit = 'Gaming Streetwear';
  String expression = 'Normal';

  static const hairs = ['Layered Bob', 'High Ponytail', 'Twin Tail', 'Long Hime Cut', 'Medium Wolf Cut', 'Half-Up Hair'];
  static const outfits = ['Gaming Streetwear', 'GT Academy', 'Black Tech Suit'];
  static const expressions = ['Normal', 'Happy', 'Thinking', 'Wink', 'Pout'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Row(children: [
          Icon(Icons.checkroom_rounded, color: _cyan),
          SizedBox(width: 10),
          Text('NOVA Dress Up', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        const Text('Atur gaya karakter NOVA. Model resmi tetap dipertahankan.', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 18),
        Container(
          height: 260,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _cyan.withOpacity(.25)),
            gradient: const RadialGradient(center: Alignment(.1, -.3), radius: 1.1,
              colors: [Color(0xFF1A4941), Color(0xFF0B191E), Color(0xFF070D11)]),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 112, height: 112,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _green.withOpacity(.4)),
                gradient: RadialGradient(colors: [_green.withOpacity(.25), Colors.transparent])),
              child: const Icon(Icons.face_3_rounded, size: 76, color: Color(0xFF9AEBD7))),
            const SizedBox(height: 10),
            const Text('NOVA', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, letterSpacing: 4)),
            Text('$hair • $outfit', key: const ValueKey('nova-style-summary'),
              style: const TextStyle(color: _cyan, fontSize: 12)),
            Text('Expression: $expression', style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 18),
        _group('Hair Style', hairs, hair, (v) => setState(() => hair = v)),
        _group('Outfit', outfits, outfit, (v) => setState(() => outfit = v)),
        _group('Expression', expressions, expression, (v) => setState(() => expression = v)),
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('Pilihan gaya saat ini disimpan selama aplikasi berjalan. Tampilan karakter masih memakai placeholder; aset karakter resmi dan animasi akan dipasang pada tahap integrasi aset.',
            style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.45)),
        ),
      ],
    );
  }

  Widget _group(String title, List<String> choices, String selected, ValueChanged<String> onSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _green.withOpacity(.16))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: choices.map((choice) => ChoiceChip(
          label: Text(choice),
          selected: choice == selected,
          onSelected: (_) => onSelected(choice),
          selectedColor: _green.withOpacity(.22),
          side: BorderSide(color: choice == selected ? _green : Colors.white12),
          labelStyle: TextStyle(color: choice == selected ? _green : Colors.white70, fontSize: 12),
        )).toList()),
      ]),
    );
  }
}
