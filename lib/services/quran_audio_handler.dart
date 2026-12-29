import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/audio_track.dart';

class QuranAudioHandler extends BaseAudioHandler with SeekHandler {
  Future<void> Function()? onPlay;
  Future<void> Function()? onPause;
  Future<void> Function()? onStop;
  Future<void> Function(Duration position)? onSeek;
  Future<void> Function()? onSkipToNext;
  Future<void> Function()? onSkipToPrevious;
  Future<void> Function(int seconds)? onSeekRelative;

  @override
  Future<void> play() async {
    await onPlay?.call();
  }

  @override
  Future<void> pause() async {
    await onPause?.call();
  }

  @override
  Future<void> stop() async {
    await onStop?.call();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await onSeek?.call(position);
  }

  @override
  Future<void> skipToNext() async {
    await onSkipToNext?.call();
  }

  @override
  Future<void> skipToPrevious() async {
    await onSkipToPrevious?.call();
  }

  @override
  Future<void> fastForward() async {
    await onSeekRelative?.call(10);
  }

  @override
  Future<void> rewind() async {
    await onSeekRelative?.call(-10);
  }

  void syncMediaItem(AudioTrack? track, Duration duration) {
    if (track == null) {
      mediaItem.add(null);
      return;
    }
    mediaItem.add(
      MediaItem(
        id: track.uniqueKey,
        title: track.title,
        artist: track.reciterName ?? track.subtitle,
        album: track.isRadio
            ? 'إذاعة القرآن الكريم'
            : (track.moshafName ?? 'القرآن الكريم'),
        duration: (!track.isRadio && duration > Duration.zero) ? duration : null,
        playable: true,
      ),
    );
  }

  void syncPlaybackState({
    required bool playing,
    required ProcessingState processingState,
    required Duration position,
    required Duration bufferedPosition,
    required double speed,
    required bool isRadio,
    required bool canGoNext,
    required bool canGoPrevious,
  }) {
    final playPauseControl = playing ? MediaControl.pause : MediaControl.play;

    final controls = isRadio
        ? <MediaControl>[
            playPauseControl,
            MediaControl.stop,
          ]
        : <MediaControl>[
            if (canGoPrevious) MediaControl.skipToPrevious,
            playPauseControl,
            if (canGoNext) MediaControl.skipToNext,
            MediaControl.stop,
          ];

    final compactIndices = <int>[
      for (var i = 0; i < controls.length && i < 3; i++) i,
    ];

    final systemActions = <MediaAction>{
      MediaAction.playPause,
      MediaAction.stop,
      if (!isRadio) MediaAction.seek,
      if (!isRadio) MediaAction.seekForward,
      if (!isRadio) MediaAction.seekBackward,
      if (!isRadio && canGoNext) MediaAction.skipToNext,
      if (!isRadio && canGoPrevious) MediaAction.skipToPrevious,
    };

    playbackState.add(
      playbackState.value.copyWith(
        controls: controls,
        systemActions: systemActions,
        androidCompactActionIndices: compactIndices,
        processingState: _mapProcessingState(processingState),
        playing: playing,
        updatePosition: position,
        bufferedPosition: bufferedPosition,
        speed: playing ? speed : 0.0,
      ),
    );
  }

  void syncIdle() {
    playbackState.add(
      playbackState.value.copyWith(
        controls: const [],
        systemActions: const {},
        androidCompactActionIndices: const [],
        processingState: AudioProcessingState.idle,
        playing: false,
        updatePosition: Duration.zero,
        bufferedPosition: Duration.zero,
      ),
    );
    mediaItem.add(null);
  }

  AudioProcessingState _mapProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }
}
