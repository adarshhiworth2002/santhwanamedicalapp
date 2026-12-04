import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'avatar_svgs.dart';
import 'theme.dart';

void go(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(msg, style: ts(13, w: FontWeight.w600, color: Colors.white)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF0F2430),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(milliseconds: 1800),
    ));
}

// ---------------------------------------------------------------- tones
enum Tone { p, a, r, b, g, v, n }

Color toneFg(Tone t) => switch (t) {
      Tone.p => C.p,
      Tone.a => const Color(0xFFC77F00),
      Tone.r => C.red,
      Tone.b => C.blue,
      Tone.g => C.green,
      Tone.v => C.violet,
      Tone.n => C.mute,
    };

Color toneBg(Tone t) => switch (t) {
      Tone.p => C.pL,
      Tone.a => C.amberL,
      Tone.r => C.redL,
      Tone.b => C.blueL,
      Tone.g => C.greenL,
      Tone.v => C.violetL,
      Tone.n => const Color(0xFFEDF2F2),
    };

class Tile extends StatelessWidget {
  final IconData icon;
  final Tone tone;
  final double size, radius, iconSize;
  const Tile(this.icon, this.tone, {this.size = 48, this.radius = 15, this.iconSize = 22, super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: toneBg(tone), borderRadius: BorderRadius.circular(radius)),
        child: Icon(icon, size: iconSize, color: toneFg(tone)),
      );
}

// ---------------------------------------------------------------- pill
enum PillKind { g, a, r, b, p, v, n }

class Pill extends StatelessWidget {
  final String text;
  final PillKind kind;
  final IconData? icon;
  final Color? bg, fg;
  const Pill(this.text, {this.kind = PillKind.p, this.icon, this.bg, this.fg, super.key});

  @override
  Widget build(BuildContext context) {
    final (b, f) = switch (kind) {
      PillKind.g => (C.greenL, const Color(0xFF117A39)),
      PillKind.a => (C.amberL, C.amberD),
      PillKind.r => (C.redL, const Color(0xFFB3262B)),
      PillKind.b => (C.blueL, const Color(0xFF1F55C4)),
      PillKind.p => (C.pL, C.pD),
      PillKind.v => (C.violetL, const Color(0xFF5B3FC0)),
      PillKind.n => (const Color(0xFFEDF2F2), const Color(0xFF506569)),
    };
    final fc = fg ?? f;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: bg ?? b, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 12, color: fc), const SizedBox(width: 4)],
        Text(text, style: ts(11, w: FontWeight.w700, color: fc)),
      ]),
    );
  }
}

// ---------------------------------------------------------------- card
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  final double radius;
  final Border? border;
  final bool shadow;
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = Colors.white,
    this.radius = 18,
    this.border,
    this.shadow = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(color: color, borderRadius: r, boxShadow: shadow ? kShadow : null, border: border),
      child: Material(
        color: Colors.transparent,
        borderRadius: r,
        child: InkWell(borderRadius: r, onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

// ---------------------------------------------------------------- avatar
class Avatar extends StatelessWidget {
  final String id;
  final double size;
  final double radius;
  final bool circle;
  final bool ring;
  const Avatar(this.id, {this.size = 48, this.radius = 15, this.circle = false, this.ring = true, super.key});

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture.string(kAvatarSvg[id]!, fit: BoxFit.cover, width: size, height: size);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
        boxShadow: ring
            ? const [
                BoxShadow(color: Colors.white, spreadRadius: 2),
                BoxShadow(color: Color(0x2E0F3C46), blurRadius: 10, offset: Offset(0, 3)),
              ]
            : null,
      ),
      child: circle ? ClipOval(child: svg) : ClipRRect(borderRadius: BorderRadius.circular(radius), child: svg),
    );
  }
}

// ---------------------------------------------------------------- header
class HeaderPaint extends StatelessWidget {
  const HeaderPaint({super.key});

