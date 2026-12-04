import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'parts.dart';

class VisitsTab extends StatefulWidget {
  const VisitsTab({super.key});
  @override
  State<VisitsTab> createState() => _VisitsTabState();
}

class _VisitsTabState extends State<VisitsTab> {
  int _seg = 0;

  @override
  Widget build(BuildContext context) {
    final list = kVisits.where((v) => _seg == 0 || (_seg == 1 ? v.type == 'OP' : v.type == 'IP')).toList();
    return Column(children: [
      TabHeader(
        'Visits',
        trailing: const GlassBtn(Icons.filter_list_rounded),
        extraH: 44,
        extra: Row(children: [
          _stat('4', 'Total'),
          const SizedBox(width: 10),
          _stat('3', 'OP'),
          const SizedBox(width: 10),
          _stat('1', 'IP'),
        ]),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, kNavSpace + 20),
          children: [
            Seg(const ['All', 'OP', 'IP'], _seg, (i) => setState(() => _seg = i)),
            const SizedBox(height: 18),
            for (final (i, v) in list.indexed)
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(
                    width: 22,
                    child: Column(children: [
                      Container(
                        margin: const EdgeInsets.only(top: 22),
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(color: v.type == 'IP' ? C.violet : C.p, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: kShadow),
                      ),
                      if (i < list.length - 1) Expanded(child: Container(width: 2, color: C.line)),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        onTap: () => go(context, VisitDetailScreen(v)),
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Text(v.date, style: ts(11, w: FontWeight.w700, color: C.mute, ls: .4)),
                            const Spacer(),
                            Pill(v.type, kind: v.type == 'IP' ? PillKind.v : PillKind.p),
                          ]),
                          const SizedBox(height: 6),
                          Text(v.title, style: ts(15, w: FontWeight.w700, h: 1.25)),
                          const SizedBox(height: 3),
                          Text(v.doctor, style: ts(12, color: C.mute)),
                          const SizedBox(height: 10),
                          Wrap(spacing: 8, runSpacing: 6, children: [
                            for (final c in v.chips)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(color: const Color(0xFFF1F6F6), borderRadius: BorderRadius.circular(9)),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(c.$1, size: 14, color: C.p),
                                  const SizedBox(width: 5),
                                  Text(c.$2, style: ts(11.5, w: FontWeight.w600, color: const Color(0xFF41595D))),
                                ]),
                              ),
                          ]),
                        ]),
                      ),
                    ),
                  ),
                ]),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _stat(String n, String l) => Expanded(
        child: Container(
          height: 44,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(13)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(n, style: ts(18, w: FontWeight.w800, color: Colors.white)),
            const SizedBox(width: 6),
            Text(l, style: ts(12, color: Colors.white.withValues(alpha: .85), w: FontWeight.w600)),
          ]),
        ),
      );
}

// ======================================================================
// Visit detail (prescription)
// ======================================================================
class VisitDetailScreen extends StatelessWidget {
  final Visit v;
  const VisitDetailScreen(this.v, {super.key});

  @override
  Widget build(BuildContext context) {
    const vitals = [
      ('BP', '128/82', 'mmHg'),
      ('Pulse', '76', 'bpm'),
      ('Weight', '72', 'kg'),
      ('Temp', '98.4', '°F'),
      ('SpO₂', '98', '%'),
      ('Sugar', '112', 'mg/dL'),
    ];
    return SubPage(
      'Visit details',
      bottom: Btn('Download prescription', icon: Icons.download_rounded, onTap: () => toast(context, 'Prescription saved to your device')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            radius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(v.date, style: ts(11, w: FontWeight.w700, color: C.mute, ls: .4)),
                const Spacer(),
                Pill(v.type, kind: v.type == 'IP' ? PillKind.v : PillKind.p),
              ]),
              const SizedBox(height: 6),
              Text(v.title, style: ts(18, w: FontWeight.w800, h: 1.25, ls: -.2)),
              const SizedBox(height: 4),
              Text(v.doctor, style: ts(12.5, color: C.mute)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: C.pXL, borderRadius: BorderRadius.circular(14)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.assignment_rounded, size: 18, color: C.p),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('DIAGNOSIS', style: ts(10, w: FontWeight.w700, color: C.mute, ls: .6)),
                      const SizedBox(height: 2),
                      Text(v.title, style: ts(13.5, w: FontWeight.w700, color: C.pD)),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          const InfoNote('Allergy: Penicillin (rash). Please inform your doctor before any new medication.', icon: Icons.warning_amber_rounded, bg: C.redL, border: Color(0xFFF6C6C8), fg: C.red),
          const SectionTitle('Vitals'),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.3,
            children: [
              for (final t in vitals)
                AppCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(t.$1, style: ts(11, color: C.mute, w: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(t.$2, style: ts(18, w: FontWeight.w800, ls: -.4)),
                    Text(t.$3, style: ts(10, color: C.mute)),
                  ]),
                ),
            ],
          ),
          const SectionTitle('Medicines'),
          for (final m in kMeds) ...[
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                const Tile(Icons.medication_rounded, Tone.a, size: 44, radius: 14),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.name, style: ts(14, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(m.sig, style: ts(11.5, color: C.mute, h: 1.35)),
                  ]),
                ),
                const SizedBox(width: 8),
                Row(children: [_dot('M', m.morning), _dot('N', m.noon), _dot('E', m.night)]),
              ]),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          AppCard(
            color: C.amberL,
            shadow: false,
            border: Border.all(color: const Color(0xFFF7DDA0)),
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const Icon(Icons.event_repeat_rounded, color: Color(0xFFC77F00)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Review on 12 Dec 2026', style: ts(14, w: FontWeight.w700, color: C.amberD)),
                  Text('Bring your latest reports and medicine strips.', style: ts(12, color: const Color(0xFF8A6A1F), h: 1.4)),
                ]),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _dot(String t, bool on) => Container(
        width: 22,
        height: 22,
        margin: const EdgeInsets.only(left: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: on ? C.p : const Color(0xFFEDF2F2), shape: BoxShape.circle),
        child: Text(t, style: ts(10, w: FontWeight.w800, color: on ? Colors.white : const Color(0xFFA9BABD))),
      );
}
