import 'package:flutter/material.dart';

/// AUREVA startup screen. The composition adapts to portrait Android and
/// landscape Windows; the startup display is held for at least two seconds.
class AurevaLoadingPage extends StatefulWidget {
  final Widget destination;

  const AurevaLoadingPage({super.key, required this.destination});

  @override
  State<AurevaLoadingPage> createState() => _AurevaLoadingPageState();
}

class _AurevaLoadingPageState extends State<AurevaLoadingPage>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _progress.forward();
    Future<void>.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _finished = true);
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return widget.destination;

    final landscape = MediaQuery.sizeOf(context).width >
        MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: const Color(0xFF03090D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.2),
                radius: 1.15,
                colors: [
                  Color(0xFF103D35),
                  Color(0xFF07191D),
                  Color(0xFF03090D),
                ],
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -90,
            child: _blurOrb(260, const Color(0xFF00D9E8).withOpacity(.10)),
          ),
          Positioned(
            bottom: -130,
            left: -100,
            child: _blurOrb(300, const Color(0xFF00D68F).withOpacity(.12)),
          ),
          SafeArea(
            child: Center(
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) {
                  final glow = .18 + (_pulse.value * .22);
                  final emblem = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 154,
                        height: 154,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.rotate(
                              angle: _pulse.value * 0.7,
                              child: Container(
                                width: 140 + (_pulse.value * 8),
                                height: 140 + (_pulse.value * 8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF00D9E8)
                                        .withOpacity(glow),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00D68F)
                                          .withOpacity(glow),
                                      blurRadius: 34,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Transform.rotate(
                              angle: -_pulse.value * 1.1,
                              child: Container(
                                width: 119,
                                height: 119,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border(
                                    top: BorderSide(
                                      color: const Color(0xFF9BFFE0)
                                          .withOpacity(.75),
                                      width: 2.2,
                                    ),
                                    bottom: BorderSide(
                                      color: const Color(0xFF00D9E8)
                                          .withOpacity(.65),
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF07191D),
                                border: Border.all(
                                  color: const Color(0xFF00D68F)
                                      .withOpacity(.75),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.blur_on_rounded,
                                size: 68,
                                color: Color(0xFF00D9E8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'AUREVA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 9,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'AI  COMPANION',
                        style: TextStyle(
                          color: Color(0xFF00D9E8),
                          fontSize: 10,
                          letterSpacing: 4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'YOUR AI COMPANION — ALWAYS WITH YOU',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(.48),
                          fontSize: 9,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  );

                  final loading = SizedBox(
                    width: 210,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 25),
                        AnimatedBuilder(
                          animation: _progress,
                          builder: (context, _) => LinearProgressIndicator(
                            value: _progress.value,
                            minHeight: 3,
                            backgroundColor: Colors.white.withOpacity(.10),
                            valueColor: const AlwaysStoppedAnimation(
                              Color(0xFF00D68F),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'INITIALIZING AUREVA SYSTEM',
                          style: TextStyle(
                            color: Colors.white.withOpacity(.42),
                            fontSize: 8,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  );

                  if (landscape) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          emblem,
                          const SizedBox(width: 56),
                          loading,
                        ],
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [emblem, loading],
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: Text(
              'AUREVA AI  •  VERSION 0.2',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(.25),
                fontSize: 8,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blurOrb(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 25)],
        ),
      );
}
