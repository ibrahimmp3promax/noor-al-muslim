import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Paints a subtle Moroccan 8-point star lattice background texture.
class IslamicLatticePainter extends CustomPainter {
  final Color color;
  final double cellSize;
  final double strokeWidth;

  const IslamicLatticePainter({
    required this.color,
    this.cellSize = 56,
    this.strokeWidth = 0.85,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final cols = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = c * cellSize;
        final cy = r * cellSize;
        _drawEightPointStar(canvas, Offset(cx, cy), cellSize * 0.34, paint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path = Path();
    for (var i = 0; i < 2; i++) {
      final rot = i * math.pi / 4;
      final sq = Path();
      for (var j = 0; j < 4; j++) {
        final angle = rot + j * math.pi / 2;
        final p = Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
        if (j == 0) {
          sq.moveTo(p.dx, p.dy);
        } else {
          sq.lineTo(p.dx, p.dy);
        }
      }
      sq.close();
      path.addPath(sq, Offset.zero);
    }
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, radius * 0.22, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicLatticePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.cellSize != cellSize ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Ornamental 8-point Rub el Hizb emblem for surah numbers and badges.
class RubElHizbBadge extends StatelessWidget {
  final String label;
  final double size;
  final Color? color;
  final Color? textColor;

  const RubElHizbBadge({
    super.key,
    required this.label,
    this.size = 42,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? (context.isDark ? AppColors.goldLight : AppColors.emerald);
    final tc = textColor ?? c;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RubElHizbPainter(color: c),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: size * 0.30,
              fontWeight: FontWeight.w700,
              color: tc,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _RubElHizbPainter extends CustomPainter {
  final Color color;
  const _RubElHizbPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (var i = 0; i < 2; i++) {
      final rot = i * math.pi / 4 + math.pi / 4;
      final path = Path();
      for (var j = 0; j < 4; j++) {
        final angle = rot + j * math.pi / 2;
        final p = Offset(
          center.dx + r * math.cos(angle),
          center.dy + r * math.sin(angle),
        );
        if (j == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RubElHizbPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Ornamental gold/emerald horizontal divider with centered diamond star.
class IslamicDivider extends StatelessWidget {
  final Color? color;
  final double height;
  const IslamicDivider({super.key, this.color, this.height = 18});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.gold.withValues(alpha: 0.65);
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.withValues(alpha: 0), c],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.25),
                  border: Border.all(color: c, width: 1.2),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c, c.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Convert Western digits to Eastern Arabic-Indic numerals for Quranic ayah markers.
String toArabicDigits(Object value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  final s = value.toString();
  final buf = StringBuffer();
  for (final ch in s.runes) {
    if (ch >= 48 && ch <= 57) {
      buf.write(digits[ch - 48]);
    } else {
      buf.writeCharCode(ch);
    }
  }
  return buf.toString();
}
