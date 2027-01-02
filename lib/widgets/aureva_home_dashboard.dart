import 'package:flutter/material.dart';
import 'nova_character.dart';

const Color _ink = Color(0xFF242532);
const Color _violet = Color(0xFF9A83FF);
const Color _pink = Color(0xFFFFA2B8);
const Color _glass = Color(0xDDE9E7F0);

class AurevaHomeDashboard extends StatefulWidget {
  const AurevaHomeDashboard({super.key, required this.onNavigate, required this.interactive, required this.onInteractiveChanged});
  final ValueChanged<int> onNavigate;
  final bool interactive;
  final ValueChanged<bool> onInteractiveChanged;
  @override
  State<AurevaHomeDashboard> createState() => _AurevaHomeDashboardState();
}

class _AurevaHomeDashboardState extends State<AurevaHomeDashboard> with SingleTickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  int _skin = 0;
  @override
  void dispose() { _idle.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final wide = c.maxWidth >= 850;
    final landscape = c.maxWidth > c.maxHeight;
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB8B7C3), Color(0xFFE4E1E9), Color(0xFF8F899F)])),
      child: Stack(children: [
        const Positioned.fill(child: CustomPaint(painter: _MoraInspiredRoom())),
        SafeArea(child: Padding(
          padding: EdgeInsets.fromLTRB(wide ? 22 : 10, 6, wide ? 22 : 10, 8),
          child: Column(children: [
            _topBar(),
            const SizedBox(height: 8),
            Expanded(child: wide ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(width: 190, child: _skinRail()),
              const SizedBox(width: 12),
              Expanded(child: _characterStage()),
              const SizedBox(width: 12),
              SizedBox(width: 205, child: _dressUp()),
            ]) : landscape ? Row(children: [
              SizedBox(width: 125, child: _skinRail()),
              const SizedBox(width: 8),
              Expanded(child: _characterStage()),
              const SizedBox(width: 8),
              SizedBox(width: 145, child: _dressUp()),
            ]) : Column(children: [
              Expanded(child: _characterStage()),
              const SizedBox(height: 8),
              SizedBox(height: 112, child: Row(children: [
                Expanded(child: _skinRail(compact: true)),
                const SizedBox(width: 8),
                Expanded(child: _dressUp(compact: true)),
              ])),
            ])),
            const SizedBox(height: 9),
            _bottomDock(compact: !wide && !landscape),
          ]),
        )),
      ]),
    );
  }

  Widget _topBar() => Row(children: [
    const Spacer(),
    _topIcon(Icons.volume_up_rounded, 'Suara', () => widget.onNavigate(5)),
    const SizedBox(width: 12),
    _topIcon(Icons.settings_rounded, 'Pengaturan', () => widget.onNavigate(5)),
  ]);

  Widget _topIcon(IconData icon, String tip, VoidCallback tap) => Tooltip(message: tip, child: InkWell(
    onTap: tap, borderRadius: BorderRadius.circular(30),
    child: Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white.withOpacity(.35), shape: BoxShape.circle, border: Border.all(color: Colors.white70)),
      child: Icon(icon, color: const Color(0xFF635B8D), size: 25)),
  ));

  Widget _characterStage() => LayoutBuilder(builder: (context, c) => Stack(children: [
    Positioned.fill(child: Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withOpacity(.45)), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x339C8FAF), Color(0x229D9AB3), Color(0x44F5DCE6)])),
    )),
    Positioned(left: 0, right: 0, bottom: 5, child: Center(child: Container(width: c.maxWidth*.58, height: 22, decoration: BoxDecoration(shape: BoxShape.ellipse, border: Border.all(color: Colors.white.withOpacity(.8), width: 2), boxShadow: [BoxShadow(color: _pink.withOpacity(.55), blurRadius: 20)])))),
    Positioned.fill(child: AnimatedBuilder(animation: _idle, builder: (_, child) => Transform.translate(offset: Offset(0, -3*_idle.value), child: child),
      child: FittedBox(fit: BoxFit.contain, child: AurevaCharacter(width: c.maxWidth*.65, height: c.maxHeight*.92, skin: _skin == 1 ? AurevaSkin.azureMint : _skin == 2 ? AurevaSkin.azureFeather : AurevaSkin.original)))),
    Positioned(left: 8, top: 10, child: Text('A U R E V A', style: TextStyle(color: Colors.white.withOpacity(.75), fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 11))),
    Positioned(right: 8, top: 8, child: _modePill()),
  ]));

  Widget _modePill() => InkWell(onTap: () => widget.onInteractiveChanged(!widget.interactive), borderRadius: BorderRadius.circular(20),
    child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(.36), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white54)),
      child: Text(widget.interactive ? 'INTERACTIVE' : 'SYSTEM', style: const TextStyle(color: Color(0xFF625A82), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1))),
  );

  Widget _skinRail({bool compact = false}) => Container(
    padding: EdgeInsets.all(compact ? 7 : 10),
    decoration: BoxDecoration(color: _glass.withOpacity(.65), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withOpacity(.8))),
    child: compact ? Row(children: [const Icon(Icons.palette_rounded, color: _violet), const SizedBox(width: 8), Expanded(child: _skinPicker(horizontal: true))]) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: const [Icon(Icons.palette_rounded, color: _violet, size: 19), SizedBox(width: 7), Text('SKIN & CONTROL', style: TextStyle(color: _ink, fontWeight: FontWeight.w900, fontSize: 10))]),
      const SizedBox(height: 10),
      Expanded(child: _skinPicker()),
      const SizedBox(height: 8),
      _smallControl(Icons.zoom_out_map_rounded, 'Scale', () {}),
    ]),
  );

  Widget _skinPicker({bool horizontal = false}) {
    final labels = ['Original', 'Mint', 'Feather'];
    return horizontal ? Row(children: List.generate(3, (i) => Expanded(child: _skinTile(i, labels[i], compact: true)))) : Column(children: List.generate(3, (i) => Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 7), child: _skinTile(i, labels[i])))));
  }

  Widget _skinTile(int i, String label, {bool compact = false}) => InkWell(onTap: () => setState(() => _skin = i), borderRadius: BorderRadius.circular(9),
    child: Container(margin: EdgeInsets.symmetric(horizontal: compact ? 3 : 0), padding: EdgeInsets.all(compact ? 4 : 6), decoration: BoxDecoration(color: _skin == i ? const Color(0xFF8E83C9).withOpacity(.2) : Colors.white.withOpacity(.34), borderRadius: BorderRadius.circular(9), border: Border.all(color: _skin == i ? _violet : Colors.white70, width: _skin == i ? 1.5 : 1)),
      child: compact ? Column(children: [const Icon(Icons.checkroom_rounded, color: _violet, size: 18), Text(label, maxLines: 1, style: const TextStyle(color: _ink, fontSize: 8, fontWeight: FontWeight.w700))]) : Row(children: [Container(width: 34, height: 42, decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.person_outline_rounded, color: _violet)), const SizedBox(width: 8), Expanded(child: Text(label, style: const TextStyle(color: _ink, fontSize: 10, fontWeight: FontWeight.w800))), if (_skin == i) const Icon(Icons.check_circle, color: _violet, size: 16)]),
    ));

  Widget _smallControl(IconData icon, String label, VoidCallback tap) => OutlinedButton.icon(onPressed: tap, icon: Icon(icon, size: 15), label: Text(label), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF625A82), side: BorderSide(color: _violet.withOpacity(.5)), visualDensity: VisualDensity.compact));

  Widget _dressUp({bool compact = false}) => InkWell(onTap: () => widget.onNavigate(6), borderRadius: BorderRadius.circular(18),
    child: Container(padding: EdgeInsets.all(compact ? 8 : 13), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFB6A8F5), Color(0xFF8B9BE9)]), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white, width: 1.5), boxShadow: [BoxShadow(color: _violet.withOpacity(.24), blurRadius: 14)]),
      child: compact ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.checkroom_rounded, color: Colors.white), SizedBox(width: 8), Text('DRESS UP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11))]) : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.checkroom_rounded, color: Colors.white, size: 52),
        const SizedBox(height: 9),
        const Text('AUREVA\nDRESS UP', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 1.2, height: 1.15)),
        const SizedBox(height: 8),
        Text('Pilih outfit dan gaya', style: TextStyle(color: Colors.white.withOpacity(.85), fontSize: 10)),
      ]),
    ));

  Widget _bottomDock({required bool compact}) {
    final items = [(8, Icons.favorite_rounded, 'AUREVA CARE'), (9, Icons.hub_rounded, 'CENTER'), (6, Icons.style_rounded, 'SKIN'), (3, Icons.play_circle_fill_rounded, 'AUREVA LIVE'), (3, Icons.camera_alt_rounded, 'AR CAMERA')];
    return Container(padding: EdgeInsets.symmetric(horizontal: compact ? 3 : 14, vertical: 7), decoration: BoxDecoration(color: const Color(0xDDECEAF1), borderRadius: BorderRadius.circular(17), border: Border.all(color: Colors.white.withOpacity(.8))),
      child: Row(children: items.map((item) => Expanded(child: InkWell(onTap: () => widget.onNavigate(item.$1), borderRadius: BorderRadius.circular(12), child: Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(item.$2, color: _violet, size: compact ? 23 : 32),
        const SizedBox(height: 3),
        Text(item.$3, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: const Color(0xFF625A82), fontSize: compact ? 7 : 9, fontWeight: FontWeight.w900, letterSpacing: .3)),
      ]))))).toList()),
    );
  }
}

