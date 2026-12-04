import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import 'appointments.dart';
import 'home.dart';
import 'profile.dart';
import 'visits.dart';

Route<void> shellRoute() => MaterialPageRoute(settings: const RouteSettings(name: 'shell'), builder: (_) => const Shell());

class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _items = [
    (Icons.home_rounded, Icons.home_outlined, 'Home'),
    (Icons.calendar_month_rounded, Icons.calendar_month_outlined, 'Appointments'),
    (Icons.history_rounded, Icons.history_rounded, 'Visits'),
    (Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = AppState.i;
    final bottom = MediaQuery.of(context).padding.bottom;
    return ListenableBuilder(
      listenable: s,
      builder: (_, __) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (s.tab != 0) {
            s.setTab(0);
          } else {
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
        extendBody: true,
        body: Stack(children: [
          IndexedStack(index: s.tab, children: const [HomeTab(), AppointmentsTab(), VisitsTab(), ProfileTab()]),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12 + bottom,
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: C.navy.withValues(alpha: .18), blurRadius: 30, offset: const Offset(0, 12)),
                  BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 4, offset: const Offset(0, 1)),
                ],
              ),
              child: Row(children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => s.setTab(i),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          height: 50,
                          padding: EdgeInsets.symmetric(horizontal: s.tab == i ? 10 : 6),
                          decoration: BoxDecoration(
                            gradient: s.tab == i ? kBtnGradient : null,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: s.tab == i ? [BoxShadow(color: C.p.withValues(alpha: .35), blurRadius: 14, offset: const Offset(0, 5))] : null,
                          ),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Stack(clipBehavior: Clip.none, children: [
                              Icon(s.tab == i ? _items[i].$1 : _items[i].$2, size: 23, color: s.tab == i ? Colors.white : const Color(0xFF7A9094)),
                              if (i == 1)
                                Positioned(
                                  top: -1,
                                  right: -2,
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(color: C.red, shape: BoxShape.circle, border: Border.all(color: s.tab == i ? C.p : Colors.white, width: 1.8)),
                                  ),
                                ),
                            ]),
                            const SizedBox(height: 2),
                            FittedBox(fit: BoxFit.scaleDown, child: Text(_items[i].$3, maxLines: 1, style: ts(10, w: FontWeight.w700, color: s.tab == i ? Colors.white : const Color(0xFF7A9094)))),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ]),
      ),
      ),
    );
  }
}
