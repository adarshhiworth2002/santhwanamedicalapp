import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../widgets.dart';
import 'login.dart';

/// First-launch intro carousel. Skip / Get started -> login. Shown only once.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pc = PageController();
  int _i = 0;

  static const _slides = [
    ('Book appointments ', 'in a few taps', 'Pick a department, choose a doctor and request a time slot — no queues, no phone calls.'),
    ('All your records ', 'in one place', 'Visits, prescriptions, lab and scan reports are always available on your phone.'),
    ('Track your health ', 'over time', 'See your BP, sugar and weight trends, and never miss a follow-up date.'),
    ('Stay ', 'informed', 'Appointment reminders, hospital stay updates and your payment history.'),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, __, ___) => const LoginScreen(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final heroH = (mq.size.height * .5).clamp(340.0, 430.0);
    final last = _i == _slides.length - 1;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        PageView.builder(
          controller: _pc,
          itemCount: _slides.length,
          onPageChanged: (v) => setState(() => _i = v),
          itemBuilder: (_, i) => Column(children: [
            SizedBox(height: heroH, child: _Hero(height: heroH, slide: i)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(30, 0, 30, 118 + mq.padding.bottom),
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: _slides[i].$1),
                        TextSpan(text: _slides[i].$2, style: const TextStyle(color: C.p)),
                      ]),
                      textAlign: TextAlign.center,
                      style: ts(25, w: FontWeight.w800, h: 1.2, ls: -.5),
                    ),
                    const SizedBox(height: 10),
                    Text(_slides[i].$3, textAlign: TextAlign.center, style: ts(14, color: C.mute, h: 1.55)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        // brand + skip
        Positioned(
          top: mq.padding.top + 10,
          left: 22,
          right: 20,
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .55)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Image.asset('assets/icon/logo.png', fit: BoxFit.contain),
              ),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Santhwana', style: ts(16, w: FontWeight.w800, color: Colors.white, h: 1.05, ls: -.2)),
              Text('HOSPITAL', style: ts(9.5, w: FontWeight.w700, color: Colors.white70, ls: 1.4)),
            ]),
            const Spacer(),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: last ? 0 : 1,
              child: GestureDetector(
                onTap: last ? null : _finish,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: Colors.white.withValues(alpha: .32)),
                  ),
                  child: Text('Skip', style: ts(13, w: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ),
          ]),
        ),
        // dots + button
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(24, 34, 24, 22 + mq.padding.bottom),
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00FFFFFF), Colors.white], stops: [0, .38]),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var k = 0; k < _slides.length; k++)
                  GestureDetector(
                    onTap: () => _pc.animateToPage(k, duration: const Duration(milliseconds: 350), curve: Curves.easeOut),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: k == _i ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(color: k == _i ? C.p : const Color(0xFFCFDCDD), borderRadius: BorderRadius.circular(5)),
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              Btn(last ? 'Get started' : 'Next', icon: Icons.chevron_right_rounded, trailing: true, onTap: () {
                if (last) {
                  _finish();
                } else {
                  _pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
                }
              }),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ======================================================================
// Hero illustrations (built from widgets, laid out on a 360 x 392 grid)
// ======================================================================
class _P {
  final Widget child;
  final double? left, right;
  final double top;
  const _P(this.child, {this.left, this.right, required this.top});
}

class _Hero extends StatelessWidget {
  final double height;
  final int slide;
  const _Hero({required this.height, required this.slide});

  @override
  Widget build(BuildContext context) {
    final items = _items(slide);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(46)),
      child: LayoutBuilder(builder: (_, cs) {
        final w = cs.maxWidth;
        final sx = w / 360, sy = height / 392;
        return Stack(children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF18A396), Color(0xFF0F766E), Color(0xFF0A524D)],
                  stops: [0, .55, 1],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-1.1, -1.1),
                  radius: 1.1,
                  colors: [C.navy.withValues(alpha: .42), C.navy.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(1.1, -1.1),
                  radius: 1.0,
                  colors: [Colors.white.withValues(alpha: .24), Colors.white.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _RingsPainter(Offset(w / 2, 224 * sy)))),
          ..._plus(slide, sx, sy),
          for (final p in items)
            Positioned(
              top: p.top * sy,
              left: p.left != null ? p.left! * sx : null,
              right: p.right != null ? p.right! * sx : null,
              child: p.child,
            ),
        ]);
      }),
    );
  }

  List<Widget> _plus(int s, double sx, double sy) {
    Widget plus(double l, double t, double sz) =>
        Positioned(left: l * sx, top: t * sy, child: Icon(Icons.add_rounded, size: sz, color: Colors.white.withValues(alpha: .38)));
    return [plus(28, 120, 18), plus(300, 108, 13), plus(16, 250, 13), plus(316, 300, 17)];
  }

  List<_P> _items(int s) {
    switch (s) {
      case 0:
        return [
          _P(Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 5),
              boxShadow: [
                BoxShadow(color: Colors.white.withValues(alpha: .14), spreadRadius: 14),
                BoxShadow(color: Colors.white.withValues(alpha: .07), spreadRadius: 30),
                BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 40, offset: const Offset(0, 22)),
              ],
            ),
            child: const ClipOval(child: Avatar('a-d1', size: 140, circle: true, ring: false)),
          ), left: 105, top: 150),
          _P(const _Float(Icons.check_rounded, Tone.g, 'Slot requested', 'Today · 4:30 PM'), right: 8, top: 132),
          _P(const _Float(null, Tone.p, 'Dr. Suresh Nair', 'ENT · ★ 4.9', avatar: 'a-d2'), left: 12, top: 312),
          _P(const _Float(Icons.hearing_rounded, Tone.b, 'ENT', '3 doctors'), right: 12, top: 340),
        ];
      case 1:
        return [
          _P(const _Float(Icons.water_drop_rounded, Tone.b, 'Lab report', 'HbA1c · Ready', minW: 196), left: 22, top: 130),
          _P(const _Float(Icons.medication_rounded, Tone.a, 'Prescription', '4 medicines · 12 Nov', minW: 196), right: 20, top: 198),
          _P(const _Float(Icons.document_scanner_rounded, Tone.v, 'X-Ray Chest PA', 'Radiology · Ready', minW: 196), left: 38, top: 266),
          _P(const _Float(Icons.description_rounded, Tone.p, 'Visit · 12 Nov', 'Dr. A. Menon · Diabetes', minW: 196), right: 16, top: 334),
        ];
      case 2:
        return [
          _P(const _MiniChart(), left: 26, top: 136),
          _P(const _Float(Icons.schedule_rounded, Tone.a, 'Follow-up due', '12 Dec · Dr. A. Menon'), left: 16, top: 316),
          _P(const _Float(Icons.water_drop_rounded, Tone.r, 'Sugar 112', '▼ from 156 mg/dL'), right: 14, top: 346),
        ];
      default:
        return [
          _P(const _Float(Icons.notifications_rounded, Tone.p, 'Appointment today', '4:30 PM · Dr. A. Menon', minW: 196), left: 18, top: 128),
          _P(const _Float(Icons.bed_rounded, Tone.v, 'Room 204 · Bed B', 'Day 3 of ~4', minW: 196), right: 16, top: 196),
          _P(const _Float(Icons.credit_card_rounded, Tone.g, 'Payment history', '₹640 · Paid at counter', minW: 196), left: 30, top: 264),
          _P(const _Float(Icons.water_drop_rounded, Tone.b, 'Report ready', 'HbA1c · Lab', minW: 196), right: 20, top: 332),
        ];
    }
  }
}

