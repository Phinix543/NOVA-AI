import 'dart:math' as math;
import 'package:flutter/material.dart';

enum AurevaSkin { original, azureMint, emeraldArmor, gtRacing, gtAcademy, cyberStreet, azureFeather, forestEmerald }

/// Outfit-specific rig contract. Each outfit receives its own rig identity;
/// final mesh weights and deformation are supplied with the imported character assets.
class AurevaOutfitRigProfile {
  const AurevaOutfitRigProfile({
    required this.id,
    required this.clothingLayer,
    required this.bones,
    this.secondaryMotion = false,
  });

  final String id;
  final String clothingLayer;
  final List<String> bones;
  final bool secondaryMotion;
}

extension AurevaSkinRig on AurevaSkin {
  AurevaOutfitRigProfile get outfitRig => switch (this) {
    AurevaSkin.original => const AurevaOutfitRigProfile(
      id: 'rig_nova_signature_v1', clothingLayer: 'signature_outfit',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'upper_arm_l', 'upper_arm_r', 'forearm_l', 'forearm_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r', 'knee_l', 'knee_r'],
    ),
    AurevaSkin.azureMint => const AurevaOutfitRigProfile(
      id: 'rig_azure_mint_v1', clothingLayer: 'azure_mint_dress',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'upper_arm_l', 'upper_arm_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r', 'skirt_l', 'skirt_r'],
      secondaryMotion: true,
    ),
    AurevaSkin.emeraldArmor => const AurevaOutfitRigProfile(
      id: 'rig_emerald_mecha_v1', clothingLayer: 'mecha_armor',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'arm_guard_l', 'arm_guard_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r', 'knee_l', 'knee_r', 'shin_l', 'shin_r'],
    ),
    AurevaSkin.gtRacing => const AurevaOutfitRigProfile(
      id: 'rig_gt_racing_v1', clothingLayer: 'gt_racing_suit',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'upper_arm_l', 'upper_arm_r', 'forearm_l', 'forearm_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r', 'knee_l', 'knee_r'],
    ),
    AurevaSkin.gtAcademy => const AurevaOutfitRigProfile(
      id: 'rig_gt_academy_v1', clothingLayer: 'gt_academy_uniform',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'upper_arm_l', 'upper_arm_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r', 'skirt_l', 'skirt_r'],
      secondaryMotion: true,
    ),
    AurevaSkin.cyberStreet => const AurevaOutfitRigProfile(
      id: 'rig_cyber_street_v1', clothingLayer: 'cyber_streetwear',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'upper_arm_l', 'upper_arm_r', 'forearm_l', 'forearm_r', 'jacket_l', 'jacket_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r'],
      secondaryMotion: true,
    ),
    AurevaSkin.azureFeather => const AurevaOutfitRigProfile(
      id: 'rig_azure_feather_v1', clothingLayer: 'feather_layered_dress',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'upper_arm_l', 'upper_arm_r', 'forearm_l', 'forearm_r', 'feather_l', 'feather_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r', 'coat_tail_l', 'coat_tail_r'],
      secondaryMotion: true,
    ),
    AurevaSkin.forestEmerald => const AurevaOutfitRigProfile(
      id: 'rig_forest_emerald_v1', clothingLayer: 'forest_emerald_regalia',
      bones: ['root', 'spine', 'chest', 'shoulder_l', 'shoulder_r', 'upper_arm_l', 'upper_arm_r', 'forearm_l', 'forearm_r', 'hair_back_l', 'hair_back_r', 'hip_l', 'hip_r', 'thigh_l', 'thigh_r', 'coat_tail_l', 'coat_tail_r'],
      secondaryMotion: true,
    ),
  };
}

extension AurevaSkinLabel on AurevaSkin {
  String get label => switch (this) {
    AurevaSkin.original => 'Original',
    AurevaSkin.azureMint => 'Azure Mint',
    AurevaSkin.emeraldArmor => 'Emerald Armor',
    AurevaSkin.gtRacing => 'GT Racing',
    AurevaSkin.gtAcademy => 'GT Academy',
    AurevaSkin.cyberStreet => 'Cyber Street',
    AurevaSkin.azureFeather => 'Azure Feather',
    AurevaSkin.forestEmerald => 'Forest Emerald',
  };
}

/// Lightweight animated 2D AUREVA illustration. The skin enum is the hook for
/// replacing these vector previews with the user's final layered character art.
class AurevaCharacter extends StatefulWidget {
  const AurevaCharacter({
    super.key,
    this.width = 190,
    this.height = 230,
    this.skin = AurevaSkin.original,
    this.compact = false,
  });

  final double width;
  final double height;
  final AurevaSkin skin;
  final bool compact;

