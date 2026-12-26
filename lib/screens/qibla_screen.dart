import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/qibla_utils.dart';
import '../services/app_state.dart';
import '../widgets/qibla_compass_painter.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<CompassEvent>? _compassSub;
  double? _heading;
  bool _sensorAvailable = true;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _listenCompass();
  }

  void _listenCompass() {
    try {
      final stream = FlutterCompass.events;
      if (stream == null) {
        setState(() => _sensorAvailable = false);
        return;
      }
      _compassSub = stream.listen(
        (event) {
          if (!mounted) return;
          setState(() {
            _heading = event.heading;
            _sensorAvailable = event.heading != null;
          });
        },
        onError: (_) {
          if (mounted) setState(() => _sensorAvailable = false);
        },
      );
    } catch (_) {
      _sensorAvailable = false;
    }
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final city = state.selectedCity;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;

    final qiblaBearing = QiblaUtils.calculateQiblaBearing(
      city.latitude,
      city.longitude,
    );
    final distanceKm = QiblaUtils.distanceToKaabaKm(
      city.latitude,
      city.longitude,
    );
    final directionName = QiblaUtils.directionLabelAr(qiblaBearing);

    final heading = _heading ?? 0.0;
    final delta = QiblaUtils.normalizeDelta(qiblaBearing, heading);
    final isAligned = _sensorAvailable && _heading != null && delta.abs() <= 4.5;

    if (isAligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = isAligned;

    return Scaffold(
      appBar: AppBar(
        title: const Text('اتجاه القبلة'),
        actions: [
          IconButton(
            onPressed: () async {
              final err = await state.updateLocationFromGps();
              if (err != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(err)),
                );
              }
            },
            icon: const Icon(Icons.my_location_rounded),
            tooltip: 'تحديد موقعي عبر GPS',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Location info chip
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.location_on_rounded, color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          city.displayName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'تبعد عن الكعبة المشرفة ${distanceKm.round()} كم تقريباً',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${qiblaBearing.toStringAsFixed(1)}°',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      Text(
                        directionName,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Alignment status pill
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isAligned
                    ? AppColors.success.withValues(alpha: 0.16)
                    : accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isAligned
                      ? AppColors.success.withValues(alpha: 0.6)
                      : accent.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAligned
                        ? Icons.check_circle_rounded
                        : Icons.explore_rounded,
                    color: isAligned ? AppColors.success : accent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isAligned
                        ? 'أنت الآن باتجاه القبلة المشرفة'
                        : (_sensorAvailable && _heading != null
                            ? (delta > 0
                                ? 'استدر يميناً بمقدار ${delta.abs().round()}°'
                                : 'استدر يساراً بمقدار ${delta.abs().round()}°')
                            : 'زاوية القبلة من الشمال: ${qiblaBearing.toStringAsFixed(1)}° ($directionName)'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isAligned ? AppColors.success : accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),

          // Live compass dial
          Center(
            child: SizedBox(
              width: 300,
              height: 300,
              child: CustomPaint(
                painter: QiblaCompassPainter(
                  deviceHeadingDeg: heading,
                  qiblaBearingDeg: qiblaBearing,
                  isAligned: isAligned,
                  isDark: isDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),

          if (!_sensorAvailable || _heading == null)
            Card(
              color: isDark ? AppColors.darkCard : AppColors.goldSoft,
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.gold),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'مستشعر البوصلة غير متوفر على هذا الجهاز أو المحاكي. يظهر السهم زاوية القبلة من الشمال الحقيقي بدقة.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Text(
              'ضع الهاتف أفقياً بعيداً عن الأجسام المعدنية وحرّكه حتى يشير رمز الكعبة إلى السهم العلوي.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
