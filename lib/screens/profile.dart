import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login.dart';
import 'parts.dart';
import 'records.dart';
import 'register.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logged_in', false);
    if (!context.mounted) return;
    AppState.i.setTab(0);
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.i;
    final top = MediaQuery.of(context).padding.top;
    final hdrH = top + 4 + 46 + 78;
    return ListenableBuilder(
      listenable: s,
      builder: (_, __) {
        final p = s.patient;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: kNavSpace + 20),
          child: Stack(children: [
            Positioned(left: 0, right: 0, top: 0, height: hdrH, child: const HeaderPaint()),
            Padding(
              padding: EdgeInsets.fromLTRB(20, top + 4, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const TabBarTitle('Profile'),
                const SizedBox(height: 14),
                // UHID card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(colors: [Color(0xFF0B2A5B), Color(0xFF0F4C6B), C.p], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    boxShadow: [BoxShadow(color: C.navy.withValues(alpha: .3), blurRadius: 28, offset: const Offset(0, 14))],
                  ),
                  child: Column(children: [
                    Row(children: [
                      Avatar(p.avatar, size: 66, radius: 21),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: ts(19, w: FontWeight.w800, color: Colors.white, ls: -.3)),
                          const SizedBox(height: 3),
                          Text('${p.age} yrs · ${p.gender}', style: ts(12.5, color: Colors.white70)),
                        ]),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: CustomPaint(size: const Size(52, 52), painter: _QrPainter()),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('UHID', style: ts(10, w: FontWeight.w700, color: Colors.white60, ls: 1)),
                          Text(p.uhid, style: ts(16, w: FontWeight.w800, color: Colors.white, ls: .8)),
                        ]),
                        const Spacer(),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('Mobile', style: ts(10, w: FontWeight.w700, color: Colors.white60, ls: 1)),
                          Text('+91 ${s.phone}', style: ts(13, w: FontWeight.w700, color: Colors.white)),
                        ]),
                      ]),
                    ),
                  ]),
                ),
                const SectionTitle('Patients on this number'),
                SizedBox(
                  height: 96,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i < s.patients.length; i++)
                        GestureDetector(
                          onTap: () {
                            s.select(i);
                            toast(context, 'Switched to ${s.patients[i].name}');
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 148,
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: i == s.current ? C.p : Colors.transparent, width: 2),
                              boxShadow: kShadow,
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                              Row(children: [
                                Avatar(s.patients[i].avatar, size: 34, circle: true, ring: false),
                                const SizedBox(width: 8),
                                Expanded(child: Text(s.patients[i].name.split(' ').first, style: ts(13.5, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                if (i == s.current) const Icon(Icons.check_circle_rounded, size: 18, color: C.p),
                              ]),
                              const SizedBox(height: 8),
                              s.patients[i].pending ? const Pill('UHID pending', kind: PillKind.a) : UhidBadge(s.patients[i].uhid),
                            ]),
                          ),
                        ),
                      GestureDetector(
                        onTap: () => go(context, const RegisterScreen()),
                        child: SizedBox(
                          width: 118,
                          child: DashedCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(color: C.navy, borderRadius: BorderRadius.circular(11)),
                                child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                              ),
                              const SizedBox(height: 7),
                              Text('Register new', style: ts(11.5, w: FontWeight.w700, color: C.pD)),
                            ]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                AppCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(children: [
                    _menu(Icons.person_rounded, Tone.p, 'Personal details', () => toast(context, 'Personal details')),
                    _menu(Icons.credit_card_rounded, Tone.g, 'Payment history', () => go(context, const PaymentsScreen())),
                    _menu(Icons.health_and_safety_rounded, Tone.b, 'Insurance & VSSC', () => toast(context, 'Insurance & VSSC')),
                    _menu(Icons.notifications_active_rounded, Tone.a, 'Reminders', () => go(context, const NotificationsScreen())),
                    _menu(Icons.lock_rounded, Tone.v, 'Privacy & security', () => toast(context, 'Privacy & security')),
                    _menu(Icons.support_agent_rounded, Tone.p, 'Help & support', () => toast(context, 'Help & support'), last: true),
                  ]),
                ),
                const SizedBox(height: 16),
                Btn('Log out', kind: BtnKind.danger, icon: Icons.logout_rounded, onTap: () => _logout(context)),
                const SizedBox(height: 14),
                Center(child: Text('Santhwana Hospital · v1.0', style: ts(11, color: C.mute))),
              ]),
            ),
          ]),
        );
      },
    );
  }

  Widget _menu(IconData i, Tone t, String label, VoidCallback onTap, {bool last = false}) => InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: C.line))),
          child: Row(children: [
            Tile(i, t, size: 38, radius: 12, iconSize: 19),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: ts(14.5, w: FontWeight.w600))),
            const Icon(Icons.chevron_right_rounded, color: C.mute),
          ]),
        ),
      );
}

class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const n = 21;
    final c = size.width / n;
    final p = Paint()..color = C.navy;
    bool finder(int x, int y) => (x < 7 && y < 7) || (x > 13 && y < 7) || (x < 7 && y > 13);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        bool on;
        if (finder(x, y)) {
          final fx = x > 13 ? x - 14 : x, fy = y > 13 ? y - 14 : y;
          on = fx == 0 || fx == 6 || fy == 0 || fy == 6 || (fx >= 2 && fx <= 4 && fy >= 2 && fy <= 4);
        } else {
          on = ((x * 7 + y * 13 + x * y) % 5) < 2;
        }
        if (on) canvas.drawRect(Rect.fromLTWH(x * c, y * c, c + .3, c + .3), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ======================================================================
// Notifications
// ======================================================================
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = kNotifs.where((n) => n.$6).toList();
    final earlier = kNotifs.where((n) => !n.$6).toList();
    Widget row(n) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tile(n.$1, n.$2, size: 42, radius: 13, iconSize: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(n.$3, style: ts(14, w: FontWeight.w700, h: 1.3)),
                  const SizedBox(height: 3),
                  Text(n.$4, style: ts(12, color: C.mute, h: 1.45)),
                ]),
              ),
              if (n.$5)
                Container(
                  margin: const EdgeInsets.only(top: 5, left: 6),
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(color: C.p, shape: BoxShape.circle),
                ),
            ]),
          ),
        );
    return SubPage(
      'Notifications',
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + MediaQuery.of(context).padding.bottom),
        children: [
          sectionLabel('TODAY'),
          for (final n in today) row(n),
          const SizedBox(height: 8),
          sectionLabel('EARLIER'),
          for (final n in earlier) row(n),
        ],
      ),
    );
  }
}
