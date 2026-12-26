import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/audio_track.dart';
import '../models/reciter.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/mini_player.dart';
import '../widgets/surah_tile.dart';

class ReciterDetailScreen extends StatefulWidget {
  final Reciter reciter;

  const ReciterDetailScreen({super.key, required this.reciter});

  @override
  State<ReciterDetailScreen> createState() => _ReciterDetailScreenState();
}

class _ReciterDetailScreenState extends State<ReciterDetailScreen> {
  final _searchCtrl = TextEditingController();
  late int _moshafIndex;
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Default to the moshaf with the largest number of surahs
    var bestIdx = 0;
    var bestCount = -1;
    for (var i = 0; i < widget.reciter.moshaf.length; i++) {
      if (widget.reciter.moshaf[i].surahTotal > bestCount) {
        bestCount = widget.reciter.moshaf[i].surahTotal;
        bestIdx = i;
      }
    }
    _moshafIndex = bestIdx;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  AudioTrack _buildTrack(AppState state, Moshaf moshaf, int surahId) {
    final surah = state.getSurahById(surahId);
    return AudioTrack(
      kind: TrackKind.surah,
      title: 'سورة ${surah.name}',
      subtitle: '${widget.reciter.name} • ${moshaf.name}',
      url: moshaf.audioUrlForSurah(surahId),
      reciterId: widget.reciter.id,
      reciterName: widget.reciter.name,
      moshafId: moshaf.id,
      moshafName: moshaf.name,
      surahId: surahId,
      surahList: moshaf.surahList,
      serverBase: moshaf.normalizedServer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final audio = context.watch<AudioPlayerService>();
    final moshaf = widget.reciter.moshaf[_moshafIndex];
    final isFavReciter = state.isFavoriteReciter(widget.reciter.id);
    final normQuery = Formatters.normalizeArabic(_query);

    final surahIds = moshaf.surahList.where((id) {
      if (normQuery.isEmpty) return true;
      final surah = state.getSurahById(id);
      return Formatters.normalizeArabic(surah.name).contains(normQuery) ||
          id.toString() == normQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.reciter.name),
        actions: [
          IconButton(
            onPressed: () => state.toggleFavoriteReciter(widget.reciter.id),
            icon: Icon(
              isFavReciter ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFavReciter ? AppColors.danger : null,
            ),
            tooltip: isFavReciter ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header banner
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [AppColors.emerald, AppColors.emeraldDeep],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: IslamicPatternPainter(
                        color: Color(0x16FFFFFF),
                        cellSize: 48,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.reciter.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${moshaf.name} • ${Formatters.formatSurahCount(moshaf.surahList.length)}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (moshaf.surahList.isNotEmpty)
                          FilledButton.icon(
                            onPressed: () {
                              final first = _buildTrack(state, moshaf, moshaf.surahList.first);
                              audio.playTrack(first);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.emeraldDeep,
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text(
                              'تشغيل الكل',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Moshaf / Rewaya switcher if reciter has multiple recordings
          if (widget.reciter.moshaf.length > 1) ...[
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.reciter.moshaf.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final m = widget.reciter.moshaf[index];
                  final selected = index == _moshafIndex;
                  return ChoiceChip(
                    label: Text('${m.name} (${m.surahTotal})'),
                    selected: selected,
                    onSelected: (_) => setState(() => _moshafIndex = index),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Search surahs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'ابحث باسم السورة أو رقمها...',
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

          // Surahs list
          Expanded(
            child: surahIds.isEmpty
                ? const Center(child: Text('لا توجد سورة مطابقة لبحثك.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                    itemCount: surahIds.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final surahId = surahIds[index];
                      final surah = state.getSurahById(surahId);
                      final track = _buildTrack(state, moshaf, surahId);
                      final isCurrent = audio.currentTrack?.uniqueKey == track.uniqueKey;

                      return SurahTile(
                        surah: surah,
                        isCurrent: isCurrent,
                        isPlaying: audio.isPlaying,
                        isFavorite: state.isFavoriteTrack(track),
                        onFavoriteTap: () => state.toggleFavoriteTrack(track),
                        onPlayTap: () {
                          if (isCurrent) {
                            audio.togglePlayPause();
                          } else {
                            audio.playTrack(track);
                          }
                        },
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
