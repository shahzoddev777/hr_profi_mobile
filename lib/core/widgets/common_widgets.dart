import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../error/api_exception.dart';
import '../theme/app_theme.dart';

/// Oq karta: yumshoq soya, katta radius.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  const AppCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(Tokens.radius),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F0F172A), blurRadius: 24, offset: Offset(0, 8))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Tokens.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  final String initials;
  final double size;
  final Color? color;
  final Color? dot;
  const Avatar(this.initials,
      {super.key, this.size = 44, this.color, this.dot});

  static const _palette = [
    Color(0xFF0F766E),
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
    Color(0xFF0891B2)
  ];

  @override
  Widget build(BuildContext context) {
    final c = color ??
        _palette[
            initials.codeUnits.fold<int>(0, (a, b) => a + b) % _palette.length];
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: c.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(size * 0.34)),
        child: Text(initials,
            style: TextStyle(
                color: c, fontWeight: FontWeight.w800, fontSize: size * 0.36)),
      ),
      if (dot != null)
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: size * 0.32,
            height: size * 0.32,
            decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5)),
          ),
        ),
    ]);
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Pill(this.text, {super.key, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4)
        ],
        Text(text,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 0, 10),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Tokens.ink,
                    letterSpacing: -0.2))),
        if (action != null)
          TextButton(
              onPressed: onAction,
              child: Text(action!,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
      ]),
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconBadge(this.icon, {super.key, required this.color, this.size = 42});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(size * 0.32)),
        child: Icon(icon, color: color, size: size * 0.5),
      );
}

class KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? hint;
  final VoidCallback? onTap;
  const KpiTile(
      {super.key,
      required this.label,
      required this.value,
      required this.icon,
      required this.color,
      this.hint,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconBadge(icon, color: color, size: 36),
          const Spacer(),
          if (onTap != null)
            const Icon(Icons.arrow_outward_rounded,
                size: 18, color: Tokens.muted),
        ]),
        const SizedBox(height: 14),
        Text(value,
            style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Tokens.ink,
                letterSpacing: -0.8,
                height: 1)),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Tokens.inkSoft)),
        if (hint != null) ...[
          const SizedBox(height: 2),
          Text(hint!,
              style: const TextStyle(fontSize: 12, color: Tokens.muted)),
        ],
      ]),
    );
  }
}

/// Gradientli sarlavha (bosh sahifalar tepasi).
class HeroHeader extends StatelessWidget {
  final Widget child;
  final Color color;
  final bool rounded;
  const HeroHeader(
      {super.key,
      required this.child,
      required this.color,
      this.rounded = true});

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(color);
    final dark =
        hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [color, dark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: rounded
            ? const BorderRadius.vertical(bottom: Radius.circular(32))
            : null,
      ),
      child: Stack(children: [
        Positioned(right: -40, top: -30, child: _blob(160)),
        Positioned(right: 60, bottom: -60, child: _blob(120)),
        SafeArea(
            bottom: false,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: child)),
      ]),
    );
  }

  Widget _blob(double s) => Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
          shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)));
}

/// Gradientli sarlavhadagi shaffof tugma (bildirishnoma, menyu).
class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final int badge;
  final String? tooltip;
  final VoidCallback onTap;
  const HeaderIconButton(
      {super.key,
      required this.icon,
      required this.onTap,
      this.badge = 0,
      this.tooltip});

  @override
  Widget build(BuildContext context) => GlassButton(
        tooltip: tooltip,
        onTap: onTap,
        child: Badge(
            isLabelVisible: badge > 0,
            label: Text(badge > 99 ? '99+' : '$badge'),
            child: Icon(icon, color: Colors.white, size: 22)),
      );
}

/// Sarlavhadagi "shisha" tugma: shaffof fon, ingichka chegara,
/// bosilganda biroz kichrayadi.
class GlassButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final String? tooltip;
  final double size;
  const GlassButton(
      {super.key,
      required this.child,
      required this.onTap,
      this.tooltip,
      this.size = 44});

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _down = false;

  void _press(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.size * 0.34);
    final button = AnimatedScale(
      scale: _down ? 0.9 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.white.withValues(alpha: _down ? 0.26 : 0.16),
        shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.22))),
        child: InkWell(
          borderRadius: radius,
          onTap: widget.onTap,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          child: SizedBox.square(
              dimension: widget.size, child: Center(child: widget.child)),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: widget.tooltip == null
          ? button
          : Tooltip(message: widget.tooltip, child: button),
    );
  }
}