class _RingsPainter extends CustomPainter {
  final Offset c;
  _RingsPainter(this.c);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: .16);
    canvas.drawCircle(c, 150, p);
    p.color = Colors.white.withValues(alpha: .09);
    canvas.drawCircle(c, 195, p);
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.c != c;
}

class _Float extends StatelessWidget {
  final IconData? icon;
  final Tone tone;
  final String title, sub;
  final String? avatar;
  final double minW;
  const _Float(this.icon, this.tone, this.title, this.sub, {this.avatar, this.minW = 0});

  @override
  Widget build(BuildContext context) => Container(
        constraints: BoxConstraints(minWidth: minW),
        padding: const EdgeInsets.fromLTRB(9, 8, 14, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 28, offset: const Offset(0, 14))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (avatar != null) Avatar(avatar!, size: 34, circle: true, ring: false) else Tile(icon!, tone, size: 34, radius: 11, iconSize: 17),
          const SizedBox(width: 9),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: ts(11.5, w: FontWeight.w700, h: 1.25)),
            Text(sub, style: ts(10, w: FontWeight.w600, color: C.mute, h: 1.3)),
          ]),
        ]),
      );
}

class _MiniChart extends StatelessWidget {
  const _MiniChart();
  @override
  Widget build(BuildContext context) => Container(
        width: 308,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .24), blurRadius: 36, offset: const Offset(0, 18))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('BLOOD PRESSURE', style: ts(10.5, w: FontWeight.w700, color: C.mute, ls: .4)),
              const SizedBox(height: 1),
              Text.rich(TextSpan(children: [
                TextSpan(text: '128/82 ', style: ts(24, w: FontWeight.w800, ls: -.6)),
                TextSpan(text: 'mmHg', style: ts(11, w: FontWeight.w600, color: C.mute)),
              ])),
            ]),
            const Pill('▼ Improving', kind: PillKind.g),
          ]),
          const SizedBox(height: 4),
          SizedBox(height: 84, width: double.infinity, child: CustomPaint(painter: _MiniChartPainter())),
        ]),
      );
}

class _MiniChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 260, sy = size.height / 84;
    Offset pt(double x, double y) => Offset(x * sx, y * sy);
    final sys = [pt(0, 18), pt(43, 24), pt(86, 28), pt(130, 34), pt(173, 32), pt(216, 40), pt(260, 40)];
    final dia = [pt(0, 52), pt(43, 56), pt(86, 58), pt(130, 62), pt(173, 62), pt(216, 68), pt(260, 68)];
    final area = Path()..moveTo(0, size.height);
    for (final p in sys) {
      area.lineTo(p.dx, p.dy);
    }
    area.lineTo(size.width, size.height);
    area.close();
    canvas.drawPath(
      area,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.red.withValues(alpha: .18), C.red.withValues(alpha: 0)]).createShader(Offset.zero & size),
    );
    void line(List<Offset> pts, Color c) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = c);
      canvas.drawCircle(pts.last, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(pts.last, 4.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = c);
    }

    line(sys, C.red);
    line(dia, C.blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
