import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Colour tokens (same as the HTML design: brand green + soft navy accent).
class C {
  static const p = Color(0xFF0F766E);
  static const pD = Color(0xFF0A4F4A);
  static const pM = Color(0xFF14938A);
  static const pL = Color(0xFFE3F3F1);
  static const pXL = Color(0xFFF0F9F8);
  static const navy = Color(0xFF0B2A5B);
  static const navyL = Color(0xFFE6ECF7);
  static const amber = Color(0xFFF59E0B);
  static const amberL = Color(0xFFFEF3DC);
  static const amberD = Color(0xFF9A6200);
  static const red = Color(0xFFE5484D);
  static const redL = Color(0xFFFDE9EA);
  static const blue = Color(0xFF2F6FED);
  static const blueL = Color(0xFFE8EFFE);
  static const green = Color(0xFF16A34A);
  static const greenL = Color(0xFFE1F6E8);
  static const violet = Color(0xFF7C5CE0);
  static const violetL = Color(0xFFEFEAFC);
  static const ink = Color(0xFF102A33);
  static const mute = Color(0xFF66808A);
  static const line = Color(0xFFE3EBEC);
  static const bg = Color(0xFFF4F8F8);
}

const List<BoxShadow> kShadow = [
  BoxShadow(color: Color(0x0A0F3C46), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x12103C46), blurRadius: 22, offset: Offset(0, 8)),
];

const LinearGradient kBtnGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [C.pM, C.p],
);

const LinearGradient kHeaderGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF14907F), Color(0xFF0F766E), Color(0xFF0B5E58)],
);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: C.p, primary: C.p, surface: Colors.white);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: C.bg,
    splashFactory: InkRipple.splashFactory,
    textTheme: ThemeData.light().textTheme.apply(bodyColor: C.ink, displayColor: C.ink),
    dividerColor: C.line,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

TextStyle ts(double size, {FontWeight w = FontWeight.w500, Color color = C.ink, double? h, double? ls}) =>
    TextStyle(fontSize: size, fontWeight: w, color: color, height: h, letterSpacing: ls);
