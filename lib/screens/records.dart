import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'parts.dart';

// ======================================================================
// Lab & scan reports
// ======================================================================
class ReportsScreen extends StatefulWidget {
  final int initial;
  const ReportsScreen({this.initial = 0, super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late int _f = widget.initial;
  static const _filters = ['All', 'Lab', 'Radiology', 'Audiology'];

  @override
  Widget build(BuildContext context) {
    final list = kReports.where((r) => switch (_f) {
          1 => r.kind == 'lab',
          2 => r.kind == 'xray' || r.kind == 'ct' || r.kind == 'mri',
          3 => r.kind == 'audiology',
          _ => true,
        }).toList();
    return SubPage(
      'Lab & scan reports',
      body: Column(children: [
        const SizedBox(height: 16),
        FilterChips(_filters, _f, (i) => setState(() => _f = i)),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + MediaQuery.of(context).padding.bottom),
            children: [
              for (final r in list) ...[
                ReportRow(r, onTap: () => go(context, ReportDetailScreen(r))),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ]),
    );
  }
}

class ReportDetailScreen extends StatelessWidget {
  final Report r;
  const ReportDetailScreen(this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    final st = reportStyle(r.kind);
    return SubPage(
      r.title,
      bottom: r.ready ? Btn('Download PDF', icon: Icons.download_rounded, onTap: () => toast(context, 'Report saved to your device')) : null,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Tile(st.icon, st.tone, size: 52, radius: 16, iconSize: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.title, style: ts(16, w: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text('${r.date} · ${r.by}', style: ts(12, color: C.mute)),
                  const SizedBox(height: 4),
                  Text('Patient: ${AppState.i.patient.name}', style: ts(11.5, color: C.mute)),
                ]),
              ),
              r.ready ? const Pill('Ready', kind: PillKind.g) : const Pill('Processing', kind: PillKind.a),
            ]),
          ),
          const SizedBox(height: 18),
          if (!r.ready)
            const InfoNote('Your sample is being processed. The report will appear here as soon as it is ready.', icon: Icons.hourglass_top_rounded, bg: C.amberL, border: Color(0xFFF7DDA0), fg: Color(0xFFC77F00))
          else if (r.params.isNotEmpty) ...[
            sectionLabel('RESULTS'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                for (var i = 0; i < r.params.length; i++) ...[
                  if (i > 0) Container(height: 1, color: C.line),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(r.params[i].name, style: ts(14, w: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(r.params[i].ref, style: ts(11.5, color: C.mute)),
                        ]),
                      ),
                      Text(r.params[i].value, style: ts(15.5, w: FontWeight.w800, color: r.params[i].high ? C.red : C.ink)),
                      const SizedBox(width: 8),
                      if (r.params[i].high) const Pill('High', kind: PillKind.r) else const Pill('Normal', kind: PillKind.g),
                    ]),
                  ),
                ],
              ]),
            ),
          ] else if (r.note != null) ...[
            sectionLabel('REPORT'),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(colors: [Color(0xFF1B2A30), Color(0xFF3A4D55)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                  child: Icon(st.icon, size: 56, color: Colors.white24),
                ),
                const SizedBox(height: 14),
                Text(r.note!, style: ts(13.5, h: 1.55)),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

// ======================================================================
// Vitals
// ======================================================================
class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});
  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final v = kVitals[_i];
    final main = v.series.first;
    final latest = v.series.length == 2 ? '${v.series[0].last.toInt()}/${v.series[1].last.toInt()}' : _fmt(main.last);
    final avg = main.reduce((a, b) => a + b) / main.length;
    return SubPage(
      'Vitals',
      fab: FloatingActionButton.extended(
        onPressed: () => toast(context, 'Add reading'),
        backgroundColor: C.navy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text('Add reading', style: ts(13.5, w: FontWeight.w700, color: Colors.white)),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 90 + MediaQuery.of(context).padding.bottom),
        children: [
          Seg(const ['BP', 'Sugar', 'Weight', 'Pulse'], _i, (i) => setState(() => _i = i)),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            radius: 22,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(v.title, style: ts(10.5, w: FontWeight.w700, color: C.mute, ls: .5)),
                  const SizedBox(height: 2),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: latest, style: ts(30, w: FontWeight.w800, ls: -.8)),
                    TextSpan(text: ' ${v.unit}', style: ts(12.5, w: FontWeight.w600, color: C.mute)),
                  ])),
                ]),
                Pill(v.trend, kind: v.good ? PillKind.g : PillKind.n),
              ]),
              const SizedBox(height: 10),
              SizedBox(height: 190, width: double.infinity, child: CustomPaint(painter: _ChartPainter(v))),
              if (v.names.length > 1) ...[
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (final (k, n) in v.names.indexed) ...[
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: v.colors[k], shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(n, style: ts(11.5, w: FontWeight.w600, color: C.mute)),
                    const SizedBox(width: 16),
                  ],
                ]),
              ],
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            _stat('Latest', latest),
            const SizedBox(width: 10),
            _stat('Average', _fmt(avg)),
            const SizedBox(width: 10),
            _stat('Readings', '${main.length}'),
          ]),
          const SectionTitle('Recent readings'),
          for (var k = main.length - 1; k >= main.length - 4; k--) ...[
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(children: [
                Text('${kMonths[k]} 2026', style: ts(13.5, w: FontWeight.w600, color: C.mute)),
                const Spacer(),
                Text(
                  v.series.length == 2 ? '${v.series[0][k].toInt()}/${v.series[1][k].toInt()} ${v.unit}' : '${_fmt(main[k])} ${v.unit}',
                  style: ts(14.5, w: FontWeight.w800),
                ),
              ]),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  String _fmt(double d) => d == d.roundToDouble() ? d.toInt().toString() : d.toStringAsFixed(1);

  Widget _stat(String l, String v) => Expanded(
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l, style: ts(11, color: C.mute, w: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(v, style: ts(16.5, w: FontWeight.w800)),
          ]),
        ),
      );
}

