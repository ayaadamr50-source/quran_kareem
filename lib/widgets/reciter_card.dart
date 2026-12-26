import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/reciter.dart';

class ReciterCard extends StatelessWidget {
  final Reciter reciter;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const ReciterCard({
    super.key,
    required this.reciter,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;
    final primaryMoshaf = reciter.primaryMoshaf;
    final firstLetter = reciter.name.isNotEmpty ? reciter.name.characters.first : 'ق';

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: isDark
                        ? [const Color(0xFF1F4038), const Color(0xFF132622)]
                        : [AppColors.emeraldSoft, const Color(0xFFD2E6DF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: 0.25)),
                ),
                alignment: Alignment.center,
                child: Text(
                  firstLetter,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reciter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (reciter.moshaf.length > 1)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${reciter.moshaf.length} روايات',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppColors.goldLight : const Color(0xFF8C6720),
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            primaryMoshaf != null
                                ? '${primaryMoshaf.name} • ${Formatters.formatSurahCount(reciter.maxSurahCount)}'
                                : Formatters.formatSurahCount(reciter.maxSurahCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavoriteTap,
                icon: Icon(
                  isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFavorite ? AppColors.danger : Theme.of(context).hintColor,
                  size: 21,
                ),
                tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
