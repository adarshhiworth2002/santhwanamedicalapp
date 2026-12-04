import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'booking.dart';
import 'parts.dart';

class AppointmentsTab extends StatefulWidget {
  const AppointmentsTab({super.key});
  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  int _seg = 0;

  Doctor _doc(Appt a) => kDoctors.firstWhere((d) => d.name == a.doctor, orElse: () => kDoctors.first);

  void _cancel(Appt a) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('Cancel appointment?', style: ts(17, w: FontWeight.w800)),
        content: Text('${a.doctor}\n${a.date} · ${a.time}', style: ts(13.5, color: C.mute, h: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Keep', style: ts(14, w: FontWeight.w700, color: C.mute))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              AppState.i.cancel(a);
              toast(context, 'Appointment cancelled');
            },
            child: Text('Cancel it', style: ts(14, w: FontWeight.w700, color: C.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.i;
    final top = MediaQuery.of(context).padding.top;
    return ListenableBuilder(
      listenable: s,
      builder: (_, __) {
        final list = s.appts.where((a) => switch (_seg) {
              0 => a.status == 'confirmed' || a.status == 'pending',
              1 => a.status == 'completed',
              _ => a.status == 'cancelled',
            }).toList();
        return Column(children: [
          SizedBox(
            height: top + 4 + 46 + 12 + 44 + 26,
            child: GradientHeader(
              bottom: 8,
              child: Column(children: [
                TabBarTitle('Appointments', trailing: GlassBtn(Icons.add_rounded, onTap: () => go(context, const DepartmentsScreen()))),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    for (final (i, t) in ['Upcoming', 'Past', 'Cancelled'].indexed)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _seg = i),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: _seg == i ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(11)),
                            child: Text(t, style: ts(13, w: FontWeight.w700, color: _seg == i ? C.pD : Colors.white)),
                          ),
                        ),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Tile(Icons.event_busy_rounded, Tone.n, size: 64, radius: 22, iconSize: 30),
                      const SizedBox(height: 14),
                      Text('Nothing here yet', style: ts(15, w: FontWeight.w700)),
                    ]),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, kNavSpace + 20),
                    children: [
                      for (final a in list) ...[
                        _card(a),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
          ),
        ]);
      },
    );
  }

  Widget _card(Appt a) {
    final upcoming = a.status == 'confirmed' || a.status == 'pending';
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Column(children: [
        Row(children: [
          Avatar(a.avatar, size: 52, radius: 17),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.doctor, style: ts(15.5, w: FontWeight.w700)),
              Text('${a.dept} · ${a.reason}', style: ts(12, color: C.mute)),
            ]),
          ),
          apptPill(a.status),
        ]),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(color: const Color(0xFFF4F8F8), borderRadius: BorderRadius.circular(13)),
          child: Row(children: [
            const Icon(Icons.calendar_today_rounded, size: 15, color: C.mute),
            const SizedBox(width: 6),
            Text(a.date, style: ts(12.5, w: FontWeight.w700)),
            const SizedBox(width: 12),
            const Icon(Icons.access_time_rounded, size: 16, color: C.mute),
            const SizedBox(width: 5),
            Text(a.time, style: ts(12.5, w: FontWeight.w700)),
            const Spacer(),
            Text(a.token != null ? 'Token ${a.token}' : a.id, style: ts(11, w: FontWeight.w600, color: C.mute)),
          ]),
        ),
        if (a.status == 'pending') ...[
          const SizedBox(height: 10),
          const InfoNote('Waiting for the clinic to confirm this slot.', icon: Icons.hourglass_top_rounded, bg: C.amberL, border: Color(0xFFF7DDA0), fg: Color(0xFFC77F00)),
        ],
        const SizedBox(height: 13),
        if (upcoming)
          Row(children: [
            Expanded(child: Btn('Reschedule', kind: BtnKind.soft, small: true, icon: Icons.edit_calendar_rounded, onTap: () => go(context, SlotScreen(_doc(a))))),
            const SizedBox(width: 10),
            Expanded(child: Btn('Cancel', kind: BtnKind.danger, small: true, onTap: () => _cancel(a))),
          ])
        else
          Btn('Book again', kind: BtnKind.outline, small: true, icon: Icons.refresh_rounded, onTap: () => go(context, SlotScreen(_doc(a)))),
      ]),
    );
  }
}
