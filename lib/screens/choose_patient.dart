import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'register.dart';
import 'shell.dart';

class ChoosePatientScreen extends StatefulWidget {
  const ChoosePatientScreen({super.key});
  @override
  State<ChoosePatientScreen> createState() => _ChoosePatientScreenState();
}

class _ChoosePatientScreenState extends State<ChoosePatientScreen> {
  final s = AppState.i;

  Future<void> _enter(int i) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logged_in', true);
    s.select(i);
    s.setTab(0);
    if (!mounted) return;
    Navigator.of(context).push(shellRoute());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        SizedBox(
          height: MediaQuery.of(context).padding.top + 136,
          child: GradientHeader(
            bottom: 22,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('Who is visiting today?', style: ts(24, w: FontWeight.w800, color: Colors.white, ls: -.4)),
              const SizedBox(height: 6),
              Text('Patients registered under +91 ${s.phone}', style: ts(13, color: Colors.white.withValues(alpha: .82))),
            ]),
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: s,
            builder: (_, __) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              children: [
                for (var i = 0; i < s.patients.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      onTap: () => _enter(i),
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        Avatar(s.patients[i].avatar, size: 56, radius: 18),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(s.patients[i].name, style: ts(16, w: FontWeight.w700)),
                            const SizedBox(height: 5),
                            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                              s.patients[i].pending ? const Pill('UHID pending', kind: PillKind.a) : UhidBadge(s.patients[i].uhid),
                              Text('${s.patients[i].age} yrs · ${s.patients[i].gender}', style: ts(12, color: C.mute)),
                            ]),
                          ]),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: C.mute),
                      ]),
                    ),
                  ),
                DashedCard(
                  onTap: () => go(context, const RegisterScreen()),
                  child: Row(children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: C.navy, borderRadius: BorderRadius.circular(18)),
                      child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Register new patient', style: ts(15.5, w: FontWeight.w700, color: C.pD)),
                        const SizedBox(height: 3),
                        Text('Add a family member as a new patient', style: ts(12, color: C.mute)),
                      ]),
                    ),
                    const Icon(Icons.add_rounded, color: C.p),
                  ]),
                ),
                const SizedBox(height: 18),
                const InfoNote('Each patient has a separate record. Pick the person you are booking or viewing records for.'),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
