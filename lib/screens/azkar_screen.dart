import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../data/azkar_data.dart';
import '../models/azkar.dart';
import '../services/app_state.dart';
import 'azkar_reader_screen.dart';

class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  int _selectedPreset = 0;
  int _sessionCount = 0;
  int _target = 33;

  IconData _iconFor(String key) {
    switch (key) {
      case 'sun':
        return Icons.wb_sunny_rounded;
      case 'moon':
        return Icons.nights_stay_rounded;
      case 'mosque':
        return Icons.mosque_rounded;
      case 'bed':
        return Icons.bedtime_rounded;
      case 'book':
        return Icons.menu_book_rounded;
      case 'sunrise':
        return Icons.wb_twilight_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  void _tapTasbih(AppState state) {
    HapticFeedback.lightImpact();
    setState(() => _sessionCount++);
    state.incrementTasbihTotal();
    if (_sessionCount == _target) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الأذكار والمسبحة'),
          bottom: TabBar(
            labelColor: accent,
            indicatorColor: accent,
            tabs: const [
              Tab(text: 'الأذكار اليومية'),
              Tab(text: 'المسبحة الإلكترونية'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Azkar categories grid/list
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: kAzkarCategories.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final AzkarCategory cat = kAzkarCategories[index];
                return Card(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AzkarReaderScreen(category: cat),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(_iconFor(cat.iconKey), color: accent, size: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat.title,
                                  style: GoogleFonts.amiri(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${cat.subtitle} • ${cat.items.length} أذكار',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_left_rounded),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // Digital Tasbih tab
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Preset selector chips
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kTasbihPresets.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final selected = index == _selectedPreset;
                        return ChoiceChip(
                          label: Text(kTasbihPresets[index]),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _selectedPreset = index;
                              _sessionCount = 0;
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Target pills
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('الهدف:  '),
                      for (final t in [33, 99, 100])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text('$t'),
                            selected: _target == t,
                            onSelected: (_) => setState(() => _target = t),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Active dhikr phrase
                  Text(
                    kTasbihPresets[_selectedPreset],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Interactive tap ring
                  GestureDetector(
                    onTap: () => _tapTasbih(state),
                    child: SizedBox(
                      width: 230,
                      height: 230,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 230,
                            height: 230,
                            child: CircularProgressIndicator(
                              value: (_sessionCount % _target) / _target == 0 &&
                                      _sessionCount > 0
                                  ? 1.0
                                  : (_sessionCount % _target) / _target,
                              strokeWidth: 10,
                              backgroundColor: accent.withValues(alpha: 0.14),
                              valueColor: AlwaysStoppedAnimation<Color>(accent),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Container(
                            width: 196,
                            height: 196,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? AppColors.darkCardAlt
                                  : AppColors.emeraldSoft.withValues(alpha: 0.65),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$_sessionCount',
                                  style: TextStyle(
                                    fontSize: 56,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                    height: 1.05,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'اضغط للتسبيح',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Stats & reset
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _sessionCount = 0),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('تصفير الجلسة'),
                      ),
                      Chip(
                        avatar: Icon(Icons.auto_awesome_rounded, size: 16, color: accent),
                        label: Text('الإجمالي: ${state.tasbihTotal}'),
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
