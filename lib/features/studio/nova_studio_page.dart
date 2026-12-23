import 'package:flutter/material.dart';
import '../../widgets/nova_character.dart';

const _green = Color(0xFF00D68F);
const _cyan = Color(0xFF00D9E8);
const _panel = Color(0xFF101B20);

class NovaStudioPage extends StatefulWidget {
  const NovaStudioPage({super.key});

  @override
  State<NovaStudioPage> createState() => _NovaStudioPageState();
}

class _NovaStudioPageState extends State<NovaStudioPage> {
  NovaSkin skin = NovaSkin.original;
  String expression = 'Normal';
  String hair = 'Default';
  String outfit = 'Signature';

  static const expressions = ['Normal', 'Happy', 'Thinking', 'Wink'];
  static const hairStyles = ['Default', 'Layered Bob', 'High Ponytail', 'Twin Tail', 'Medium Wolf Cut', 'Half-Up Hair', 'Long Hime Cut'];
  static const outfits = ['Signature', 'GT Racing', 'GT Academy', 'Cyber Street', 'Mecha Armor'];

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
        const Text('Pilih skin karakter NOVA. Karakter utama tetap tersedia.', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 16),
        Container(
          height: 330,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _cyan.withOpacity(.3)),
            gradient: const RadialGradient(center: Alignment(.1, -.3), radius: 1.1,
              colors: [Color(0xFF17453F), Color(0xFF0A171C), Color(0xFF050B0F)]),
          ),
          child: Stack(children: [
            Positioned(top: 14, right: 14, child: _pill('CHARACTER PREVIEW')),
            Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              NovaCharacter(width: 190, height: 235, skin: skin),
              Text(skin.label.toUpperCase(), style: const TextStyle(
                color: _cyan, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2)),
              const SizedBox(height: 4),
              Text('$hair • $outfit • $expression',
                style: const TextStyle(color: Colors.white60, fontSize: 10)),
            ])),
          ]),
        ),
        const SizedBox(height: 18),
        _sectionTitle('CHARACTER SKINS'),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _skinCard(NovaSkin.original, 'Original NOVA', 'Signature'),
          _skinCard(NovaSkin.azureMint, 'Azure Mint', 'Silver / mint'),
          _skinCard(NovaSkin.emeraldArmor, 'Emerald Mecha', 'Armor'),
          _skinCard(NovaSkin.gtRacing, 'GT Racing', 'Racing suit'),
          _skinCard(NovaSkin.gtAcademy, 'GT Academy', 'Uniform'),
          _skinCard(NovaSkin.cyberStreet, 'Cyber Street', 'Oversized jacket'),
          _skinCard(NovaSkin.azureFeather, 'Azure Feather', 'White / mint feather'),
          _skinCard(NovaSkin.forestEmerald, 'Forest Emerald', 'Silver / forest green'),
        ]),
        const SizedBox(height: 14),
        _rigPanel(),
        const SizedBox(height: 18),
        _group('Hair style', hairStyles, hair, (v) => setState(() => hair = v)),
        _group('Outfit style', outfits, outfit, (v) => setState(() => outfit = v)),
        _group('Expression', expressions, expression, (v) => setState(() => expression = v)),
        const Padding(
          padding: EdgeInsets.only(top: 4, bottom: 16),
          child: Text('Preview saat ini masih ilustrasi vektor 2D. Profil rig tiap outfit sudah dipisahkan; mesh, skinning weights, dan animasi final akan dipasang bersama aset karakter ber-rig.',
            style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.45)),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) => Text(text,
    style: const TextStyle(color: _green, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6));

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(30),
      border: Border.all(color: _green.withOpacity(.4))),
    child: Text(text, style: const TextStyle(color: _green, fontSize: 9, letterSpacing: 1)));

  Widget _skinCard(NovaSkin value, String title, String subtitle) {
    final selected = skin == value;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => skin = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
        decoration: BoxDecoration(
          color: selected ? _green.withOpacity(.13) : _panel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? _green : Colors.white12, width: selected ? 1.4 : 1),
        ),
        child: Column(children: [
          Icon(value == NovaSkin.azureMint ? Icons.auto_awesome
            : value == NovaSkin.emeraldArmor ? Icons.shield_moon_outlined
            : value == NovaSkin.gtRacing ? Icons.speed_rounded
            : value == NovaSkin.gtAcademy ? Icons.school_rounded
            : value == NovaSkin.cyberStreet ? Icons.bolt_rounded
            : value == NovaSkin.azureFeather ? Icons.air_rounded
            : value == NovaSkin.forestEmerald ? Icons.forest_rounded : Icons.person_outline,
            color: selected ? _cyan : Colors.white60, size: 22),
          const SizedBox(height: 7),
          Text(title, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800,
              color: selected ? _green : Colors.white)),
          const SizedBox(height: 3),
          Text(subtitle, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 8, color: Colors.white54)),
        ]),
      ),
    );
  }

  Widget _rigPanel() {
    final rig = skin.outfitRig;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cyan.withOpacity(.22)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.accessibility_new_rounded, color: _cyan, size: 18),
          SizedBox(width: 8),
          Text('OUTFIT RIG PROFILE', style: TextStyle(
            color: _cyan, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
        ]),
        const SizedBox(height: 8),
        Text(rig.id, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Clothing layer: ${rig.clothingLayer}',
          style: const TextStyle(color: Colors.white60, fontSize: 11)),
        Text('${rig.bones.length} rig joints • independent outfit profile',
          style: const TextStyle(color: Colors.white60, fontSize: 11)),
        if (rig.secondaryMotion)
          const Text('Secondary motion profile: enabled',
            style: TextStyle(color: _green, fontSize: 10)),
        const SizedBox(height: 8),
        const Text('Rig profile ini adalah kontrak untuk aset outfit. Skinning weights, mesh, dan uji deformasi final harus dipasang saat aset karakter ber-rig diimpor.',
          style: TextStyle(color: Colors.white54, fontSize: 10, height: 1.4)),
      ]),
    );
  }

  Widget _group(String title, List<String> choices, String selected,
      ValueChanged<String> onSelected) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _green.withOpacity(.16))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: choices.map((choice) => ChoiceChip(
        label: Text(choice), selected: choice == selected,
        onSelected: (_) => onSelected(choice),
        selectedColor: _green.withOpacity(.22),
        side: BorderSide(color: choice == selected ? _green : Colors.white12),
        labelStyle: TextStyle(color: choice == selected ? _green : Colors.white70, fontSize: 12),
      )).toList()),
    ]),
  );
}