  Widget _circle(double d, double a) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: a)),
      );

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(children: [
          const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: kHeaderGradient))),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-1, -1),
                  radius: 1.15,
                  colors: [Color(0x6B0B2A5B), Color(0x000B2A5B)],
                ),
              ),
            ),
          ),
          Positioned(right: -60, top: -70, child: _circle(210, .08)),
          Positioned(right: 50, bottom: -60, child: _circle(120, .06)),
        ]),
      );
}

class GradientHeader extends StatelessWidget {
  final Widget child;
  final double bottom;
  const GradientHeader({required this.child, this.bottom = 18, super.key});

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const Positioned.fill(child: HeaderPaint()),
        Padding(
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 4, 20, bottom),
          child: child,
        ),
      ]);
}

class GlassBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool badge;
  final bool light;
  const GlassBtn(this.icon, {this.onTap, this.badge = false, this.light = false, super.key});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: light ? Colors.white : Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(12),
            border: light ? Border.all(color: C.line) : null,
          ),
          child: Stack(alignment: Alignment.center, children: [
            Icon(icon, size: 20, color: light ? C.ink : Colors.white),
            if (badge)
              Positioned(
                top: 8,
                right: 9,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: C.amber,
                    shape: BoxShape.circle,
                    border: Border.all(color: C.p, width: 2),
                  ),
                ),
              ),
          ]),
        ),
      );
}

class HeaderBar extends StatelessWidget {
  final String title;
  final bool back;
  final Widget? trailing;
  const HeaderBar(this.title, {this.back = true, this.trailing, super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: Row(children: [
          back ? GlassBtn(Icons.chevron_left_rounded, onTap: () => Navigator.maybePop(context)) : const SizedBox(width: 38),
          Expanded(child: Center(child: Text(title, style: ts(20, w: FontWeight.w700, color: Colors.white)))),
          trailing ?? const SizedBox(width: 38),
        ]),
      );
}

/// Tab header: left aligned title, optional trailing button.
class TabBarTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const TabBarTitle(this.title, {this.trailing, super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: Row(children: [
          Expanded(child: Text(title, style: ts(22, w: FontWeight.w700, color: Colors.white))),
          if (trailing != null) trailing!,
        ]),
      );
}

// ---------------------------------------------------------------- buttons
enum BtnKind { primary, soft, outline, danger }

class Btn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final IconData? icon;
  final bool trailing;
  final bool small;
  const Btn(this.label, {this.onTap, this.kind = BtnKind.primary, this.icon, this.trailing = false, this.small = false, super.key});

  @override
  Widget build(BuildContext context) {
    final h = small ? 38.0 : 50.0;
    final r = BorderRadius.circular(small ? 11 : 14);
    final (fg, bg, border) = switch (kind) {
      BtnKind.primary => (Colors.white, null as Color?, null as Border?),
      BtnKind.soft => (C.p, C.pL, null as Border?),
      BtnKind.outline => (C.p, Colors.white, Border.all(color: C.p, width: 1.5)),
      BtnKind.danger => (C.red, Colors.white, Border.all(color: const Color(0xFFF3B8BA), width: 1.5)),
    };
    final content = Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      if (icon != null && !trailing) ...[Icon(icon, size: small ? 16 : 20, color: fg), const SizedBox(width: 7)],
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: ts(small ? 13 : 15, w: FontWeight.w700, color: fg))),
      if (icon != null && trailing) ...[const SizedBox(width: 6), Icon(icon, size: 20, color: fg)],
    ]);
    return Opacity(
      opacity: onTap == null ? .5 : 1,
      child: Container(
        height: h,
        decoration: BoxDecoration(
          color: bg,
          gradient: kind == BtnKind.primary ? kBtnGradient : null,
          borderRadius: r,
          border: border,
          boxShadow: kind == BtnKind.primary
              ? [BoxShadow(color: C.p.withValues(alpha: .28), blurRadius: 18, offset: const Offset(0, 8))]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: r,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Padding(padding: EdgeInsets.symmetric(horizontal: small ? 14 : 18), child: Center(child: content)),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- misc
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Widget? trailing;
  const SectionTitle(this.title, {this.action, this.onAction, this.trailing, super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: ts(16, w: FontWeight.w700)),
          if (trailing != null) trailing!,
          if (action != null)
            GestureDetector(onTap: onAction, child: Text(action!, style: ts(12.5, w: FontWeight.w600, color: C.p))),
        ]),
      );
}

