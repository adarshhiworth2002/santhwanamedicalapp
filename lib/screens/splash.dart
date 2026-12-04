import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import 'choose_patient.dart';
import 'intro.dart';
import 'login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  late final AnimationController _beat = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat();
  late final AnimationController _ecg = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100))..repeat();
  late final AnimationController _bg = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  Timer? _msgTimer, _navTimer;
  int _msg = 0;
  static const _msgs = [
    'Securing your records',
    'Syncing appointments',
    'Fetching doctors & departments',
    'Getting things ready',
  ];

  @override
  void initState() {
    super.initState();
    _msgTimer = Timer.periodic(const Duration(milliseconds: 950), (_) {
      if (mounted) setState(() => _msg = (_msg + 1) % _msgs.length);
    });
    _navTimer = Timer(const Duration(milliseconds: 3900), _next);
  }

  Future<void> _next() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('onboarding_seen') ?? false;
    final logged = prefs.getBool('logged_in') ?? false;
    if (!mounted) return;
    final Widget page = !seen ? const IntroScreen() : (logged ? const ChoosePatientScreen() : const LoginScreen());
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _msgTimer?.cancel();
    _navTimer?.cancel();
    _enter.dispose();
    _beat.dispose();
    _ecg.dispose();
    _bg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF18A396), Color(0xFF0F766E), Color(0xFF0A524D)],
            stops: [0, .55, 1],
          ),
        ),
        child: Stack(children: [
          // soft navy glow bottom-left + light glow top-right
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-1.1, 1.1),
                  radius: 1.2,
                  colors: [C.navy.withValues(alpha: .45), C.navy.withValues(alpha: 0)],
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
                  colors: [Colors.white.withValues(alpha: .22), Colors.white.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          // drifting medical crosses
          Positioned.fill(child: AnimatedBuilder(animation: _bg, builder: (_, __) => CustomPaint(painter: _CrossesPainter(_bg.value)))),
          // content
          SafeArea(
            child: Column(children: [
              Expanded(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(alignment: Alignment.center, children: [
                        AnimatedBuilder(animation: _beat, builder: (_, __) => CustomPaint(size: const Size(260, 260), painter: _PulsePainter(_beat.value))),
                        ScaleTransition(
                          scale: CurvedAnimation(parent: _enter, curve: Curves.elasticOut),
                          child: AnimatedBuilder(
                            animation: _beat,
                            builder: (_, child) {
                              // double "lub-dub" heartbeat
                              final t = _beat.value;
                              final s = 1 + 0.07 * (_bump(t, .05, .14) + .7 * _bump(t, .26, .14));
                              return Transform.scale(scale: s, child: child);
                            },
                            child: Container(
                              width: 168,
                              height: 168,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 40, offset: const Offset(0, 20)),
                                  BoxShadow(color: Colors.white.withValues(alpha: .35), blurRadius: 30, spreadRadius: 2),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Image.asset('assets/icon/logo.png', fit: BoxFit.contain),
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ),
                    AnimatedBuilder(
                      animation: _enter,
                      builder: (_, child) {
                        final t = const Interval(.4, 1, curve: Curves.easeOutCubic).transform(_enter.value);
                        return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: child));
                      },
                      child: Column(children: [
                        Text('DPMS Hospital Group', style: ts(18, w: FontWeight.w800, color: Colors.white, ls: -.2, h: 1.05)),
                        const SizedBox(height: 6),
                        Text('SANTHWANA HOSPITAL', style: ts(12, w: FontWeight.w700, color: Colors.white.withValues(alpha: .85), ls: 2.2)),
                        const SizedBox(height: 14),
                        Text('Trust You for care', style: ts(13.5, color: Colors.white.withValues(alpha: .85), ls: .3)),
                      ]),
                    ),
                  ]),
                ),
              ),
              // ---- heartbeat loader ----
              Padding(
                padding: EdgeInsets.fromLTRB(44, 0, 44, 34 + bottom),
                child: Column(children: [
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: AnimatedBuilder(animation: _ecg, builder: (_, __) => CustomPaint(painter: _EcgLoaderPainter(_ecg.value))),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 20,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      transitionBuilder: (c, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(position: Tween(begin: const Offset(0, .5), end: Offset.zero).animate(a), child: c),
                      ),
                      child: Text(
                        '${_msgs[_msg]}…',
                        key: ValueKey(_msg),
                        style: ts(12.5, w: FontWeight.w600, color: Colors.white.withValues(alpha: .85), ls: .3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('VERSION 1.0', style: ts(10.5, color: Colors.white.withValues(alpha: .55), ls: 1.4, w: FontWeight.w600)),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  /// Smooth bump in [0,1] centred at [c] with half-width [w].
  double _bump(double t, double c, double w) {
    final d = ((t - c) / w).abs();
    return d >= 1 ? 0 : (1 + math.cos(d * math.pi)) / 2;
  }
}

// ---------------------------------------------------------------- painters
class _PulsePainter extends CustomPainter {
  final double t;
  _PulsePainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1.0;
      final r = 84 + p * 70;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: (1 - p) * .38);
      canvas.drawCircle(c, r, paint);
    }
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.t != t;
}

class _CrossesPainter extends CustomPainter {
  final double t;
  _CrossesPainter(this.t);
  static const _seeds = [
    [.12, .14, 9.0, .0], [.82, .10, 6.0, .3], [.24, .38, 6.0, .6], [.9, .42, 8.0, .15],
    [.08, .66, 7.0, .8], [.7, .72, 10.0, .45], [.5, .06, 5.0, .9], [.35, .86, 6.0, .2],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    for (final s in _seeds) {
      final ph = (t + s[3]) % 1.0;
      final dy = math.sin(ph * math.pi * 2) * 10;
      final a = .12 + .16 * (math.sin(ph * math.pi * 2) + 1) / 2;
      final p = Paint()
        ..color = Colors.white.withValues(alpha: a)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      final c = Offset(size.width * s[0], size.height * s[1] + dy);
      final r = s[2];
      canvas.drawLine(c.translate(-r, 0), c.translate(r, 0), p);
      canvas.drawLine(c.translate(0, -r), c.translate(0, r), p);
    }
  }

  @override
  bool shouldRepaint(_CrossesPainter old) => old.t != t;
}

Path ecgPath(Size s) {
  final w = s.width, h = s.height, m = h / 2;
  return Path()
    ..moveTo(0, m)
    ..lineTo(w * .18, m)
    ..cubicTo(w * .21, m, w * .22, m - h * .14, w * .25, m - h * .14)
    ..cubicTo(w * .28, m - h * .14, w * .29, m, w * .32, m)
    ..lineTo(w * .39, m)
    ..lineTo(w * .43, m + h * .12)
    ..lineTo(w * .50, m - h * .50)
    ..lineTo(w * .57, m + h * .50)
    ..lineTo(w * .61, m)
    ..lineTo(w * .68, m)
    ..cubicTo(w * .72, m, w * .73, m - h * .22, w * .77, m - h * .22)
    ..cubicTo(w * .81, m - h * .22, w * .82, m, w * .86, m)
    ..lineTo(w, m);
}

class _EcgLoaderPainter extends CustomPainter {
  final double t;
  _EcgLoaderPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final path = ecgPath(size);
    final metric = path.computeMetrics().first;
    final len = metric.length;

    // faint full track
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: .18),
    );

    // glowing comet trail
    final travel = len * 1.35;
    final head = Curves.easeInOut.transform(t) * travel;
    const trail = .38;
    final tailLen = len * trail;
    const steps = 14;
    for (var i = 0; i < steps; i++) {
      final a0 = head - tailLen + tailLen * i / steps;
      final a1 = head - tailLen + tailLen * (i + 1) / steps;
      final s0 = a0.clamp(0.0, len);
      final e0 = a1.clamp(0.0, len);
      if (e0 - s0 <= 0.1) continue;
      final alpha = math.pow((i + 1) / steps, 1.6).toDouble();
      final seg = metric.extractPath(s0, e0);
      canvas.drawPath(
        seg,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
          ..color = Colors.white.withValues(alpha: alpha * .28),
      );
      canvas.drawPath(
        seg,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white.withValues(alpha: alpha),
      );
    }
    if (head <= len) {
      final pos = metric.getTangentForOffset(head)?.position;
      if (pos != null) {
        canvas.drawCircle(pos, 12, Paint()..color = Colors.white.withValues(alpha: .22)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
        canvas.drawCircle(pos, 5.5, Paint()..color = Colors.white);
        canvas.drawCircle(pos, 2.4, Paint()..color = C.p);
      }
    }
  }

  @override
  bool shouldRepaint(_EcgLoaderPainter old) => old.t != t;
}
