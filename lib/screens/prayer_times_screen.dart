import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../core/constants/cities.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../services/app_state.dart';
import '../services/storage_service.dart';
import '../widgets/islamic_pattern.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  final AudioPlayer _previewPlayer = AudioPlayer();
  String? _previewingId;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _previewPlayer.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed && mounted) {
        setState(() => _previewingId = null);
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _previewPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePreview(MuezzinOption m) async {
    if (_previewingId == m.id) {
      await _previewPlayer.stop();
      if (mounted) setState(() => _previewingId = null);
      return;
    }
    try {
      await _previewPlayer.setUrl(m.previewUrl);
      if (mounted) setState(() => _previewingId = m.id);
      await _previewPlayer.play();
    } catch (_) {
      if (mounted) {
        setState(() => _previewingId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تشغيل التجربة، تحقق من الإنترنت.')),
        );
      }
    }
  }

  IconData _prayerIcon(String key) {
    switch (key) {
      case 'Fajr':
        return Icons.nights_stay_outlined;
      case 'Sunrise':
        return Icons.wb_twilight_rounded;
      case 'Dhuhr':
        return Icons.wb_sunny_outlined;
      case 'Asr':
        return Icons.sunny_snowing;
      case 'Maghrib':
        return Icons.wb_twilight_outlined;
      case 'Isha':
        return Icons.bedtime_outlined;
      default:
        return Icons.access_time_rounded;
    }
  }

  void _showCityPicker(BuildContext context, AppState state) {
    var query = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final norm = Formatters.normalizeArabic(query);
            final list = kArabCities.where((c) {
              if (norm.isEmpty) return true;
              return Formatters.normalizeArabic(c.displayName).contains(norm);
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              maxChildSize: 0.9,
              builder: (_, controller) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'اختر المدينة',
                              style: Theme.of(ctx).textTheme.titleLarge,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              final err = await state.updateLocationFromGps();
                              if (err != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err)),
                                );
                              }
                            },
                            icon: const Icon(Icons.my_location_rounded, size: 18),
                            label: const Text('تحديد عبر GPS'),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: TextField(
                        onChanged: (v) => setModalState(() => query = v),
                        decoration: const InputDecoration(
                          hintText: 'ابحث باسم المدينة أو الدولة...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: controller,
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final city = list[i];
                          final selected = city.id == state.selectedCity.id;
                          return ListTile(
                            leading: Icon(
                              Icons.location_city_rounded,
                              color: selected ? AppColors.emerald : null,
                            ),
                            title: Text(city.nameAr),
                            subtitle: Text(city.countryAr),
                            trailing: selected
                                ? const Icon(Icons.check_circle_rounded, color: AppColors.emerald)
                                : null,
                            onTap: () {
                              state.selectCity(city);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _showMethodPicker(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [
            Text(
              'طريقة حساب المواقيت',
              style: Theme.of(ctx).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            for (final m in kCalculationMethods)
              ListTile(
                title: Text(m.nameAr),
                trailing: state.calculationMethod == m.id
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.emerald)
                    : null,
                onTap: () {
                  state.setCalculationMethod(m.id);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdhanCard(BuildContext context, AppState state, Color accent) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تنبيه الأذان', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('يؤذّن عند دخول وقت كل صلاة'),
              value: state.adhanEnabled,
              onChanged: state.setAdhanEnabled,
            ),
            if (state.adhanEnabled) ...[
              const Divider(),
              Text('اختر المؤذن', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              for (final m in kMuezzins)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    state.muezzin.id == m.id
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: state.muezzin.id == m.id ? accent : null,
                  ),
                  title: Text(m.nameAr),
                  trailing: IconButton(
                    icon: Icon(
                      _previewingId == m.id
                          ? Icons.stop_circle_rounded
                          : Icons.play_circle_outline_rounded,
                      color: accent,
                    ),
                    tooltip: 'سماع تجربة',
                    onPressed: () => _togglePreview(m),
                  ),
                  onTap: () => state.selectMuezzin(m),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final data = state.prayerTimes;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;
    final methodLabel = kCalculationMethods
        .firstWhere(
          (m) => m.id == state.calculationMethod,
          orElse: () => kCalculationMethods.first,
        )
        .nameAr;

    final nextPrayer = data?.getNextPrayer(_now);
    final countdown =
        nextPrayer != null ? nextPrayer.dateTime.difference(_now) : Duration.zero;
    final items = data?.getItemsForDate(_now) ?? const [];
    final gregorianToday =
        '${_now.day.toString().padLeft(2, '0')}-${_now.month.toString().padLeft(2, '0')}-${_now.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقيت الصلاة'),
        actions: [
          IconButton(
            onPressed: () => _showMethodPicker(context, state),
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'طريقة الحساب',
          ),
          IconButton(
            onPressed: state.loadPrayerTimes,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تحديث المواقيت',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: state.loadPrayerTimes,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            Card(
              child: InkWell(
                onTap: () => _showCityPicker(context, state),
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.selectedCity.displayName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              methodLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Text('تغيير', style: TextStyle(fontWeight: FontWeight.w700)),
                      const Icon(Icons.chevron_left_rounded),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            if (state.isLoadingPrayer && data == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 64),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (data == null && state.prayerError != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(state.prayerError!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: state.loadPrayerTimes,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              )
            else if (data != null) ...[
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [AppColors.emerald, AppColors.emeraldDeep],
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(
                          painter: IslamicPatternPainter(
                            color: Color(0x16FFFFFF),
                            cellSize: 52,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          children: [
                            Text(
                              data.fullHijriDisplay,
                              style: GoogleFonts.amiri(
                                color: AppColors.goldLight,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              gregorianToday,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'الصلاة القادمة',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              nextPrayer?.nameAr ?? '',
                              style: GoogleFonts.amiri(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Formatters.formatCountdown(countdown),
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              for (final p in items) ...[
                Builder(builder: (context) {
                  final isNext = nextPrayer?.key == p.key &&
                      p.dateTime.day == nextPrayer!.dateTime.day;
                  return Card(
                    color: isNext
                        ? (isDark
                            ? AppColors.darkCardAlt
                            : AppColors.emeraldSoft.withValues(alpha: 0.85))
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isNext
                            ? accent.withValues(alpha: 0.65)
                            : Theme.of(context).dividerColor,
                        width: isNext ? 1.4 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _prayerIcon(p.key),
                            color: isNext ? accent : Theme.of(context).hintColor,
                            size: 24,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  p.nameAr,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: isNext ? accent : null,
                                      ),
                                ),
                                if (isNext)
                                  Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'القادمة',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            Formatters.formatTime12Ar(p.time24),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isNext ? accent : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
              _buildAdhanCard(context, state, accent),
            ],
     
          ],
        ),
      ),
    );
  }
}