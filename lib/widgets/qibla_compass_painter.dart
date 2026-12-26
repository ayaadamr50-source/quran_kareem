import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';

class QiblaCompassPainter extends CustomPainter {
  final double deviceHeadingDeg;
  final double qiblaBearingDeg;
  final bool isAligned;
  final bool isDark;

  const QiblaCompassPainter({
    required this.deviceHeadingDeg,
    required this.qiblaBearingDeg,
    required this.isAligned,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;

    // Outer ambient ring
    final ringPaint = Paint()
      ..color = isAligned
          ? AppColors.success.withValues(alpha: 0.35)
          : AppColors.gold.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius + 12, ringPaint);

    // Dial background
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? [const Color(0xFF1A312B), const Color(0xFF0E1D19)]
            : [const Color(0xFFFFFDF8), const Color(0xFFEDE6D6)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    // Inner border
    final borderPaint = Paint()
      ..color = isAligned ? AppColors.success : AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = isAligned ? 3 : 2;
    canvas.drawCircle(center, radius, borderPaint);

    // Rotate compass rose relative to device heading
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-deviceHeadingDeg * math.pi / 180.0);

    // Tick marks
    for (var deg = 0; deg < 360; deg += 5) {
      final rad = (deg - 90) * math.pi / 180.0;
      final isMajor = deg % 30 == 0;
      final isCardinal = deg % 90 == 0;
      final outer = radius - 6;
      final inner = isCardinal
          ? radius - 22
          : (isMajor ? radius - 16 : radius - 11);

      final p = Paint()
        ..color = isCardinal
            ? (deg == 0 ? AppColors.danger : AppColors.emerald)
            : (isDark
                ? Colors.white.withValues(alpha: isMajor ? 0.55 : 0.22)
                : AppColors.emeraldDeep.withValues(alpha: isMajor ? 0.45 : 0.18))
        ..strokeWidth = isCardinal ? 2.6 : (isMajor ? 1.8 : 1.0);

      canvas.drawLine(
        Offset(outer * math.cos(rad), outer * math.sin(rad)),
        Offset(inner * math.cos(rad), inner * math.sin(rad)),
        p,
      );
    }

    // Cardinal labels (ش، ق، ج، غ)
    final cardinals = [
      (0.0, 'ش', AppColors.danger),
      (90.0, 'ق', isDark ? AppColors.goldLight : AppColors.emerald),
      (180.0, 'ج', isDark ? AppColors.darkMuted : AppColors.lightMuted),
      (270.0, 'غ', isDark ? AppColors.darkMuted : AppColors.lightMuted),
    ];

    for (final item in cardinals) {
      final rad = (item.$1 - 90) * math.pi / 180.0;
      final dist = radius - 38;
      final tp = TextPainter(
        text: TextSpan(
          text: item.$2,
          style: TextStyle(
            color: item.$3,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();

      final pos = Offset(
        dist * math.cos(rad) - tp.width / 2,
        dist * math.sin(rad) - tp.height / 2,
      );
      tp.paint(canvas, pos);
    }

    // Qibla needle rotated to Qibla bearing
    canvas.save();
    canvas.rotate(qiblaBearingDeg * math.pi / 180.0);

    // Subtle opposite tail
    final tailPath = Path()
      ..moveTo(0, 0)
      ..lineTo(-9, 10)
      ..lineTo(0, radius * 0.46)
      ..lineTo(9, 10)
      ..close();
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = isDark
            ? Colors.white.withValues(alpha: 0.16)
            : AppColors.emeraldDeep.withValues(alpha: 0.18),
    );

    // Primary Qibla pointer arrow
    final needlePath = Path()
      ..moveTo(0, -radius + 26)
      ..lineTo(-14, 6)
      ..lineTo(0, -8)
      ..lineTo(14, 6)
      ..close();
    canvas.drawPath(
      needlePath,
      Paint()..color = isAligned ? AppColors.success : AppColors.gold,
    );

    // Kaaba icon square at tip of Qibla pointer
    final kaabaCenter = Offset(0, -radius + 14);
    final kaabaRect = Rect.fromCenter(center: kaabaCenter, width: 22, height: 22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(kaabaRect, const Radius.circular(4)),
      Paint()..color = const Color(0xFF141414),
    );
    canvas.drawLine(
      Offset(kaabaRect.left + 1, kaabaRect.top + 6),
      Offset(kaabaRect.right - 1, kaabaRect.top + 6),
      Paint()
        ..color = AppColors.goldLight
        ..strokeWidth = 2.6,
    );

    canvas.restore();
    canvas.restore();

    // Fixed top phone-heading marker triangle
    final topMarker = Path()
      ..moveTo(center.dx, center.dy - radius - 22)
      ..lineTo(center.dx - 8, center.dy - radius - 10)
      ..lineTo(center.dx + 8, center.dy - radius - 10)
      ..close();
    canvas.drawPath(
      topMarker,
      Paint()..color = isAligned ? AppColors.success : AppColors.emerald,
    );

    // Center cap
    canvas.drawCircle(
      center,
      11,
      Paint()..color = isDark ? AppColors.darkBg : Colors.white,
    );
    canvas.drawCircle(
      center,
      6.5,
      Paint()..color = isAligned ? AppColors.success : AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant QiblaCompassPainter oldDelegate) =>
      oldDelegate.deviceHeadingDeg != deviceHeadingDeg ||
      oldDelegate.qiblaBearingDeg != qiblaBearingDeg ||
      oldDelegate.isAligned != isAligned ||
      oldDelegate.isDark != isDark;
}
