import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Subtle Islamic 8-point geometric star pattern painted cleanly on hero banners.
class IslamicPatternPainter extends CustomPainter {
  final Color color;
  final double cellSize;

  const IslamicPatternPainter({
    this.color = const Color(0x18FFFFFF),
    this.cellSize = 54,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final cols = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;
    final r = cellSize * 0.34;

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final cx = col * cellSize;
        final cy = row * cellSize;
        _drawEightPointStar(canvas, Offset(cx, cy), r, paint);
      }
    }
  }

  void _drawEightPointStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final pt = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);

    // Inner rotated square diamond
    final innerR = radius * 0.68;
    final sq = Path();
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + math.pi / 4;
      final pt = Offset(
        center.dx + innerR * math.cos(angle),
        center.dy + innerR * math.sin(angle),
      );
      if (i == 0) {
        sq.moveTo(pt.dx, pt.dy);
      } else {
        sq.lineTo(pt.dx, pt.dy);
      }
    }
    sq.close();
    canvas.drawPath(sq, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.cellSize != cellSize;
}

/// Decorative octagonal Islamic emblem badge (used for Surah numbers & reciter avatars).
class SurahNumberBadge extends StatelessWidget {
  final int number;
  final Color color;
  final double size;

  const SurahNumberBadge({
    super.key,
    required this.number,
    required this.color,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _OctagonBadgePainter(color: color),
          ),
          Text(
            '$number',
            style: TextStyle(
              color: color,
              fontSize: size * 0.30,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _OctagonBadgePainter extends CustomPainter {
  final Color color;
  _OctagonBadgePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    final fillPaint = Paint()..color = color.withValues(alpha: 0.10);
    final strokePaint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 - math.pi / 8;
      final pt = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _OctagonBadgePainter oldDelegate) =>
      oldDelegate.color != color;
}
