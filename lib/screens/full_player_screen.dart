import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../widgets/islamic_pattern.dart';

class FullPlayerScreen extends StatelessWidget {
  const FullPlayerScreen({super.key});

  void _showSleepTimerSheet(BuildContext context, AudioPlayerService audio) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'مؤقت النوم',
                  style: Theme.of(ctx).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                for (final mins in [15, 30, 45, 60])
                  ListTile(
                    leading: const Icon(Icons.bedtime_outlined),
                    title: Text('إيقاف بعد $mins دقيقة'),
                    onTap: () {
                      audio.setSleepTimerMinutes(mins);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('سيتم إيقاف التشغيل بعد $mins دقيقة')),
                      );
                    },
                  ),
                if (!(audio.currentTrack?.isRadio ?? true))
                  ListTile(
                    leading: const Icon(Icons.stop_circle_outlined),
                    title: const Text('إيقاف عند نهاية السورة الحالية'),
                    trailing: audio.stopAtEndOfSurah
                        ? const Icon(Icons.check_rounded, color: AppColors.emerald)
                        : null,
                    onTap: () {
                      audio.setStopAtEndOfSurah(true);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('سيتوقف التشغيل عند نهاية السورة')),
                      );
                    },
                  ),
                if (audio.hasSleepTimer)
                  TextButton.icon(
                    onPressed: () {
                      audio.setSleepTimerMinutes(null);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.cancel_outlined, color: AppColors.danger),
                    label: const Text(
                      'إلغاء مؤقت النوم',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSpeedSheet(BuildContext context, AudioPlayerService audio) {
    const speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('سرعة التلاوة', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final s in speeds)
                    ChoiceChip(
                      label: Text('${s}x'),
                      selected: (audio.speed - s).abs() < 0.01,
                      onSelected: (_) {
                        audio.setSpeed(s);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioPlayerService>();
    final state = context.watch<AppState>();
    final track = audio.currentTrack;

    if (track == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('لا يوجد مقطع قيد التشغيل حالياً.')),
      );
    }

    final isFav = state.isFavoriteTrack(track);
    final durationMs = audio.duration.inMilliseconds;
    final positionMs = audio.position.inMilliseconds.clamp(0, durationMs > 0 ? durationMs : 1);

    IconData repeatIcon;
    String repeatTooltip;
    switch (audio.repeatMode) {
      case RepeatModeOption.off:
        repeatIcon = Icons.repeat_rounded;
        repeatTooltip = 'التكرار: إيقاف';
      case RepeatModeOption.repeatOne:
        repeatIcon = Icons.repeat_one_rounded;
        repeatTooltip = 'تكرار السورة';
      case RepeatModeOption.autoNext:
        repeatIcon = Icons.playlist_play_rounded;
        repeatTooltip = 'تشغيل تلقائي للتالية';
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.emerald, AppColors.emeraldDeep, Color(0xFF06251F)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  color: Color(0x12FFFFFF),
                  cellSize: 64,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                child: Column(
                  children: [
                    // Top bar
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 32),
                        ),
                        const Spacer(),
                        Text(
                          track.isRadio ? 'بث مباشر' : 'تلاوة قرآنية',
                          style: const TextStyle(
                            color: AppColors.goldLight,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => state.toggleFavoriteTrack(track),
                          icon: Icon(
                            isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            color: isFav ? AppColors.goldLight : Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),

                    // Emblem medallion
                    Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.gold.withValues(alpha: 0.25),
                            AppColors.emeraldDeep.withValues(alpha: 0.4),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.goldLight.withValues(alpha: 0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.16),
                            blurRadius: 40,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            track.isRadio
                                ? Icons.radio_rounded
                                : Icons.menu_book_rounded,
                            color: AppColors.goldLight,
                            size: 64,
                          ),
                          const SizedBox(height: 10),
                          if (!track.isRadio && track.surahId != null)
                            Text(
                              'سورة رقم ${track.surahId}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13.5,
                              ),
                            )
                          else
                            Text(
                              'إذاعة القرآن الكريم',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),

                    // Title & subtitle
                    Text(
                      track.title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.amiri(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      track.subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.80),
                        fontSize: 15,
                      ),
                    ),
                    if (audio.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          audio.errorMessage!,
                          style: const TextStyle(color: Color(0xFFFFD0CE), fontSize: 12.5),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Progress bar (non-radio)
                    if (!track.isRadio) ...[
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.goldLight,
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.22),
                          thumbColor: AppColors.goldLight,
                          overlayColor: AppColors.gold.withValues(alpha: 0.25),
                        ),
                        child: Slider(
                          value: durationMs > 0 ? positionMs.toDouble() : 0,
                          max: durationMs > 0 ? durationMs.toDouble() : 1,
                          onChanged: durationMs > 0
                              ? (val) => audio.seek(Duration(milliseconds: val.toInt()))
                              : null,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              Formatters.formatDuration(audio.position),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              Formatters.formatDuration(audio.duration),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF5C5C),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'بث إذاعي مباشر',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),

                    // Transport controls (RTL intuitive: previous on right, next on left)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (!track.isRadio)
                          IconButton(
                            onPressed: audio.canGoPrevious ? audio.playPrevious : null,
                            icon: Icon(
                              Icons.skip_next_rounded,
                              color: audio.canGoPrevious
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.35),
                              size: 34,
                            ),
                            tooltip: 'السورة السابقة',
                          ),
                        if (!track.isRadio)
                          IconButton(
                            onPressed: () => audio.seekRelative(-10),
                            icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 28),
                            tooltip: 'رجوع 10 ثوانٍ',
                          ),
                        Container(
                          width: 74,
                          height: 74,
                          decoration: const BoxDecoration(
                            color: AppColors.goldLight,
                            shape: BoxShape.circle,
                          ),
                          child: audio.isBuffering
                              ? const Padding(
                                  padding: EdgeInsets.all(22),
                                  child: CircularProgressIndicator(
                                    color: AppColors.emeraldDeep,
                                    strokeWidth: 3,
                                  ),
                                )
                              : IconButton(
                                  onPressed: audio.togglePlayPause,
                                  icon: Icon(
                                    audio.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: AppColors.emeraldDeep,
                                    size: 42,
                                  ),
                                ),
                        ),
                        if (!track.isRadio)
                          IconButton(
                            onPressed: () => audio.seekRelative(10),
                            icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 28),
                            tooltip: 'تقديم 10 ثوانٍ',
                          ),
                        if (!track.isRadio)
                          IconButton(
                            onPressed: audio.canGoNext ? audio.playNext : null,
                            icon: Icon(
                              Icons.skip_previous_rounded,
                              color: audio.canGoNext
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.35),
                              size: 34,
                            ),
                            tooltip: 'السورة التالية',
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Utility row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (!track.isRadio)
                          TextButton.icon(
                            onPressed: () => _showSpeedSheet(context, audio),
                            icon: const Icon(Icons.speed_rounded, color: AppColors.goldLight, size: 19),
                            label: Text(
                              '${audio.speed}x',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                        if (!track.isRadio)
                          IconButton(
                            onPressed: audio.cycleRepeatMode,
                            tooltip: repeatTooltip,
                            icon: Icon(
                              repeatIcon,
                              color: audio.repeatMode == RepeatModeOption.off
                                  ? Colors.white.withValues(alpha: 0.5)
                                  : AppColors.goldLight,
                            ),
                          ),
                        TextButton.icon(
                          onPressed: () => _showSleepTimerSheet(context, audio),
                          icon: Icon(
                            Icons.bedtime_rounded,
                            color: audio.hasSleepTimer
                                ? AppColors.goldLight
                                : Colors.white.withValues(alpha: 0.8),
                            size: 19,
                          ),
                          label: Text(
                            audio.hasSleepTimer ? 'المؤقت مفعل' : 'مؤقت النوم',
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
