import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'booking.dart';
import 'parts.dart';
import 'profile.dart';
import 'records.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.i;
    final top = MediaQuery.of(context).padding.top;
    final hdrH = top + 4 + 52 + 18 + 74;
    return ListenableBuilder(
      listenable: s,
      builder: (_, __) {
        final p = s.patient;
        final next = s.appts.where((a) => a.status == 'confirmed').firstOrNull ?? s.appts.where((a) => a.status == 'pending').firstOrNull;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: kNavSpace + 20),
          child: Stack(children: [
            Positioned(left: 0, right: 0, top: 0, height: hdrH, child: const HeaderPaint()),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // header row
              Padding(
                padding: EdgeInsets.fromLTRB(20, top + 4, 20, 0),
                child: SizedBox(
                  height: 52,
                  child: Row(children: [
                    GestureDetector(onTap: () => s.setTab(3), child: Avatar(p.avatar, size: 48, radius: 16)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_greeting, style: ts(12, color: Colors.white.withValues(alpha: .8))),
                        const SizedBox(height: 1),
                        Text(p.name, style: ts(18, w: FontWeight.w800, color: Colors.white, ls: -.2), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                    UhidBadge(p.uhid, onDark: true),
                    const SizedBox(width: 10),
                    GlassBtn(Icons.notifications_rounded, badge: true, onTap: () => go(context, const NotificationsScreen())),
                  ]),
                ),
              ),
              const SizedBox(height: 18),
              // next appointment
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: next == null ? _bookCta(context) : _nextCard(context, next, s),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 22),
                  _quick(context, s),
                  SectionTitle('Departments', action: 'See all', onAction: () => go(context, const DepartmentsScreen())),
                ]),
              ),
              SizedBox(
                height: 128,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: kDepts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final d = kDepts[i];
                    return SizedBox(
                      width: 124,
                      child: AppCard(
                        onTap: () => go(context, DoctorsScreen(d)),
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Tile(d.icon, d.tone, size: 44, radius: 14),
                          const Spacer(),
                          Text(d.name, style: ts(13.5, w: FontWeight.w700, h: 1.2), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text('${d.doctors.length} doctors', style: ts(11.5, color: C.mute)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SectionTitle('Top doctors today', action: 'View all', onAction: () => go(context, const DepartmentsScreen(initial: 1))),
                  for (final d in kDoctors.where((d) => d.today).take(2)) ...[
                    DoctorCard(d, onTap: () => go(context, SlotScreen(d))),
                    const SizedBox(height: 12),
                  ],
                  SectionTitle('Latest vitals', action: 'Trends', onAction: () => go(context, const VitalsScreen())),
                  Row(children: [
                    _vital(context, 'BP', '128/82', 'mmHg', Icons.favorite_rounded, Tone.r),
                    const SizedBox(width: 10),
                    _vital(context, 'Sugar', '112', 'mg/dL', Icons.water_drop_rounded, Tone.a),
                    const SizedBox(width: 10),
                    _vital(context, 'Weight', '72', 'kg', Icons.monitor_weight_rounded, Tone.b),
                  ]),
                  const SizedBox(height: 14),
                  AppCard(
                    color: C.amberL,
                    shadow: false,
                    border: Border.all(color: const Color(0xFFF7DDA0)),
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.schedule_rounded, color: Color(0xFFC77F00)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Follow-up due on 12 Dec', style: ts(14, w: FontWeight.w700, color: C.amberD)),
                          const SizedBox(height: 2),
                          Text('Dr. Anitha Menon · Diabetes review', style: ts(12, color: const Color(0xFF8A6A1F))),
                        ]),
                      ),
                      SizedBox(width: 78, child: Btn('Book', small: true, onTap: () => go(context, SlotScreen(kDoctors.first)))),
                    ]),
                  ),
                  SectionTitle('Recent reports', action: 'All', onAction: () => go(context, const ReportsScreen())),
                  for (final r in kReports.take(2)) ...[
                    ReportRow(r, onTap: () => go(context, ReportDetailScreen(r))),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
            ]),
          ]),
        );
      },
    );
  }

  Widget _bookCta(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(18),
        radius: 22,
        child: Row(children: [
          const Tile(Icons.calendar_month_rounded, Tone.p, size: 52, radius: 17),
          const SizedBox(width: 14),
          Expanded(child: Text('No upcoming appointments', style: ts(15, w: FontWeight.w700))),
          SizedBox(width: 90, child: Btn('Book', small: true, onTap: () => go(context, const DepartmentsScreen()))),
        ]),
      );

  Widget _nextCard(BuildContext context, Appt a, AppState s) => AppCard(
        radius: 22,
        padding: const EdgeInsets.all(16),
        onTap: () => s.setTab(1),
        child: Column(children: [
          Row(children: [
            Avatar(a.avatar, size: 52, radius: 17),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('NEXT APPOINTMENT', style: ts(10, w: FontWeight.w700, color: C.mute, ls: .8)),
                const SizedBox(height: 2),
                Text(a.doctor, style: ts(16, w: FontWeight.w800, ls: -.2)),
                Text('${a.dept} · ${a.reason}', style: ts(12, color: C.mute)),
              ]),
            ),
            apptPill(a.status),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(color: C.pXL, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.calendar_today_rounded, size: 16, color: C.p),
              const SizedBox(width: 7),
              Text(a.date, style: ts(12.5, w: FontWeight.w700, color: C.pD)),
              const SizedBox(width: 14),
              const Icon(Icons.access_time_rounded, size: 17, color: C.p),
              const SizedBox(width: 6),
              Text(a.time, style: ts(12.5, w: FontWeight.w700, color: C.pD)),
              const Spacer(),
              if (a.token != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: C.navy, borderRadius: BorderRadius.circular(8)),
                  child: Text('Token ${a.token}', style: ts(11, w: FontWeight.w700, color: Colors.white)),
                ),
            ]),
          ),
        ]),
      );

  Widget _quick(BuildContext context, AppState s) {
    final items = <(IconData, Tone, String, VoidCallback)>[
      (Icons.add_circle_rounded, Tone.p, 'Book', () => go(context, const DepartmentsScreen())),
      (Icons.calendar_month_rounded, Tone.b, 'Appointments', () => s.setTab(1)),
      (Icons.water_drop_rounded, Tone.v, 'Reports', () => go(context, const ReportsScreen())),
      (Icons.monitor_heart_rounded, Tone.r, 'Vitals', () => go(context, const VitalsScreen())),
      (Icons.credit_card_rounded, Tone.g, 'Payments', () => go(context, const PaymentsScreen())),
      (Icons.bed_rounded, Tone.a, 'Admission', () => go(context, const AdmissionScreen())),
    ];
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: 100),
      children: [
        for (final it in items)
          AppCard(
            onTap: it.$4,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Tile(it.$1, it.$2, size: 44, radius: 14, iconSize: 23),
              const SizedBox(height: 8),
              Text(it.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, w: FontWeight.w700, color: const Color(0xFF30484D))),
            ]),
          ),
      ],
    );
  }

  Widget _vital(BuildContext context, String l, String v, String u, IconData ic, Tone t) => Expanded(
        child: AppCard(
          onTap: () => go(context, const VitalsScreen()),
          padding: const EdgeInsets.all(13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tile(ic, t, size: 32, radius: 10, iconSize: 17),
            const SizedBox(height: 10),
            Text(l, style: ts(11.5, color: C.mute, w: FontWeight.w600)),
            const SizedBox(height: 1),
            Text(v, style: ts(18, w: FontWeight.w800, ls: -.4)),
            Text(u, style: ts(10.5, color: C.mute)),
          ]),
        ),
      );
}
