import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'parts.dart';

// ======================================================================
// Departments
// ======================================================================
class DepartmentsScreen extends StatefulWidget {
  /// 0 = by department, 1 = all doctors
  final int initial;
  const DepartmentsScreen({this.initial = 0, super.key});
  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  late int _mode = widget.initial;
  int _dept = 0; // 0 = All, else kDepts[_dept-1]
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return SubPage(
      'Book appointment',
      headerExtraH: 44,
      headerExtra: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          for (final (i, t) in ['By department', 'All doctors'].indexed)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _mode = i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _mode == i ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(11)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(i == 0 ? Icons.apartment_rounded : Icons.people_alt_rounded, size: 16, color: _mode == i ? C.pD : Colors.white),
                    const SizedBox(width: 6),
                    Text(t, style: ts(13, w: FontWeight.w700, color: _mode == i ? C.pD : Colors.white)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
      body: _mode == 0 ? _byDept(bottom) : _allDoctors(bottom),
    );
  }

  Widget _byDept(double bottom) => ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottom),
        children: [
          Text('Choose a department to see its doctors', style: ts(13, color: C.mute)),
          const SizedBox(height: 14),
          for (final d in kDepts) ...[
            AppCard(
              onTap: () => go(context, DoctorsScreen(d)),
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Tile(d.icon, d.tone, size: 54, radius: 17, iconSize: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(d.name, style: ts(15.5, w: FontWeight.w700))),
                      Pill(d.avail, kind: d.availToday ? PillKind.g : PillKind.n, icon: d.availToday ? Icons.bolt_rounded : null),
                    ]),
                    const SizedBox(height: 3),
                    Text(d.blurb, style: ts(12, color: C.mute, h: 1.35), maxLines: 2),
                    const SizedBox(height: 6),
                    Text('${d.doctors.length} doctors', style: ts(11.5, w: FontWeight.w700, color: C.p)),
                  ]),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: C.mute),
              ]),
            ),
            const SizedBox(height: 12),
          ],
        ],
      );

  Widget _allDoctors(double bottom) {
    final q = _q.text.trim().toLowerCase();
    final docs = kDoctors.where((d) {
      final okDept = _dept == 0 || d.dept == kDepts[_dept - 1].name;
      final okQ = q.isEmpty || d.name.toLowerCase().contains(q) || d.dept.toLowerCase().contains(q) || d.qual.toLowerCase().contains(q);
      return okDept && okQ;
    }).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.line, width: 1.5)),
          child: Row(children: [
            const Icon(Icons.search_rounded, size: 20, color: C.mute),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _q,
                onChanged: (_) => setState(() {}),
                style: ts(14.5, w: FontWeight.w600),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: 'Search doctor or speciality',
                  hintStyle: ts(14, color: const Color(0xFF9BB0B2)),
                ),
              ),
            ),
            if (q.isNotEmpty)
              GestureDetector(
                onTap: () => setState(_q.clear),
                child: const Icon(Icons.close_rounded, size: 18, color: C.mute),
              ),
          ]),
        ),
      ),
      FilterChips(['All', for (final d in kDepts) d.name], _dept, (i) => setState(() => _dept = i)),
      const SizedBox(height: 4),
      Expanded(
        child: docs.isEmpty
            ? Center(child: Text('No doctors found', style: ts(14, w: FontWeight.w600, color: C.mute)))
            : ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                children: [
                  Text('${docs.length} doctors', style: ts(12.5, w: FontWeight.w700, color: C.mute)),
                  const SizedBox(height: 10),
                  for (final d in docs) ...[
                    DoctorCard(d, onTap: () => go(context, SlotScreen(d))),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
      ),
    ]);
  }
}

