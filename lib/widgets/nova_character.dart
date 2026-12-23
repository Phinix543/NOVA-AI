import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated 2D NOVA portrait. The painter is intentionally self-contained so
/// the official user-supplied character artwork can replace it later without
/// changing the surrounding home-screen layout.
class NovaCharacter extends StatefulWidget {
  const NovaCharacter({super.key, this.width = 190, this.height = 210});

  final double width;
  final double height;

  @override
  State<NovaCharacter> createState() => _NovaCharacterState();
}

class _NovaCharacterState extends State<NovaCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _idle,
        builder: (context, _) => CustomPaint(
          size: Size(widget.width, widget.height),
          painter: _NovaPainter(_idle.value),
        ),
      );
}

class _NovaPainter extends CustomPainter {
  _NovaPainter(this.phase);
  final double phase;

  static const ink = Color(0xFF071319);
  static const hair = Color(0xFF075B4D);
  static const hairLight = Color(0xFF16A88B);
  static const cyan = Color(0xFF35E6E8);
  static const skin = Color(0xFFFFD7C9);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 220, size.height / 250);
    canvas.save();
    canvas.translate((size.width - 220 * scale) / 2,
        (size.height - 250 * scale) / 2);
    canvas.scale(scale);

    final bob = math.sin(phase * math.pi * 2) * 2.3;
    final blink = _blinkAmount(phase);

    // Soft cyan/emerald aura and orbital rings.
    final aura = Paint()
      ..shader = const RadialGradient(colors: [
        Color(0x5536E8C2), Color(0x2222C9D5), Color(0x0010A88B)
      ]).createShader(const Rect.fromCircle(center: Offset(110, 119), radius: 108));
    canvas.drawCircle(const Offset(110, 119), 108, aura);
    final orbit = Paint()
      ..color = const Color(0x6634DCC8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawOval(const Rect.fromCenter(center: const Offset(110, 119),
        width: 194, height: 222), orbit);
    canvas.drawOval(Rect.fromCenter(center: Offset(110, 119),
        width: 176 + bob, height: 205 - bob), orbit..color = const Color(0x3335E6E8));

    canvas.save();
    canvas.translate(0, bob);

    // Back hair silhouette.
    final backHair = Path()
      ..moveTo(47, 111)
      ..cubicTo(38, 58, 63, 25, 111, 24)
      ..cubicTo(166, 21, 187, 61, 177, 126)
      ..lineTo(166, 205)
      ..cubicTo(151, 220, 68, 221, 52, 199)
      ..close();
    _fill(canvas, backHair, hair);
    _shadow(canvas, backHair, const Color(0x8834E6C7), 13);

    // Neck and shoulders.
    final body = Path()
      ..moveTo(83, 158)..lineTo(82, 179)
      ..cubicTo(55, 184, 36, 196, 29, 225)
      ..lineTo(191, 225)
      ..cubicTo(183, 194, 164, 184, 138, 179)
      ..lineTo(137, 158)..close();
    _fill(canvas, body, const Color(0xFF111E25));
    final collar = Path()
      ..moveTo(78, 181)..lineTo(110, 207)..lineTo(143, 181)
      ..lineTo(132, 174)..lineTo(88, 174)..close();
    _fill(canvas, collar, const Color(0xFF071014));
    final trim = Paint()..color = cyan..style = PaintingStyle.stroke..strokeWidth = 2;
    canvas.drawLine(const Offset(78, 182), const Offset(110, 207), trim);
    canvas.drawLine(const Offset(143, 182), const Offset(110, 207), trim);

    // Face and ears.
    canvas.drawOval(const Rect.fromLTWH(56, 57, 18, 30), Paint()..color = skin);
    canvas.drawOval(const Rect.fromLTWH(146, 57, 18, 30), Paint()..color = skin);
    final face = Path()
      ..moveTo(62, 61)
      ..cubicTo(61, 34, 83, 29, 110, 29)
      ..cubicTo(140, 29, 160, 44, 158, 78)
      ..cubicTo(157, 120, 137, 153, 110, 157)
      ..cubicTo(82, 153, 63, 119, 62, 82)..close();
    _fill(canvas, face, skin);

    // Face shading.
    final cheek = Paint()..color = const Color(0x44F28F9B);
    canvas.drawOval(const Rect.fromLTWH(67, 104, 27, 12), cheek);
    canvas.drawOval(const Rect.fromLTWH(127, 104, 27, 12), cheek);

    // Hair fringe, layered bob and teal highlights.
    final fringe = Path()
      ..moveTo(48, 94)
      ..cubicTo(40, 45, 65, 15, 111, 17)
      ..cubicTo(158, 16, 183, 47, 174, 97)
      ..cubicTo(158, 88, 149, 77, 144, 63)
      ..cubicTo(128, 82, 105, 84, 89, 69)
      ..cubicTo(78, 86, 64, 94, 48, 94)..close();
    _fill(canvas, fringe, const Color(0xFF06483F));
    final lock = Path()
      ..moveTo(53, 78)..cubicTo(41, 123, 51, 168, 67, 184)
      ..cubicTo(72, 151, 69, 115, 78, 83)..close();
    _fill(canvas, lock, hair);
    final rightLock = Path()
      ..moveTo(151, 69)..cubicTo(178, 98, 175, 155, 155, 184)
      ..cubicTo(151, 147, 155, 108, 139, 81)..close();
    _fill(canvas, rightLock, hair);
    final highlight = Paint()
      ..color = const Color(0xFF20C9A5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(62, 56)..quadraticBezierTo(53, 103, 64, 145), highlight);
    canvas.drawPath(Path()..moveTo(158, 60)..quadraticBezierTo(171, 105, 158, 145), highlight);
    canvas.drawPath(Path()..moveTo(91, 28)..quadraticBezierTo(119, 18, 145, 37), highlight..strokeWidth = 2);

    // Cyan hair clip.
    final clip = RRect.fromRectAndRadius(const Rect.fromLTWH(145, 39, 24, 8), const Radius.circular(4));
    canvas.save();
    canvas.rotate(.25);
    canvas.translate(-3, 0);
    canvas.drawRRect(clip, Paint()..color = cyan);
    canvas.restore();

    // Eyes blink subtly; eye color remains teal.
    final eyeY = 94.0;
    final eyeHeight = 13 * (1 - blink * .92);
    final eyePaint = Paint()..color = const Color(0xFF087E78);
    canvas.drawOval(Rect.fromCenter(center: Offset(88, eyeY), width: 17, height: math.max(1.2, eyeHeight)), eyePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(132, eyeY), width: 17, height: math.max(1.2, eyeHeight)), eyePaint);
    if (blink < .75) {
      final shine = Paint()..color = Colors.white.withOpacity(1 - blink);
      canvas.drawCircle(const Offset(91, 91), 2.7, shine);
      canvas.drawCircle(const Offset(135, 91), 2.7, shine);
    }
    final brow = Paint()..color = const Color(0xFF075448)..strokeWidth = 2.5..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(78, 79), const Offset(96, 77), brow);
    canvas.drawLine(const Offset(124, 77), const Offset(142, 79), brow);

    // Small friendly smile.
    final smile = Path()
      ..moveTo(101, 121)
      ..quadraticBezierTo(110, 129, 120, 121);
    canvas.drawPath(smile, Paint()..color = const Color(0xFFB86D72)
      ..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round);

    // Jacket seams and shoulder accents.
    final seam = Paint()..color = const Color(0xFF16A88B)..style = PaintingStyle.stroke..strokeWidth = 2;
    canvas.drawLine(const Offset(44, 216), const Offset(73, 194), seam);
    canvas.drawLine(const Offset(176, 216), const Offset(147, 194), seam);
    canvas.drawCircle(const Offset(110, 222), 4, Paint()..color = cyan);

    canvas.restore(); // idle bob
    canvas.restore();
  }

  double _blinkAmount(double t) {
    final p = (t * 3) % 1;
    if (p < .055) return math.sin((p / .055) * math.pi);
    return 0;
  }

  void _fill(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.fill);
  }

  void _shadow(Canvas canvas, Path path, Color color, double blur) {
    canvas.drawPath(path, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur));
  }

  @override
  bool shouldRepaint(covariant _NovaPainter oldDelegate) => oldDelegate.phase != phase;
}