class _ChartPainter extends CustomPainter {
  final VitalSeries v;
  _ChartPainter(this.v);

  @override
  void paint(Canvas canvas, Size size) {
    const lp = 34.0, bp = 24.0, tp = 8.0, rp = 10.0;
    final w = size.width - lp - rp, h = size.height - bp - tp;
    final n = v.series.first.length;
    double x(int i) => lp + w * i / (n - 1);
    double y(double val) => tp + h * (1 - (val - v.min) / (v.max - v.min));

    final grid = Paint()
      ..color = C.line
      ..strokeWidth = 1;
    for (var g = 0; g <= 3; g++) {
      final gy = tp + h * g / 3;
      canvas.drawLine(Offset(lp, gy), Offset(size.width - rp, gy), grid);
      final val = v.max - (v.max - v.min) * g / 3;
      _text(canvas, val.round().toString(), Offset(0, gy - 6), 10, C.mute);
    }
    for (var i = 0; i < n; i++) {
      _text(canvas, kMonths[i], Offset(x(i) - 9, size.height - 14), 10, C.mute);
    }

    for (var k = 0; k < v.series.length; k++) {
      final col = v.colors[k];
      final pts = [for (var i = 0; i < n; i++) Offset(x(i), y(v.series[k][i]))];
      final line = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        final mid = (pts[i - 1].dx + pts[i].dx) / 2;
        line.cubicTo(mid, pts[i - 1].dy, mid, pts[i].dy, pts[i].dx, pts[i].dy);
      }
      if (k == 0) {
        final area = Path.from(line)
          ..lineTo(pts.last.dx, tp + h)
          ..lineTo(pts.first.dx, tp + h)
          ..close();
        canvas.drawPath(
          area,
          Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [col.withValues(alpha: .2), col.withValues(alpha: 0)]).createShader(Rect.fromLTWH(lp, tp, w, h)),
        );
      }
      canvas.drawPath(line, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round..color = col);
      for (var i = 0; i < pts.length; i++) {
        final last = i == pts.length - 1;
        canvas.drawCircle(pts[i], last ? 5.5 : 3.5, Paint()..color = Colors.white);
        canvas.drawCircle(pts[i], last ? 5.5 : 3.5, Paint()..style = PaintingStyle.stroke..strokeWidth = last ? 3 : 2..color = col);
      }
    }
  }

  void _text(Canvas c, String t, Offset o, double size, Color col) {
    final tp = TextPainter(text: TextSpan(text: t, style: TextStyle(fontSize: size, color: col, fontWeight: FontWeight.w600)), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, o);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.v != v;
}