// ======================================================================
// Doctors in a department
// ======================================================================
class DoctorsScreen extends StatelessWidget {
  final Dept dept;
  const DoctorsScreen(this.dept, {super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final docs = dept.doctors;
    return Scaffold(
      body: Column(children: [
        SizedBox(
          height: top + 66 + 22,
          child: GradientHeader(bottom: 6, child: HeaderBar(dept.name)),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + MediaQuery.of(context).padding.bottom),
            children: [
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Tile(dept.icon, dept.tone, size: 46, radius: 15),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${docs.length} doctors available', style: ts(14.5, w: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(dept.hours, style: ts(11.5, color: C.mute)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              for (final d in docs) ...[
                DoctorCard(d, onTap: () => go(context, SlotScreen(d))),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ]),
    );
  }
}

// ======================================================================
// Slot picker / request appointment
// ======================================================================
class SlotScreen extends StatefulWidget {
  final Doctor doc;
  const SlotScreen(this.doc, {super.key});
  @override
  State<SlotScreen> createState() => _SlotScreenState();
}

class _SlotScreenState extends State<SlotScreen> {
  static final _today = DateTime(2026, 12, 4);
  static const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _mo = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _groups = [
    ('Morning', Icons.wb_sunny_rounded, ['09:00 AM', '09:30 AM', '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM']),
    ('Afternoon', Icons.light_mode_rounded, ['12:00 PM', '12:30 PM', '02:00 PM', '02:30 PM', '03:00 PM', '03:30 PM']),
    ('Evening', Icons.nights_stay_rounded, ['04:00 PM', '04:30 PM', '05:00 PM', '05:30 PM']),
  ];
  static const _reasons = ['Consultation', 'Follow-up', 'Report review', 'Fever / pain', 'Other'];

  int _day = 0;
  String? _slot;
  _SlotState? _blocked;
  int _reason = 0;
  int _forP = AppState.i.current;

  DateTime _date(int i) => _today.add(Duration(days: i));
  bool _closed(int i) => _date(i).weekday == DateTime.sunday;

  _SlotState _slotState(int day, int g, int k) {
    if (day == 0 && g < 2) return _SlotState.exceeded; // already past today
    if ((day * 3 + g * 2 + k) % 5 == 0) return _SlotState.filled;
    return _SlotState.available;
  }

  String _label(int i) => i == 0 ? 'Today, ${_date(i).day} ${_mo[_date(i).month - 1]}' : '${_wd[_date(i).weekday - 1]}, ${_date(i).day} ${_mo[_date(i).month - 1]}';

  void _submit() {
    final s = AppState.i;
    final d = widget.doc;
    s.addAppt(Appt('REQ-2026-${(460 + s.appts.length).toString().padLeft(4, '0')}', d.name, d.dept, _reasons[_reason], _label(_day), _slot!, d.avatar, 'pending'));
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(color: C.greenL, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, size: 40, color: C.green),
            ),
            const SizedBox(height: 16),
            Text('Request sent', style: ts(19, w: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('${d.name}\n${_label(_day)} · $_slot', textAlign: TextAlign.center, style: ts(13.5, w: FontWeight.w600, h: 1.5)),
            const SizedBox(height: 10),
            Text('The clinic will confirm your slot shortly.', textAlign: TextAlign.center, style: ts(12.5, color: C.mute, h: 1.5)),
            const SizedBox(height: 20),
            Btn('View appointments', onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).popUntil((r) => r.settings.name == 'shell' || r.isFirst);
              s.setTab(1);
            }),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final d = widget.doc;
    final s = AppState.i;
    final slotW = (mq.size.width.clamp(0, 430) - 40 - 20) / 3;
    return Scaffold(
      body: Column(children: [
        SizedBox(
          height: mq.padding.top + 66 + 22,
          child: GradientHeader(bottom: 6, child: const HeaderBar('Book appointment')),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Avatar(d.avatar, size: 60, radius: 19),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(d.name, style: ts(16, w: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text('${d.dept} · ${d.qual.split('·').first.trim()}', style: ts(12, color: C.mute)),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.star_rounded, size: 15, color: C.amber),
                        Text(' ${d.rating}', style: ts(12, w: FontWeight.w700)),
                        const SizedBox(width: 12),
                        Text('${d.years} yrs exp', style: ts(12, w: FontWeight.w700, color: C.mute)),
                      ]),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              sectionLabel('SELECT DATE'),
              SizedBox(
                height: 78,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: 8,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final on = i == _day;
                    final closed = _closed(i);
                    return GestureDetector(
                      onTap: closed ? null : () => setState(() { _day = i; _slot = null; _blocked = null; }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 58,
                        decoration: BoxDecoration(
                          color: on ? null : Colors.white,
                          gradient: on ? kBtnGradient : null,
                          borderRadius: BorderRadius.circular(18),
                          border: on ? null : Border.all(color: C.line),
                          boxShadow: on ? [BoxShadow(color: C.p.withValues(alpha: .3), blurRadius: 14, offset: const Offset(0, 6))] : null,
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(i == 0 ? 'Today' : _wd[_date(i).weekday - 1], style: ts(11, w: FontWeight.w600, color: on ? Colors.white70 : (closed ? const Color(0xFFB4C3C5) : C.mute))),
                          const SizedBox(height: 4),
                          Text('${_date(i).day}', style: ts(20, w: FontWeight.w800, color: on ? Colors.white : (closed ? const Color(0xFFB4C3C5) : C.ink))),
                          if (closed) Text('Closed', style: ts(8.5, w: FontWeight.w600, color: const Color(0xFFB4C3C5))),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              for (var g = 0; g < _groups.length; g++) ...[
                Row(children: [
                  Icon(_groups[g].$2, size: 16, color: C.p),
                  const SizedBox(width: 6),
                  Text(_groups[g].$1.toUpperCase(), style: ts(12, w: FontWeight.w700, color: C.mute, ls: .4)),
                ]),
                const SizedBox(height: 10),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  for (var k = 0; k < _groups[g].$3.length; k++) _slotChip(_groups[g].$3[k], slotW, _slotState(_day, g, k)),
                ]),
                const SizedBox(height: 18),
              ],
              sectionLabel('BOOKING FOR'),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: s.patients.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final on = i == _forP;
                    return GestureDetector(
                      onTap: () => setState(() => _forP = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.fromLTRB(6, 0, 14, 0),
                        decoration: BoxDecoration(
                          color: on ? C.pL : Colors.white,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: on ? C.p : C.line, width: 1.5),
                        ),
                        child: Row(children: [
                          Avatar(s.patients[i].avatar, size: 30, circle: true, ring: false),
                          const SizedBox(width: 8),
                          Text(s.patients[i].name.split(' ').first, style: ts(13, w: FontWeight.w700, color: on ? C.pD : C.ink)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              sectionLabel('REASON FOR VISIT'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < _reasons.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _reason = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: i == _reason ? C.p : Colors.white,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: i == _reason ? C.p : C.line, width: 1.5),
                      ),
                      child: Text(_reasons[i], style: ts(12.5, w: FontWeight.w600, color: i == _reason ? Colors.white : const Color(0xFF41595D))),
                    ),
                  ),
              ]),
              const SizedBox(height: 18),
              const InfoNote('This is a request. The clinic will confirm your slot.', icon: Icons.verified_user_rounded),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + mq.padding.bottom),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.line))),
          child: _blocked != null
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: C.redL,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF6C6C8)),
                  ),
                  child: Row(children: [
                    Icon(
                      _blocked == _SlotState.filled ? Icons.event_busy_rounded : Icons.schedule_rounded,
                      color: C.red,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _blocked == _SlotState.filled
                            ? 'Sorry, this slot is already booked. Please choose another time.'
                            : 'This time has already passed. Please pick a later slot.',
                        style: ts(13, w: FontWeight.w600, color: C.red, h: 1.35),
                      ),
                    ),
                  ]),
                )
              : Btn(
                  _slot == null ? 'Select a time slot' : 'Request · ${_label(_day).split(',').first}, $_slot',
                  icon: Icons.send_rounded,
                  onTap: _slot == null ? null : _submit,
                ),
        ),
      ]),
    );
  }

  Widget _slotChip(String t, double w, _SlotState state) {
    final selected = _slot == t && state == _SlotState.available;
    final blockedOn = _blocked != null && _slot == t && state != _SlotState.available;
    final Color bg;
    final Color border;
    final Color fg;
    switch (state) {
      case _SlotState.available:
        bg = selected ? C.p : C.greenL;
        border = selected ? C.p : const Color(0xFFA7DFB8);
        fg = selected ? Colors.white : const Color(0xFF117A39);
      case _SlotState.filled:
      case _SlotState.exceeded:
        bg = C.redL;
        border = blockedOn ? C.red : const Color(0xFFF6C6C8);
        fg = C.red;
    }
    return GestureDetector(
      onTap: () => setState(() {
        if (state == _SlotState.available) {
          _slot = t;
          _blocked = null;
        } else {
          _slot = t;
          _blocked = state;
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: w,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: border, width: blockedOn ? 2 : 1.5),
        ),
        child: Text(t, style: ts(12.5, w: FontWeight.w700, color: fg)),
      ),
    );
  }
}

enum _SlotState { available, filled, exceeded }
