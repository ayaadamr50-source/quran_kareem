import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../models/surah.dart';
import 'islamic_pattern.dart';

class SurahTile extends StatelessWidget {
  final Surah surah;
  final bool isCurrent;
  final bool isPlaying;
  final bool isFavorite;
  final VoidCallback onPlayTap;
  final VoidCallback onFavoriteTap;

  const SurahTile({
    super.key,
    required this.surah,
    required this.isCurrent,
    required this.isPlaying,
    required this.isFavorite,
    required this.onPlayTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.goldLight : AppColors.emerald;

    return Card(
      color: isCurrent
          ? (isDark ? AppColors.darkCardAlt : AppColors.emeraldSoft.withValues(alpha: 0.72))
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCurrent
              ? activeColor.withValues(alpha: 0.55)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isCurrent ? 1.3 : 1,
        ),
      ),
      child: InkWell(
        onTap: onPlayTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SurahNumberBadge(
                number: surah.id,
                color: isCurrent
                    ? activeColor
                    : (isDark ? AppColors.goldLight.withValues(alpha: 0.85) : AppColors.emerald),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سورة ${surah.name}',
                      style: GoogleFonts.amiri(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isCurrent
                            ? activeColor
                            : Theme.of(context).textTheme.titleMedium?.color,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          surah.revelationLabel,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: surah.isMakki
                                    ? (isDark ? AppColors.goldLight : const Color(0xFF936A1A))
                                    : (isDark ? const Color(0xFF63C3AF) : AppColors.emerald),
                              ),
                        ),
                        Text(
                          '  •  ص ${surah.startPage}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavoriteTap,
                icon: Icon(
                  isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isFavorite ? AppColors.gold : Theme.of(context).hintColor,
                  size: 21,
                ),
                tooltip: isFavorite ? 'إزالة من المفضلة' : 'حفظ التلاوة',
              ),
              Icon(
                isCurrent && isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_filled_rounded,
                color: activeColor,
                size: 36,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
