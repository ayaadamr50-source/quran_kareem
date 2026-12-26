import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../widgets/mini_player.dart';
import '../widgets/reciter_card.dart';
import 'reciter_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final audio = context.watch<AudioPlayerService>();
    final favReciters = state.reciters
        .where((r) => state.favoriteReciterIds.contains(r.id))
        .toList();
    final favTracks = state.favoriteTracks;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.emerald;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المفضلة'),
          bottom: TabBar(
            labelColor: accent,
            indicatorColor: accent,
            tabs: [
              Tab(text: 'القراء (${favReciters.length})'),
              Tab(text: 'التلاوات (${favTracks.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Favorite reciters
            favReciters.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'لم تضف أي شيخ أو قارئ إلى المفضلة بعد.\nاضغط على رمز القلب بجانب أي قارئ لحفظه هنا.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: favReciters.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final r = favReciters[index];
                      return ReciterCard(
                        reciter: r,
                        isFavorite: true,
                        onFavoriteTap: () => state.toggleFavoriteReciter(r.id),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReciterDetailScreen(reciter: r),
                            ),
                          );
                        },
                      );
                    },
                  ),

            // Favorite tracks
            favTracks.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'لم تحفظ أي تلاوة بعد.\nاضغط على أيقونة الحفظ بجانب أي سورة للرجوع إليها سريعاً.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: favTracks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final track = favTracks[index];
                      final isCurrent =
                          audio.currentTrack?.uniqueKey == track.uniqueKey;
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            track.isRadio
                                ? Icons.radio_rounded
                                : Icons.graphic_eq_rounded,
                            color: accent,
                          ),
                          title: Text(
                            track.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            track.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.bookmark_remove_outlined,
                                  color: AppColors.gold,
                                ),
                                onPressed: () => state.toggleFavoriteTrack(track),
                              ),
                              Icon(
                                isCurrent && audio.isPlaying
                                    ? Icons.pause_circle_filled_rounded
                                    : Icons.play_circle_filled_rounded,
                                color: accent,
                                size: 32,
                              ),
                            ],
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
          ],
        ),
        bottomNavigationBar: const SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(top: 4),
            child: MiniPlayer(),
          ),
        ),
      ),
    );
  }
}
