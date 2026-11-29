import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// The BudgetCo mark, "Open Pitaka": an open wallet with a green peso bill and a
/// gold coin rising out of the stitched pocket, and a gold snap.
/// [onTile] draws the small icon version (white wallet on a navy tile, no fine details).
/// With [animate], the bill and coin rise once when it first appears (skipped when the
/// phone asks for less motion).
class LogoMark extends StatefulWidget {
  const LogoMark({super.key, this.size = 32, this.onTile = true, this.animate = false});

  final double size;
  final bool onTile;
  final bool animate;

  @override
  State<LogoMark> createState() => _LogoMarkState();
}

class _LogoMarkState extends State<LogoMark> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.animate && !still && !_c.isAnimating && _c.value == 0) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final painter = AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.onTile ? widget.size * 0.82 : widget.size),
        painter: _OpenPitakaPainter(rise: math.sin(math.pi * Curves.easeInOut.transform(_c.value)), detailed: !widget.onTile),
      ),
    );
    return Semantics(
      label: 'BudgetCo',
      image: true,
      child: widget.onTile
          ? Container(
              width: widget.size,
              height: widget.size,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: BC.navy, borderRadius: BorderRadius.circular(widget.size * 0.26)),
              child: painter,
            )
          : painter,
    );
  }
}

class _OpenPitakaPainter extends CustomPainter {
  _OpenPitakaPainter({required this.rise, required this.detailed});

  /// 0 at rest, 1 at the top of the little lift.
  final double rise;

  /// The big version: navy wallet, bill and coin details, stitching. Otherwise the small icon.
  final bool detailed;

  void _peso(Canvas canvas, Offset center, double fontSize, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: '₱', style: TextStyle(fontFamily: appFont, fontSize: fontSize, fontWeight: FontWeight.w800, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);

    // the green bill, tilted, rising a little
    canvas.save();
    canvas.translate(0, -7 * rise);
    canvas.translate(96, 71);
    canvas.rotate(-7 * math.pi / 180);
    canvas.translate(-96, -71);
    canvas.drawRRect(RRect.fromLTRBR(46, 38, 146, 104, const Radius.circular(9)), Paint()..color = BC.green);
    if (detailed) {
      canvas.drawRRect(
        RRect.fromLTRBR(54, 45, 138, 97, const Radius.circular(6)),
        Paint()
          ..color = BC.mint.withAlpha(180)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _peso(canvas, const Offset(94, 70), 26, const Color(0xFFC9F2DD));
    }
    canvas.restore();

    // the gold coin
    final coin = Offset(140, 62 - 10 * rise);
    canvas.drawCircle(coin, detailed ? 23 : 25, Paint()..color = BC.gold);
    if (detailed) {
      canvas.drawCircle(
        coin,
        17,
        Paint()
          ..color = BC.goldDeep
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      _peso(canvas, coin, 22, const Color(0xFF7A5200));
    }

    // the wallet and its open pocket
    canvas.drawRRect(RRect.fromLTRBR(22, 80, 178, 178, const Radius.circular(24)), Paint()..color = detailed ? BC.navy : Colors.white);
    final pocket = Path()
      ..moveTo(22, 106)
      ..quadraticBezierTo(100, 132, 178, 106)
      ..lineTo(178, 154)
      ..quadraticBezierTo(178, 178, 154, 178)
      ..lineTo(46, 178)
      ..quadraticBezierTo(22, 178, 22, 154)
      ..close();
    canvas.drawPath(pocket, Paint()..color = detailed ? const Color(0xFF1A4189) : const Color(0xFFDCE6F4));
    if (detailed) {
      final stitch = Path()
        ..moveTo(32, 114)
        ..quadraticBezierTo(100, 138, 168, 114);
      final paint = Paint()
        ..color = const Color(0x66FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      for (final m in stitch.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 13) {
          canvas.drawPath(m.extractPath(d, math.min(d + 7, m.length)), paint);
        }
      }
    }
    canvas.drawCircle(const Offset(100, 152), detailed ? 8 : 9, Paint()..color = BC.gold);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OpenPitakaPainter old) => old.rise != rise || old.detailed != detailed;
}

/// "BudgetCo" in Outfit: Budget in navy, Co in green.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 19});

  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
        const TextSpan(children: [
          TextSpan(text: 'Budget'),
          TextSpan(text: 'Co', style: TextStyle(color: BC.green)),
        ]),
        style: TextStyle(fontFamily: wordmarkFont, fontSize: size, fontWeight: FontWeight.w700, letterSpacing: -size * 0.03, color: BC.navy, height: 1.1),
      );
}

/// Draws a dashed rounded border: the stitching on the pocket and the empty card slots.
class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;
  static const width = 1.5;
  static const dash = 6.0;
  static const gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(width / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + dash, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color || old.radius != radius;
}

class DashedBox extends StatelessWidget {
  const DashedBox({super.key, required this.child, required this.color, this.radius = 16, this.padding = EdgeInsets.zero, this.fill});

  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? fill;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: fill == null ? null : _Fill(fill!, radius),
        foregroundPainter: _DashedBorder(color: color, radius: radius),
        child: Padding(padding: padding, child: child),
      );
}

class _Fill extends CustomPainter {
  _Fill(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)), Paint()..color = color);

  @override
  bool shouldRepaint(_Fill old) => old.color != color || old.radius != radius;
}

/// The stitched navy pocket. It holds only the one number that matters.
class Pocket extends StatelessWidget {
  const Pocket({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: BC.navy,
          borderRadius: BorderRadius.circular(BC.radiusPocket),
          boxShadow: const [BoxShadow(color: Color(0x2E0B2D6B), blurRadius: 16, offset: Offset(0, -6))],
        ),
        child: DashedBox(
          color: BC.stitch,
          radius: BC.radiusPocket - 6,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: SizedBox(width: double.infinity, child: child),
        ),
      );
}