class _MoraInspiredRoom extends CustomPainter {
  const _MoraInspiredRoom();
  @override
  void paint(Canvas canvas, Size s) {
    final w=s.width, h=s.height;
    final p=Paint()..color=const Color(0xFF777789);
    final line=Paint()..color=const Color(0x88FFFFFF)..style=PaintingStyle.stroke..strokeWidth=2;
    final window=Path()..moveTo(w*.27,0)..lineTo(w*.73,0)..lineTo(w*.83,h*.56)..lineTo(w*.17,h*.56)..close();
    canvas.drawPath(window, Paint()..shader=const LinearGradient(begin: Alignment.topCenter,end: Alignment.bottomCenter,colors:[Color(0xFF1B1831),Color(0xFF52465E),Color(0xFFB76D86)]).createShader(Rect.fromLTWH(w*.17,0,w*.66,h*.56)));
    for(var i=0;i<65;i++){final x=((i*73)%997)/997*w; final y=((i*47)%521)/521*h*.52; canvas.drawCircle(Offset(x,y),i%4==0?1.2:.6,Paint()..color=Colors.white.withOpacity(.55));}
    final frame=Path()..moveTo(0,h*.03)..lineTo(w*.25,0)..lineTo(w*.34,h*.57)..lineTo(0,h*.68)..close();
    canvas.drawPath(frame,Paint()..color=const Color(0xFFB8B7C3));
    final right=Path()..moveTo(w,h*.03)..lineTo(w*.75,0)..lineTo(w*.66,h*.57)..lineTo(w,h*.68)..close();
    canvas.drawPath(right,Paint()..color=const Color(0xFFB8B7C3));
    canvas.drawLine(Offset(0,h*.16),Offset(w*.32,h*.3),line); canvas.drawLine(Offset(w,h*.16),Offset(w*.68,h*.3),line);
    final floor=Path()..moveTo(0,h*.66)..lineTo(w,h*.66)..lineTo(w,h)..lineTo(0,h)..close();
    canvas.drawPath(floor,Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFE4E1E9),Color(0xFF858092)]).createShader(Rect.fromLTWH(0,h*.66,w,h*.34)));
    final glow=Paint()..color=const Color(0x99FF9DB6)..strokeWidth=3..style=PaintingStyle.stroke..maskFilter=const MaskFilter.blur(BlurStyle.normal,5);
    canvas.drawLine(Offset(0,h*.18),Offset(w,h*.18),glow); canvas.drawLine(Offset(0,h*.68),Offset(w,h*.68),glow);
    canvas.drawLine(Offset(w*.06,h*.79),Offset(w*.94,h*.79),line);
    canvas.drawPath(Path()..moveTo(w*.25,h)..lineTo(w*.43,h*.66),line); canvas.drawPath(Path()..moveTo(w*.75,h)..lineTo(w*.57,h*.66),line);
    canvas.drawOval(Rect.fromCenter(center:Offset(w*.5,h*.91),width:w*.42,height:h*.12),Paint()..color=const Color(0x66FF9EB8)..style=PaintingStyle.stroke..strokeWidth=2);
  }
  @override
  bool shouldRepaint(covariant _MoraInspiredRoom oldDelegate)=>false;
}