/// Bosh sahifa sarlavhasining chap tomonidagi menyu tugmasi:
/// shell dagi yon menyuni (chapdan) ochadi. Keng ekranda menyu doimiy
/// ochiq turadi (drawer yo'q) — u holda tugma ko'rsatilmaydi.
class MenuHeaderButton extends StatelessWidget {
  const MenuHeaderButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold == null || !scaffold.hasDrawer) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GlassButton(
        tooltip: 'Menyu',
        onTap: scaffold.openDrawer,
        child: const _MenuGlyph(),
      ),
    );
  }
}

/// Zamonaviy menyu belgisi: uzunligi har xil uchta yumaloq chiziq.
class _MenuGlyph extends StatelessWidget {
  const _MenuGlyph();

  @override
  Widget build(BuildContext context) {
    Widget line(double w) => Container(
          width: w,
          height: 2.4,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(2)),
        );
    return SizedBox(
      width: 20,
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(20),
            const SizedBox(height: 4.5),
            line(13),
            const SizedBox(height: 4.5),
            line(17),
          ]),
    );
  }
}

/// Gradientli kichik karta (sahifa ichidagi ajratilgan blok).
class HeroCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  const HeroCard(
      {super.key,
      required this.child,
      required this.color,
      this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(color);
    final dark =
        hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor();
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Tokens.radius),
        gradient: LinearGradient(
            colors: [color, dark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
      ),
      child: child,
    );
  }
}

class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Color? track;
  final Widget? center;
  const ProgressRing(
      {super.key,
      required this.value,
      this.size = 64,
      this.stroke = 8,
      required this.color,
      this.track,
      this.center});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(value.clamp(0, 1), stroke, color,
              track ?? color.withValues(alpha: 0.14)),
          child: Center(child: center),
        ),
      );
}

class _RingPainter extends CustomPainter {
  final double v, stroke;
  final Color color, track;
  _RingPainter(this.v, this.stroke, this.color, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, p..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.v != v || old.color != color;
}

class MiniBars extends StatelessWidget {
  final List<int> values; // 0..100
  final List<String> labels;
  final Color color;
  const MiniBars(
      {super.key,
      required this.values,
      required this.labels,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child:
                  Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Text('${values[i]}',
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Tokens.inkSoft)),
                const SizedBox(height: 4),
                Container(
                  height: 70 * values[i] / 100,
                  decoration: BoxDecoration(
                    color: i == values.length - 1
                        ? color
                        : color.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 6),
                Text(labels[i],
                    style: const TextStyle(
                        fontSize: 11,
                        color: Tokens.muted,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
      ]),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? text;
  const EmptyState(
      {super.key, required this.icon, required this.title, this.text});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
        child: Column(children: [
          IconBadge(icon, color: Tokens.muted, size: 64),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Tokens.ink)),
          if (text != null) ...[
            const SizedBox(height: 6),
            Text(text!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Tokens.inkSoft)),
          ],
        ]),
      );
}

/// Ma'lumot yuklash: kutish / xato (qayta urinish) / natija.
class AsyncView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(
      BuildContext context, T data, Future<void> Function() reload) builder;
  const AsyncView({super.key, required this.load, required this.builder});

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = _data == null;
      _error = null;
    });
    try {
      final d = await widget.load();
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _data == null) {
      final msg = _error is ApiException
          ? (_error as ApiException).userMessage
          : '$_error';
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const EmptyState(
              icon: Icons.cloud_off_rounded, title: "Ma'lumot yuklanmadi"),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(msg, textAlign: TextAlign.center)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
              onPressed: _reload,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Qayta urinish')),
        ]),
      );
    }
    return widget.builder(context, _data as T, _reload);
  }
}

void toast(BuildContext context, String text, {bool error = false}) {
  // Keng ekranda xabar butun pastki chiziq bo'ylab cho'zilmasin.
  final wide = MediaQuery.sizeOf(context).width >= 700;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
        content: Text(text),
        width: wide ? 440 : null,
        backgroundColor: error ? Tokens.danger : Tokens.ink));
}

String errorText(Object e) => e is ApiException ? e.userMessage : '$e';

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const InfoRow(
      {super.key,
      required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Icon(icon, size: 20, color: Tokens.muted),
          const SizedBox(width: 14),
          Expanded(
              child:
                  Text(label, style: const TextStyle(color: Tokens.inkSoft))),
          Flexible(
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: Tokens.ink))),
        ]),
      );
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const MenuTile(
      {super.key,
      required this.icon,
      required this.color,
      required this.title,
      this.subtitle,
      this.trailing,
      this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Tokens.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(children: [
            IconBadge(icon, color: color, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Tokens.ink,
                            fontSize: 15)),
                    if (subtitle != null)
                      Text(subtitle!,
                          style: const TextStyle(
                              fontSize: 13, color: Tokens.muted)),
                  ]),
            ),
            trailing ??
                const Icon(Icons.chevron_right_rounded, color: Tokens.muted),
          ]),
        ),
      );
}
