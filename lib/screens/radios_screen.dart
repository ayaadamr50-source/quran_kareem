import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/audio_track.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../widgets/mini_player.dart';

class RadiosScreen extends StatefulWidget {
  const RadiosScreen({super.key});

  @override
  State<RadiosScreen> createState() => _RadiosScreenState();
}

class _RadiosScreenState extends State<RadiosScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final audio = context.watch<AudioPlayerService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final norm = Formatters.normalizeArabic(_query);

    final radios = state.radios.where((r) {
      if (norm.isEmpty) return true;
      return Formatters.normalizeArabic(r.name).contains(norm);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('إذاعات القرآن (${radios.length})'),
        actions: [
          IconButton(
            onPressed: state.loadCatalog,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'ابحث باسم الإذاعة أو القارئ...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: radios.isEmpty
                ? Center(
                    child: state.isLoadingCatalog
                        ? const CircularProgressIndicator()
                        : const Text('لا توجد إذاعات متاحة حالياً.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                    itemCount: radios.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final radio = radios[index];
                      final track = AudioTrack(
                        kind: TrackKind.radio,
                        title: radio.name,
                        subtitle: 'بث إذاعي مباشر على مدار الساعة',
                        url: radio.url,
                        radioId: radio.id,
                      );
                      final isCurrent =
                          audio.currentTrack?.uniqueKey == track.uniqueKey;
                      final activeColor =
                          isDark ? AppColors.goldLight : AppColors.emerald;

                      return Card(
                        color: isCurrent
                            ? (isDark
                                ? AppColors.darkCardAlt
                                : AppColors.emeraldSoft)
                            : null,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: activeColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.radio_rounded,
                              color: activeColor,
                            ),
                          ),
                          title: Text(
                            radio.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            isCurrent && audio.isPlaying
                                ? 'يعمل الآن • بث مباشر'
                                : 'إذاعة القرآن الكريم',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isCurrent && audio.isPlaying
                                      ? activeColor
                                      : null,
                                ),
                          ),
                          trailing: Icon(
                            isCurrent && audio.isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_filled_rounded,
                            color: activeColor,
                            size: 36,
                          ),
                          onTap: () {
                            if (isCurrent) {
                              audio.togglePlayPause();
                            } else {
                              audio.playTrack(track);
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(top: 4),
          child: MiniPlayer(),
        ),
      ),
    );
  }
}
