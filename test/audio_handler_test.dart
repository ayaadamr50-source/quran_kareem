import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_kareem/models/audio_track.dart';
import 'package:quran_kareem/services/quran_audio_handler.dart';

void main() {
  group('QuranAudioHandler', () {
    test('syncs MediaItem and PlaybackState for surah playback', () {
      final handler = QuranAudioHandler();
      const track = AudioTrack(
        kind: TrackKind.surah,
        title: 'سورة الفاتحة',
        subtitle: 'محمود خليل الحصري • حفص عن عاصم',
        url: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1/001.mp3',
        reciterId: 118,
        reciterName: 'محمود خليل الحصري',
        moshafId: 1,
        moshafName: 'حفص عن عاصم',
        surahId: 1,
        surahList: [1, 2, 3],
        serverBase: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1/',
      );

      handler.syncMediaItem(track, const Duration(minutes: 1));
      expect(handler.mediaItem.value?.title, 'سورة الفاتحة');
      expect(handler.mediaItem.value?.artist, 'محمود خليل الحصري');
      expect(handler.mediaItem.value?.duration, const Duration(minutes: 1));

      handler.syncPlaybackState(
        playing: true,
        processingState: ProcessingState.ready,
        position: const Duration(seconds: 12),
        bufferedPosition: const Duration(seconds: 30),
        speed: 1.0,
        isRadio: false,
        canGoNext: true,
        canGoPrevious: false,
      );

      final state = handler.playbackState.value;
      expect(state.playing, isTrue);
      expect(state.processingState, AudioProcessingState.ready);
      expect(state.controls, contains(MediaControl.pause));
      expect(state.controls, contains(MediaControl.skipToNext));
      expect(state.controls, contains(MediaControl.stop));
      expect(state.androidCompactActionIndices, [0, 1, 2]);
    });

    test('syncs idle state and clears MediaItem on stop', () {
      final handler = QuranAudioHandler();
      const track = AudioTrack(
        kind: TrackKind.radio,
        title: 'إذاعة القرآن الكريم',
        subtitle: 'بث مباشر',
        url: 'https://example.com/radio',
        radioId: 1,
      );

      handler.syncMediaItem(track, const Duration(minutes: 5));
      expect(handler.mediaItem.value?.duration, isNull);

      handler.syncPlaybackState(
        playing: false,
        processingState: ProcessingState.ready,
        position: Duration.zero,
        bufferedPosition: Duration.zero,
        speed: 1.0,
        isRadio: true,
        canGoNext: false,
        canGoPrevious: false,
      );
      expect(handler.playbackState.value.controls, [
        MediaControl.play,
        MediaControl.stop,
      ]);

      handler.syncIdle();
      expect(handler.playbackState.value.playing, isFalse);
      expect(handler.playbackState.value.processingState, AudioProcessingState.idle);
      expect(handler.mediaItem.value, isNull);
    });
  });
}
