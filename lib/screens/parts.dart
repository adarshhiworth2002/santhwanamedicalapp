import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

/// Shared list items used across multiple screens.
class DoctorCard extends StatelessWidget {
  final Doctor d;
  final VoidCallback onTap;
  final bool compact;
  const DoctorCard(this.d, {required this.onTap, this.compact = false, super.key});

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Avatar(d.avatar, size: 64, radius: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.name, style: ts(15.5, w: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(d.qual, style: ts(12, color: C.mute), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Wrap(spacing: 12, runSpacing: 4, children: [
                  _meta(Icons.star_rounded, '${d.rating}', C.amber),
                  _meta(Icons.work_history_rounded, '${d.years} yrs', C.mute),
                ]),
              ]),
            ),
          ]),
          if (!compact) ...[
            const SizedBox(height: 12),
            Container(height: 1, color: C.line),
            const SizedBox(height: 12),
            Row(children: [
              Icon(d.today ? Icons.bolt_rounded : Icons.schedule_rounded, size: 17, color: d.today ? C.green : C.mute),
              const SizedBox(width: 6),
              Expanded(
                child: Text('Next: ${d.next}', style: ts(12.5, w: FontWeight.w600, color: d.today ? const Color(0xFF117A39) : C.mute)),
              ),
              SizedBox(width: 108, child: Btn('Book slot', small: true, onTap: onTap)),
            ]),
          ],
        ]),
      );

  Widget _meta(IconData i, String t, Color c) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, size: 15, color: c),
        const SizedBox(width: 3),
        Text(t, style: ts(12, w: FontWeight.w600, color: const Color(0xFF41595D))),
      ]);
}

({IconData icon, Tone tone}) reportStyle(String kind) => switch (kind) {
      'lab' => (icon: Icons.water_drop_rounded, tone: Tone.b),
      'xray' => (icon: Icons.document_scanner_rounded, tone: Tone.v),
      'ct' => (icon: Icons.view_in_ar_rounded, tone: Tone.v),
      'mri' => (icon: Icons.psychology_rounded, tone: Tone.p),
      _ => (icon: Icons.hearing_rounded, tone: Tone.a),
    };

class ReportRow extends StatelessWidget {
  final Report r;
  final VoidCallback? onTap;
  const ReportRow(this.r, {this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    final st = reportStyle(r.kind);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(13),
      child: Row(children: [
        Tile(st.icon, st.tone, size: 46, radius: 14),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.title, style: ts(14.5, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text('${r.date} · ${r.by}', style: ts(11.5, color: C.mute)),
          ]),
        ),
        r.ready ? const Pill('Ready', kind: PillKind.g) : const Pill('Processing', kind: PillKind.a),
      ]),
    );
  }
}

Pill apptPill(String status) => switch (status) {
      'confirmed' => const Pill('Confirmed', kind: PillKind.g, icon: Icons.check_circle_rounded),
      'pending' => const Pill('Pending', kind: PillKind.a, icon: Icons.hourglass_top_rounded),
      'completed' => const Pill('Completed', kind: PillKind.n),
      _ => const Pill('Cancelled', kind: PillKind.r),
    };

/// Body wrapper that leaves room for the floating bottom nav on tab pages.
const double kNavSpace = 104;

/// Standard sub-page: gradient header with back button + body + optional bottom bar.
class SubPage extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? bottom;
  final Widget? fab;
  final Widget? headerExtra;
  final double headerExtraH;
  const SubPage(this.title, {required this.body, this.bottom, this.fab, this.headerExtra, this.headerExtraH = 0, super.key});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      floatingActionButton: fab,
      body: Column(children: [
        SizedBox(
          height: mq.padding.top + 4 + 46 + 20 + headerExtraH + (headerExtra != null ? 12 : 0),
          child: GradientHeader(
            bottom: 14,
            child: Column(children: [
              HeaderBar(title),
              if (headerExtra != null) ...[const SizedBox(height: 12), headerExtra!],
            ]),
          ),
        ),
        Expanded(child: body),
        if (bottom != null)
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + mq.padding.bottom),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.line))),
            child: bottom,
          ),
      ]),
    );
  }
}

/// Tab-page header (title + optional trailing + optional extra widget).
class TabHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget? extra;
  final double extraH;
  const TabHeader(this.title, {this.trailing, this.extra, this.extraH = 0, super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.of(context).padding.top + 4 + 46 + 24 + (extra != null ? extraH + 12 : 0),
        child: GradientHeader(
          bottom: 12,
          child: Column(children: [
            TabBarTitle(title, trailing: trailing),
            if (extra != null) ...[const SizedBox(height: 12), extra!],
          ]),
        ),
      );
}
