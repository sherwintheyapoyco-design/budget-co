import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// The Budget Co. mark: a white "b" on navy with a gold coin as the full stop.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: BC.navy, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Stack(children: [
          Center(
            child: Text('b',
                style: TextStyle(fontFamily: appFont, color: Colors.white, fontSize: size * 0.6, fontWeight: FontWeight.w800, height: 1)),
          ),
          Positioned(
            right: size * 0.17,
            bottom: size * 0.2,
            child: Container(
              width: size * 0.17,
              height: size * 0.17,
              decoration: const BoxDecoration(color: BC.gold, shape: BoxShape.circle),
            ),
          ),
        ]),
      );
}

/// "Budget Co." with the gold full stop.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 17});

  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: [
          const TextSpan(text: 'Budget Co'),
          TextSpan(text: '.', style: TextStyle(color: BC.goldDeep, fontSize: size)),
        ]),
        style: TextStyle(fontFamily: appFont, fontSize: size, fontWeight: FontWeight.w800, letterSpacing: -size * 0.025, color: BC.navy),
      );
}

/// Draws a dashed rounded border: the stitching on the pocket and the empty card slots.
class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color, required this.radius, this.width = 1.5, this.dash = 6, this.gap = 4});

  final Color color;
  final double radius;
  final double width;
  final double dash;
  final double gap;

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
  bool shouldRepaint(_DashedBorder old) =>
      old.color != color || old.radius != radius || old.width != width || old.dash != dash || old.gap != gap;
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