// ======================================================================
// Payment history (view only)
// ======================================================================
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});
  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  int _f = 0;
  static const _filters = ['All', 'OP', 'Lab', 'Pharmacy', 'Scan', 'IP', 'Wallet'];

  @override
  Widget build(BuildContext context) {
    final list = kBills.where((b) => _f == 0 || b.cat == _filters[_f]).toList();
    return SubPage(
      'Payment history',
      body: ListView(
        padding: EdgeInsets.fromLTRB(0, 18, 0, 24 + MediaQuery.of(context).padding.bottom),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [C.pM, C.pD], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [BoxShadow(color: C.p.withValues(alpha: .28), blurRadius: 24, offset: const Offset(0, 12))],
                ),
                child: Row(children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), borderRadius: BorderRadius.circular(15)),
                    child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Wallet balance', style: ts(12, color: Colors.white70)),
                      Text('₹2,450', style: ts(28, w: FontWeight.w800, color: Colors.white, ls: -.6)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                _stat('Total paid', '₹38,720', C.green),
                const SizedBox(width: 10),
                _stat('Outstanding', '₹1,850', C.red),
              ]),
              const SizedBox(height: 14),
              const InfoNote('This is a view-only history. Payments are made at the clinic billing counter.', icon: Icons.info_outline_rounded),
            ]),
          ),
          const SizedBox(height: 16),
          FilterChips(_filters, _f, (i) => setState(() => _f = i)),
          const SizedBox(height: 14),
          for (final b in list)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: AppCard(
                padding: const EdgeInsets.all(13),
                child: Row(children: [
                  Tile(b.icon, b.tone, size: 46, radius: 14),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.title, style: ts(14.5, w: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(b.sub, style: ts(11.5, color: C.mute)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(b.amount, style: ts(15, w: FontWeight.w800, color: b.status == 'Credit' ? const Color(0xFF117A39) : C.ink)),
                    const SizedBox(height: 4),
                    Pill(b.status, kind: switch (b.status) { 'Paid' => PillKind.g, 'Unpaid' => PillKind.r, _ => PillKind.b }),
                  ]),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stat(String l, String v, Color c) => Expanded(
        child: AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l, style: ts(11.5, color: C.mute, w: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(v, style: ts(19, w: FontWeight.w800, color: c, ls: -.3)),
          ]),
        ),
      );
}

// ======================================================================
// Admission
// ======================================================================
class AdmissionScreen extends StatelessWidget {
  const AdmissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('Admitted', '2 Dec · 10:15 AM', true),
      ('Investigations', '2 Dec · Done', true),
      ('Procedure / treatment', '3 Dec · Done', true),
      ('Recovery', 'In progress', false),
      ('Discharge', 'Expected 5 Dec', false),
    ];
    return SubPage(
      'Admission',
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 24 + MediaQuery.of(context).padding.bottom),
        children: [
          AppCard(
            radius: 22,
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Tile(Icons.bed_rounded, Tone.v, size: 52, radius: 17, iconSize: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Room 204 · Bed B', style: ts(17, w: FontWeight.w800)),
                    Text('IP No. IP-2026-1182', style: ts(12, color: C.mute)),
                  ]),
                ),
                const Pill('Admitted', kind: PillKind.v),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Text('Day 3 of ~4', style: ts(12.5, w: FontWeight.w700)),
                const Spacer(),
                Text('75%', style: ts(12.5, w: FontWeight.w700, color: C.p)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: const LinearProgressIndicator(value: .75, minHeight: 9, backgroundColor: C.pL, valueColor: AlwaysStoppedAnimation(C.p)),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _kv('Doctor', 'Dr. Suresh Nair')),
                Expanded(child: _kv('Department', 'ENT')),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _kv('Admitted on', '2 Dec 2026')),
                Expanded(child: _kv('Diagnosis', 'Deviated septum')),
              ]),
            ]),
          ),
          const SectionTitle('Progress'),
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              for (final (i, s) in steps.indexed)
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SizedBox(
                      width: 26,
                      child: Column(children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(color: s.$3 ? C.p : Colors.white, shape: BoxShape.circle, border: Border.all(color: s.$3 ? C.p : C.line, width: 2)),
                          child: s.$3 ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                        ),
                        if (i < steps.length - 1) Expanded(child: Container(width: 2, color: s.$3 ? C.p : C.line)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s.$1, style: ts(14, w: FontWeight.w700)),
                          Text(s.$2, style: ts(11.5, color: C.mute)),
                        ]),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          const InfoNote('Final billing is generated at discharge and will appear in Payment history.'),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: ts(11, color: C.mute, w: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(v, style: ts(13.5, w: FontWeight.w700)),
      ]);
}