class Seg extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  const Seg(this.items, this.index, this.onChanged, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: const Color(0xFFE8EFEF), borderRadius: BorderRadius.circular(13)),
        child: Row(children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: i == index ? const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))] : null,
                  ),
                  child: Text(items[i], style: ts(12.5, w: FontWeight.w600, color: i == index ? C.pD : C.mute)),
                ),
              ),
            ),
        ]),
      );
}

class FilterChips extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  final List<IconData>? icons;
  final EdgeInsets padding;
  const FilterChips(this.items, this.index, this.onChanged,
      {this.icons, this.padding = const EdgeInsets.symmetric(horizontal: 20), super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: padding,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final on = i == index;
            return GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: on ? C.p : Colors.white,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: on ? C.p : C.line),
                ),
                child: Row(children: [
                  if (icons != null) ...[Icon(icons![i], size: 15, color: on ? Colors.white : const Color(0xFF41595D)), const SizedBox(width: 6)],
                  Text(items[i], style: ts(12.5, w: FontWeight.w600, color: on ? Colors.white : const Color(0xFF41595D))),
                ]),
              ),
            );
          },
        ),
      );
}

class InfoNote extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color bg, border, fg;
  const InfoNote(this.text,
      {this.icon = Icons.info_outline_rounded, this.bg = C.pXL, this.border = const Color(0xFFD4ECE8), this.fg = C.p, super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 16, color: fg)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: ts(11.5, color: C.mute, h: 1.5))),
        ]),
      );
}

class UhidBadge extends StatelessWidget {
  final String uhid;
  final bool onDark;
  const UhidBadge(this.uhid, {this.onDark = false, super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: onDark ? Colors.white.withValues(alpha: .18) : C.navyL,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text('UHID $uhid', style: ts(11, w: FontWeight.w700, color: onDark ? Colors.white : C.navy, ls: .3)),
      );
}

class Field extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final bool focused;
  final int maxLines;
  final TextInputType? keyboard;
  final Widget? prefix;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? formatters;
  const Field(this.icon, this.label,
      {this.formatters, this.controller, this.hint, this.focused = false, this.maxLines = 1, this.keyboard, this.prefix, this.onChanged, super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: maxLines > 1 ? 12 : 0),
        constraints: BoxConstraints(minHeight: maxLines > 1 ? 78 : 56),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: focused ? C.p : C.line, width: 1.5),
        ),
        child: Row(crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 4 : 0),
            child: Icon(icon, size: 20, color: focused ? C.p : C.mute),
          ),
          const SizedBox(width: 10),
          if (prefix != null) prefix!,
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: ts(11, w: FontWeight.w600, color: C.mute)),
              TextField(
                controller: controller,
                maxLines: maxLines,
                minLines: 1,
                keyboardType: keyboard,
                onChanged: onChanged,
                inputFormatters: formatters,
                style: ts(15.5, w: FontWeight.w600),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.only(top: 2, bottom: 6),
                  hintText: hint,
                  hintStyle: ts(15, color: const Color(0xFF9BB0B2)),
                ),
              ),
            ]),
          ),
        ]),
      );
}

Widget sectionLabel(String t) => Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Text(t, style: ts(12, w: FontWeight.w700, color: C.mute, ls: .4)),
    );

// ---------------------------------------------------------------- dashed border card
class DashedCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  const DashedCard({required this.child, this.onTap, this.padding = const EdgeInsets.all(16), super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashPainter(),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18));
    final bgPaint = Paint()..color = C.pXL;
    canvas.drawRRect(rr, bgPaint);
    final path = Path()..addRRect(rr);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = C.pM.withValues(alpha: .6);
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