  @override
  State<AurevaCharacter> createState() => _AurevaCharacterState();
}

class _AurevaCharacterState extends State<AurevaCharacter>
    with SingleTickerProviderStateMixin {
  String _reaction = 'normal';
  int _tapCount = 0;
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  )..repeat();

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  void _reactToTouch() {
    _tapCount++;
    setState(() => _reaction = _tapCount.isOdd ? 'happy' : 'wink');
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _reaction = 'normal');
    });
  }

  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _reactToTouch,
    child: AnimatedBuilder(
      animation: _idle,
      builder: (context, _) => CustomPaint(
        size: Size(widget.width, widget.height),
        painter: _AurevaPainter(_idle.value, widget.skin, _reaction),
      ),
    ),
  );
}

class _AurevaPainter extends CustomPainter {
  _AurevaPainter(this.phase, this.skin, this.reaction);
  final double phase;
  final AurevaSkin skin;
  final String reaction;

  static const cyan = Color(0xFF35E6E8);
  static const skinTone = Color(0xFFFFDCCF);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 220, size.height / 270);
    canvas.save();
    canvas.translate((size.width - 220 * scale) / 2,
        (size.height - 270 * scale) / 2);
    canvas.scale(scale);

    final bob = math.sin(phase * math.pi * 2) * 2.0;
    final blink = _blinkAmount(phase);
    final forest = skin == AurevaSkin.forestEmerald;
    final longHair = skin == AurevaSkin.azureMint || forest;
    final armor = skin == AurevaSkin.emeraldArmor;
    final racing = skin == AurevaSkin.gtRacing;
    final academy = skin == AurevaSkin.gtAcademy;
    final street = skin == AurevaSkin.cyberStreet;
    final feather = skin == AurevaSkin.azureFeather;
    final hasSecondaryMotion = skin.outfitRig.secondaryMotion;
    final hairSway = hasSecondaryMotion ? math.sin(phase * math.pi * 2) * .025 : 0.0;
    final hair = skin == AurevaSkin.azureMint || feather || forest
        ? const Color(0xFFDDE8F4)
        : armor ? const Color(0xFF063E3B) : const Color(0xFF075B4D);
    final hairShade = skin == AurevaSkin.azureMint || feather || forest
        ? const Color(0xFF9DB8C9)
        : armor ? const Color(0xFF021F26) : const Color(0xFF04362F);
    final hairTip = skin == AurevaSkin.azureMint || feather
        ? const Color(0xFF28E5C2)
        : forest ? const Color(0xFF16B85D) : const Color(0xFF16C9A5);
    final outfit = armor || longHair || academy || feather || forest ? const Color(0xFFECF6F5)
        : racing || street ? const Color(0xFF101A20) : const Color(0xFF111E25);
    final trim = Paint()..color = hairTip..style = PaintingStyle.stroke..strokeWidth = 2.2;

    final aura = Paint()
      ..shader = RadialGradient(colors: [
        hairTip.withOpacity(.28), const Color(0x2222C9D5), const Color(0x0010A88B)
      ]).createShader(Rect.fromCircle(center: const Offset(110, 126), radius: 112));
    canvas.drawCircle(const Offset(110, 126), 112, aura);
    final orbit = Paint()..color = hairTip.withOpacity(.48)
      ..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawOval(Rect.fromCenter(center: const Offset(110, 128), width: 190, height: 238), orbit);

    canvas.save();
    canvas.translate(0, bob);

    // Long flowing hair for Azure Mint; compact layered silhouette for other skins.
    final backHair = Path()
      ..moveTo(48, 112)
      ..cubicTo(34, 48, 63, 16, 111, 18)
      ..cubicTo(168, 17, 188, 57, 174, 118)
      ..cubicTo(longHair ? 207 : 183, longHair ? 190 : 166,
          longHair ? 195 : 169, longHair ? 244 : 197,
          longHair ? 178 : 154, longHair ? 251 : 205)
      ..cubicTo(151, longHair ? 262 : 214, 70, longHair ? 261 : 213, 48, longHair ? 193 : 184)
      ..close();
    canvas.save();
    canvas.translate(110, 130);
    canvas.rotate(hairSway * .55);
    canvas.translate(-110, -130);
    _fill(canvas, backHair, hair);
    _shadow(canvas, backHair, hairTip.withOpacity(.45), 12);
    canvas.restore();

    // Torso, shoulders and clean futuristic collar.
    final body = Path()
      ..moveTo(82, 157)..lineTo(81, 181)
      ..cubicTo(52, 185, 35, 202, 28, 246)
      ..lineTo(192, 246)
      ..cubicTo(184, 202, 166, 185, 139, 181)
      ..lineTo(138, 157)..close();
    _fill(canvas, body, outfit);
    final chest = Path()
      ..moveTo(77, 180)..lineTo(110, 211)..lineTo(143, 180)
      ..lineTo(132, 172)..lineTo(88, 172)..close();
    _fill(canvas, chest, armor || longHair ? const Color(0xFF172B31) : const Color(0xFF071014));
    canvas.drawLine(const Offset(78, 181), const Offset(110, 211), trim);
    canvas.drawLine(const Offset(142, 181), const Offset(110, 211), trim);
    if (armor || racing || academy || street) {
      final shoulder = Paint()..color = const Color(0xFF21D9D2);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(25, 192, 32, 19), const Radius.circular(7)), shoulder);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(163, 192, 32, 19), const Radius.circular(7)), shoulder);
      canvas.drawLine(const Offset(42, 211), const Offset(55, 232), trim);
      canvas.drawLine(const Offset(178, 211), const Offset(165, 232), trim);
    }

    // Face.
    canvas.drawOval(const Rect.fromLTWH(55, 56, 18, 31), Paint()..color = skinTone);
    canvas.drawOval(const Rect.fromLTWH(147, 56, 18, 31), Paint()..color = skinTone);
    final face = Path()
      ..moveTo(62, 61)..cubicTo(61, 34, 83, 28, 110, 28)
      ..cubicTo(140, 28, 160, 44, 158, 79)
      ..cubicTo(157, 121, 137, 153, 110, 157)
      ..cubicTo(82, 153, 63, 119, 62, 82)..close();
    _fill(canvas, face, skinTone);
    final blush = Paint()..color = const Color(0x44F28F9B);
    canvas.drawOval(const Rect.fromLTWH(67, 106, 26, 10), blush);
    canvas.drawOval(const Rect.fromLTWH(127, 106, 26, 10), blush);

    // Fringe and side locks; each skin has its own silhouette and palette.
    final fringe = Path()
      ..moveTo(47, 95)..cubicTo(39, 43, 65, 14, 111, 16)
      ..cubicTo(158, 15, 183, 47, 174, 96)
      ..cubicTo(157, 88, 148, 76, 143, 62)
      ..cubicTo(127, 82, 104, 83, 89, 68)
      ..cubicTo(77, 86, 62, 94, 47, 95)..close();
    _fill(canvas, fringe, hairShade);
    final leftLock = Path()
      ..moveTo(53, 75)..cubicTo(longHair ? 30 : 40, 130, 48, longHair ? 213 : 161, longHair ? 24 : 67, longHair ? 245 : 188)
      ..cubicTo(79, longHair ? 205 : 151, 69, 111, 78, 82)..close();
    final rightLock = Path()
      ..moveTo(151, 70)..cubicTo(longHair ? 190 : 179, 120, longHair ? 190 : 176, longHair ? 212 : 159, longHair ? 197 : 154, longHair ? 245 : 188)
      ..cubicTo(141, longHair ? 203 : 151, 154, 109, 139, 81)..close();
    canvas.save();
    canvas.translate(58, 92);
    canvas.rotate(hairSway);
    canvas.translate(-58, -92);
    _fill(canvas, leftLock, hair);
    canvas.restore();
    canvas.save();
    canvas.translate(152, 92);
    canvas.rotate(-hairSway);
    canvas.translate(-152, -92);
    _fill(canvas, rightLock, hair);
    canvas.restore();
    final highlights = Paint()..color = hairTip..style = PaintingStyle.stroke
      ..strokeWidth = 3..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(62, 55)..quadraticBezierTo(50, 119, longHair ? 39 : 64, longHair ? 220 : 151), highlights);
    canvas.drawPath(Path()..moveTo(158, 58)..quadraticBezierTo(171, 119, longHair ? 181 : 156, longHair ? 220 : 151), highlights);
    canvas.drawPath(Path()..moveTo(91, 28)..quadraticBezierTo(119, 18, 145, 37), highlights..strokeWidth = 2);

    // Horn-like cyan accents on Azure Mint, clip motif on Original, tech fins on Armor.
    if (longHair) {
      final horn = Path()..moveTo(68, 45)..lineTo(77, 8)..lineTo(91, 43)..close();
      final horn2 = Path()..moveTo(130, 43)..lineTo(145, 8)..lineTo(153, 48)..close();
      _fill(canvas, horn, hairTip);
      _fill(canvas, horn2, hairTip);
    } else if (armor || racing || academy || street || forest) {
      final fin = Path()..moveTo(55, 74)..lineTo(35, 91)..lineTo(54, 107)..close();
      final fin2 = Path()..moveTo(165, 74)..lineTo(185, 91)..lineTo(166, 107)..close();
      _fill(canvas, fin, const Color(0xFF21D9D2));
      _fill(canvas, fin2, const Color(0xFF21D9D2));
    } else {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(145, 39, 24, 8), const Radius.circular(4)), Paint()..color = cyan);
    }

    // Expressive teal eyes with periodic blink.
    final eyeHeight = reaction == 'wink' ? 2.0 : reaction == 'happy' ? 9.0 : 13 * (1 - blink * .92);
    final eye = Paint()..color = const Color(0xFF078E83);
    canvas.drawOval(Rect.fromCenter(center: const Offset(88, 94), width: 17, height: math.max(1.2, eyeHeight)), eye);
    canvas.drawOval(Rect.fromCenter(center: const Offset(132, 94), width: 17, height: math.max(1.2, eyeHeight)), eye);
    if (reaction == 'wink') {
      canvas.drawLine(const Offset(79, 94), const Offset(97, 94), Paint()..color = hairShade..strokeWidth = 2.4..strokeCap = StrokeCap.round);
    }
    if (blink < .75) {
      final shine = Paint()..color = Colors.white.withOpacity(1 - blink);
      canvas.drawCircle(const Offset(91, 91), 2.7, shine);
      canvas.drawCircle(const Offset(135, 91), 2.7, shine);
    }
    final brow = Paint()..color = hairShade..strokeWidth = 2.5..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(78, 79), const Offset(96, 77), brow);
    canvas.drawLine(const Offset(124, 77), const Offset(142, 79), brow);
    final smile = Path()..moveTo(101, 121)..quadraticBezierTo(110, reaction == 'happy' ? 136 : 129, 120, 121);
    canvas.drawPath(smile, Paint()..color = const Color(0xFFB86D72)
      ..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round);

    if (feather) {
      final wingL = Path()..moveTo(48, 174)..lineTo(17, 204)..lineTo(34, 238)..lineTo(66, 204)..close();
      final wingR = Path()..moveTo(172, 174)..lineTo(203, 204)..lineTo(186, 238)..lineTo(154, 204)..close();
      _fill(canvas, wingL, const Color(0xFFDCEAF5));
      _fill(canvas, wingR, const Color(0xFFDCEAF5));
      canvas.drawPath(wingL, trim..strokeWidth = 1.5);
      canvas.drawPath(wingR, trim..strokeWidth = 1.5);
    }
    if (forest) {
      final crest = Path()..moveTo(96, 20)..lineTo(110, 2)..lineTo(124, 20)..lineTo(119, 38)..lineTo(101, 38)..close();
      _fill(canvas, crest, const Color(0xFF16B85D));
    }

    // Jacket seams and luminous details.
    canvas.drawLine(const Offset(43, 235), const Offset(75, 197), trim);
    canvas.drawLine(const Offset(177, 235), const Offset(145, 197), trim);
    canvas.drawCircle(const Offset(110, 231), 4, Paint()..color = cyan);
    if (racing) {
      final badge = Paint()..color = cyan;
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(119, 184, 24, 11), const Radius.circular(3)), badge);
      canvas.drawLine(const Offset(110, 174), const Offset(110, 240), trim);
    }
    if (academy) {
      final tie = Path()..moveTo(104, 178)..lineTo(116, 178)..lineTo(114, 210)..lineTo(110, 216)..lineTo(106, 210)..close();
      _fill(canvas, tie, const Color(0xFFB92842));
      canvas.drawLine(const Offset(47, 236), const Offset(173, 236), trim);
    }
    if (street) {
      final jacket = Paint()..color = const Color(0xFF050B10);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(22, 192, 32, 49), const Radius.circular(9)), jacket);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(166, 192, 32, 49), const Radius.circular(9)), jacket);
      canvas.drawLine(const Offset(37, 201), const Offset(48, 232), trim);
      canvas.drawLine(const Offset(183, 201), const Offset(172, 232), trim);
    }
    canvas.restore();
    canvas.restore();
  }

  double _blinkAmount(double t) {
    final p = (t * 3) % 1;
    return p < .055 ? math.sin((p / .055) * math.pi) : 0;
  }

  void _fill(Canvas canvas, Path path, Color color) =>
      canvas.drawPath(path, Paint()..color = color);
  void _shadow(Canvas canvas, Path path, Color color, double blur) {
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke
      ..strokeWidth = 2..maskFilter = MaskFilter.blur(BlurStyle.normal, blur));
  }

  @override
  bool shouldRepaint(covariant _AurevaPainter old) =>
      old.phase != phase || old.skin != skin || old.reaction != reaction;
}
