import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/reciter.dart';
import '../services/app_state.dart';
import '../services/app_update_service.dart';
import '../services/audio_player_service.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/update_dialog.dart';
import 'favorites_screen.dart';
import 'radios_screen.dart';
import 'reciter_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  bool _hasUpdate = false;

  @override
  void initState() {
    super.initState();
    AppUpdateService().checkForUpdate().then((info) { if (mounted && info != null) setState(() => _hasUpdate = true); });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _greeting() {
    final h = _now.hour;
    if (h >= 4 && h < 12) return 'صباح الخير والبركة';
    if (h >= 12 && h < 17) return 'طاب يومك بذكر الله';
    return 'مساء الطمأنينة والسكينة';
  }

  Future<void> _showFeedbackDialog(BuildContext context) async {
    final controller = TextEditingController();
    final feedback = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('رأيك يهمنا'),
        content: TextField(
          controller: controller,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'اكتب رأيك أو اقتراحك هنا...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (feedback == null) return;

    final uri = Uri.parse(
      'https://wa.me/201095058347?text=${Uri.encodeComponent(feedback)}',
    );
    if (!await launchUrl(uri)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح واتساب.')),
      );
    }
  }

  Future<void> _showAboutSheet(BuildContext context) async {
    final version = await AppUpdateService().getCurrentVersion();
    if (!context.mounted) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'جامع القراء — القرآن الكريم',
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'الإصدار الحالي: $version',
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  AppUpdateDialog.checkAndPrompt(
                    context,
                    showNoUpdateMessage: true,
                  );
                },
                icon: const Icon(Icons.system_update_rounded),
                label: const Text('التحقق من التحديثات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openReciter(BuildContext context, Reciter reciter) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReciterDetailScreen(reciter: reciter)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final audio = context.watch<AudioPlayerService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final prayer = state.prayerTimes;
    final nextPrayer = prayer?.getNextPrayer(_now);
    final countdown = nextPrayer != null ? nextPrayer.dateTime.difference(_now) : Duration.zero;
    final featured = state.featuredReciters;
    final lastTrack = audio.lastPlayedTrack;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: false,
            title: Text('جامع القراء'),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                  );
                },
                icon: const Icon(Icons.favorite_outline_rounded),
                tooltip: 'المفضلة',
              ),
              IconButton(
                onPressed: () => _showFeedbackDialog(context),
                icon: const Icon(Icons.rate_review_outlined),
                tooltip: 'رأيك يهمنا',
              ),
              IconButton(
                onPressed: state.toggleTheme,
                icon: Icon(
                  state.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                tooltip: state.isDarkMode ? 'الوضع الفاتح' : 'الوضع الداكن',
              ),
              IconButton(
                onPressed: () => _showAboutSheet(context),
                icon: Badge(isLabelVisible: _hasUpdate, child: const Icon(Icons.info_outline_rounded)),
                tooltip: 'حول التطبيق والتحديثات',
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverList.list(
              children: [
                // Hero banner with next prayer + Hijri date
                _buildHeroCard(
                  context,
                  greeting: _greeting(),
                  hijri: prayer?.fullHijriDisplay ?? 'القرآن الكريم بين يديك',
                  cityName: state.selectedCity.nameAr,
                  nextPrayerName: nextPrayer?.nameAr,
                  nextPrayerTime: nextPrayer != null
                      ? Formatters.formatTime12Ar(nextPrayer.time24)
                      : null,
                  countdown: nextPrayer != null ? Formatters.formatCountdown(countdown) : null,
                  totalReciters: state.reciters.length,
                  onTapPrayer: () => widget.onNavigateTab(2),
                  onTapReciters: () => widget.onNavigateTab(1),
                ),
                const SizedBox(height: 18),

                // Resume Last Played card
                if (lastTrack != null) ...[
                  _SectionHeader(
                    title: 'واصل الاستماع',
                    actionLabel: 'المفضلة',
                    onAction: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: InkWell(
                      onTap: () => audio.playTrack(lastTrack),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkCardAlt : AppColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                lastTrack.isRadio
                                    ? Icons.radio_rounded
                                    : Icons.headphones_rounded,
                                color: isDark ? AppColors.goldLight : AppColors.emerald,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lastTrack.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    lastTrack.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.goldLight : AppColors.emerald,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                audio.currentTrack?.uniqueKey == lastTrack.uniqueKey &&
                                        audio.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: isDark ? AppColors.darkBg : Colors.white,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // Quick shortcuts
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.35,
                  children: [
                    _QuickTile(
                      icon: Icons.record_voice_over_rounded,
                      label: 'جميع القراء',
                      subtitle: state.reciters.isNotEmpty
                          ? '${state.reciters.length} شيخ وقارئ'
                          : 'جارٍ التحميل...',
                      onTap: () => widget.onNavigateTab(1),
                    ),
                    _QuickTile(
                      icon: Icons.radio_rounded,
                      label: 'إذاعات القرآن',
                      subtitle: state.radios.isNotEmpty
                          ? '${state.radios.length} بث مباشر'
                          : 'استماع مباشر',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RadiosScreen()),
                        );
                      },
                    ),
                    _QuickTile(
                      icon: Icons.menu_book_rounded,
                      label: 'الأذكار والتسبيح',
                      subtitle: 'الصباح والمساء',
                      onTap: () => widget.onNavigateTab(3),
                    ),
                    _QuickTile(
                      icon: Icons.explore_rounded,
                      label: 'اتجاه القبلة',
                      subtitle: state.selectedCity.nameAr,
                      onTap: () => widget.onNavigateTab(4),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Featured Sheikhs horizontal carousel
                _SectionHeader(
                  title: 'كبار القراء والمشايخ',
                  actionLabel: 'عرض الكل',
                  onAction: () => widget.onNavigateTab(1),
                ),
                const SizedBox(height: 10),
                if (state.isLoadingCatalog && featured.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (featured.isEmpty && state.catalogError != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(state.catalogError!, textAlign: TextAlign.center),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            onPressed: state.loadCatalog,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 146,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final reciter = featured[index];
                        return _FeaturedReciterCard(
                          reciter: reciter,
                          onTap: () => _openReciter(context, reciter),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 22),
                // Quranic verse reflection card
                Card(
                  color: isDark ? AppColors.darkCard : AppColors.goldSoft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: AppColors.gold.withValues(alpha: isDark ? 0.3 : 0.45),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Text(
                          '﴿ إِنَّ هَٰذَا الْقُرْآنَ يَهْدِي لِلَّتِي هِيَ أَقْوَمُ ﴾',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.amiri(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.goldLight : AppColors.emeraldDeep,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'سورة الإسراء - الآية 9',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(
    BuildContext context, {
    required String greeting,
    required String hijri,
    required String cityName,
    required String? nextPrayerName,
    required String? nextPrayerTime,
    required String? countdown,
    required int totalReciters,
    required VoidCallback onTapPrayer,
    required VoidCallback onTapReciters,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.emerald, AppColors.emeraldDeep],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDeep.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  color: Color(0x16FFFFFF),
                  cellSize: 56,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greeting,
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              hijri,
                              style: GoogleFonts.amiri(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on_outlined, color: AppColors.goldLight, size: 15),
                            const SizedBox(width: 4),
                            Text(
                              cityName,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: InkWell(
                      onTap: onTapPrayer,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nextPrayerName != null
                                      ? 'الصلاة القادمة: $nextPrayerName'
                                      : 'مواقيت الصلاة اليوم',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  nextPrayerTime ?? 'اضغط لعرض المواقيت',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (countdown != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'متبقٍ',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  countdown,
                                  style: const TextStyle(
                                    color: AppColors.goldLight,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          totalReciters > 0
                              ? 'استمع لأكثر من $totalReciters قارئ وشيخ بجميع الروايات'
                              : 'مكتبة شاملة لجميع القراء والمشايخ',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: onTapReciters,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.goldLight,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text('استمع الآن', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedReciterCard extends StatelessWidget {
  final Reciter reciter;
  final VoidCallback onTap;

  const _FeaturedReciterCard({required this.reciter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;
    final initial = reciter.name.isNotEmpty ? reciter.name.characters.first : 'ق';

    return SizedBox(
      width: 132,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.13),
                    border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.4),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: GoogleFonts.amiri(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  reciter.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(height: 1.25),
                ),
                const SizedBox(height: 3),
                Text(
                  '${reciter.moshaf.length > 1 ? '${reciter.moshaf.length} روايات • ' : ''}${reciter.maxSurahCount} سورة',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
