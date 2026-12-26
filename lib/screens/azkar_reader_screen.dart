import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../models/azkar.dart';

class AzkarReaderScreen extends StatefulWidget {
  final AzkarCategory category;

  const AzkarReaderScreen({super.key, required this.category});

  @override
  State<AzkarReaderScreen> createState() => _AzkarReaderScreenState();
}

class _AzkarReaderScreenState extends State<AzkarReaderScreen> {
  late List<int> _counts;

  @override
  void initState() {
    super.initState();
    _counts = List<int>.filled(widget.category.items.length, 0);
  }

  void _increment(int index) {
    final target = widget.category.items[index].targetCount;
    if (_counts[index] >= target) return;
    HapticFeedback.lightImpact();
    setState(() => _counts[index]++);
    if (_counts[index] == target) {
      HapticFeedback.mediumImpact();
    }
  }

  void _resetAll() {
    setState(() {
      _counts = List<int>.filled(widget.category.items.length, 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;
    final completed = List.generate(
      widget.category.items.length,
      (i) => _counts[i] >= widget.category.items[i].targetCount,
    ).where((done) => done).length;
    final total = widget.category.items.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.title),
        actions: [
          IconButton(
            onPressed: _resetAll,
            icon: const Icon(Icons.restart_alt_rounded),
            tooltip: 'إعادة العدادات',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'التقدم: $completed من $total',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    if (completed == total)
                      const Text(
                        'تقبل الله منكم ✓',
                        style: TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total > 0 ? completed / total : 0,
                    minHeight: 7,
                    backgroundColor: accent.withValues(alpha: 0.14),
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              itemCount: total,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = widget.category.items[index];
                final current = _counts[index];
                final done = current >= item.targetCount;

                return Card(
                  color: done
                      ? (isDark
                          ? AppColors.darkCardAlt
                          : AppColors.emeraldSoft.withValues(alpha: 0.55))
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: done
                          ? AppColors.success.withValues(alpha: 0.55)
                          : Theme.of(context).dividerColor,
                      width: done ? 1.3 : 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: () => _increment(index),
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            item.text,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.amiri(
                              fontSize: 22,
                              height: 1.85,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (item.virtue.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                item.virtue,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? AppColors.goldLight
                                          : const Color(0xFF7A5A1A),
                                    ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.reference,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: done ? AppColors.success : accent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (done)
                                      const Padding(
                                        padding: EdgeInsets.only(left: 5),
                                        child: Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    Text(
                                      '$current / ${item.targetCount}',
                                      style: TextStyle(
                                        color: isDark && !done
                                            ? AppColors.darkBg
                                            : Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
