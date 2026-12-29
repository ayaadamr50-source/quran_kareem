import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import '../models/audio_track.dart';
import '../models/surah.dart';
import 'quran_audio_handler.dart';
import 'storage_service.dart';

enum RepeatModeOption { off, repeatOne, autoNext }

class AudioPlayerService extends ChangeNotifier {
  static const _permissionChannel =
      MethodChannel('com.jamialqurra.quran_kareem/permissions');

  final StorageService _storage;
  final AudioPlayer _player;
  final QuranAudioHandler? _audioHandler;

  AudioTrack? _currentTrack;
  AudioTrack? _lastPlayedTrack;
  bool _isPlaying = false;
  bool _isBuffering = false;
  String? _errorMessage;
  Duration _position = Duration.zero;
  Duration _bufferedPosition = Duration.zero;
  Duration _duration = Duration.zero;
  ProcessingState _processingState = ProcessingState.idle;
  double _speed = 1.0;
  RepeatModeOption _repeatMode = RepeatModeOption.autoNext;
  DateTime? _sleepUntil;
  bool _stopAtEndOfSurah = false;
  Timer? _sleepTimer;
  List<Surah> _suwar = const [];
  bool _notificationPermissionRequested = false;
  bool _isTransitioning = false;

  final List<StreamSubscription<dynamic>> _subs = [];

  AudioPlayerService(
    this._storage, {
    AudioPlayer? player,
    this._audioHandler,
  }) : _player = player ??
            AudioPlayer(
              handleAudioSessionActivation: true,
              androidApplyAudioAttributes: true,
            ) {
    _lastPlayedTrack = _storage.getLastTrack();
    _bindAudioHandler();
    _initSessionAndListeners();
  }

  AudioTrack? get currentTrack => _currentTrack;
  AudioTrack? get lastPlayedTrack => _lastPlayedTrack;
  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering;
  String? get errorMessage => _errorMessage;
  Duration get position => _position;
  Duration get duration => _duration;
  double get speed => _speed;
  RepeatModeOption get repeatMode => _repeatMode;
  DateTime? get sleepUntil => _sleepUntil;
  bool get stopAtEndOfSurah => _stopAtEndOfSurah;
  bool get hasSleepTimer => _sleepUntil != null || _stopAtEndOfSurah;

  void _bindAudioHandler() {
    final handler = _audioHandler;
    if (handler == null) return;
    handler.onPlay = () async {
      if (_currentTrack == null) {
        if (_lastPlayedTrack != null) {
          await playTrack(_lastPlayedTrack!);
        }
        return;
      }
      if (_player.processingState == ProcessingState.idle ||
          _errorMessage != null) {
        await playTrack(_currentTrack!);
      } else {
        await _player.play();
      }
    };
    handler.onPause = () => _player.pause();
    handler.onStop = stop;
    handler.onSeek = seek;
    handler.onSkipToNext = playNext;
    handler.onSkipToPrevious = playPrevious;
    handler.onSeekRelative = seekRelative;
  }

  Future<void> _requestNotificationPermissionIfNeeded() async {
    if (_notificationPermissionRequested) return;
    _notificationPermissionRequested = true;
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _permissionChannel.invokeMethod('requestNotificationPermission');
      }
    } catch (_) {
      // Ignore in headless tests or unsupported platforms
    }
  }

  void _syncHandlerState() {
    final handler = _audioHandler;
    final track = _currentTrack;
    if (handler == null || track == null) return;
    final effectiveProcessing =
        (_isTransitioning && _processingState == ProcessingState.idle)
            ? ProcessingState.loading
            : _processingState;
    final effectivePlaying = _isPlaying || _isTransitioning;
    handler.syncPlaybackState(
      playing: effectivePlaying,
      processingState: effectiveProcessing,
      position: _position,
      bufferedPosition: _bufferedPosition,
      speed: track.isRadio ? 1.0 : _speed,
      isRadio: track.isRadio,
      canGoNext: canGoNext,
      canGoPrevious: canGoPrevious,
    );
  }

  void updateSuwar(List<Surah> suwar) {
    _suwar = suwar;
  }

  String _surahName(int id) {
    for (final s in _suwar) {
      if (s.id == id) return s.name;
    }
    return 'سورة $id';
  }

  Future<void> _initSessionAndListeners() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {
      // Ignore in headless test environments
    }

    _subs.add(_player.playerStateStream.listen((state) {
      final playing = state.playing;
      final proc = state.processingState;
      _isPlaying = playing;
      _processingState = proc;
      _isBuffering =
          proc == ProcessingState.loading || proc == ProcessingState.buffering;

      if (proc == ProcessingState.completed) {
        _handleTrackCompleted();
      }
      _syncHandlerState();
      notifyListeners();
    }));

    _subs.add(_player.positionStream.listen((pos) {
      _position = pos;
      _syncHandlerState();
      notifyListeners();
    }));

    _subs.add(_player.bufferedPositionStream.listen((pos) {
      _bufferedPosition = pos;
    }));

    _subs.add(_player.durationStream.listen((dur) {
      _duration = dur ?? Duration.zero;
      _audioHandler?.syncMediaItem(_currentTrack, _duration);
      _syncHandlerState();
      notifyListeners();
    }));
  }

  Future<void> playTrack(AudioTrack track) async {
    await _requestNotificationPermissionIfNeeded();

    _isTransitioning = true;
    _errorMessage = null;
    _currentTrack = track;
    _lastPlayedTrack = track;
    _position = Duration.zero;
    _bufferedPosition = Duration.zero;
    _duration = Duration.zero;
    _processingState = ProcessingState.loading;
    _isBuffering = true;
    _audioHandler?.syncMediaItem(track, Duration.zero);
    _syncHandlerState();
    notifyListeners();

    await _storage.saveLastTrack(track);

    try {
      await _player.setUrl(track.url);
      await _player.setSpeed(track.isRadio ? 1.0 : _speed);
      _isTransitioning = false;
      await _player.play();
    } catch (e) {
      _isTransitioning = false;
      _isBuffering = false;
      _isPlaying = false;
      _processingState = ProcessingState.idle;
      _errorMessage = 'تعذّر تشغيل الصوت. تأكد من اتصالك بالإنترنت وحاول مجدداً.';
      _syncHandlerState();
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (_currentTrack == null) {
      if (_lastPlayedTrack != null) {
        await playTrack(_lastPlayedTrack!);
      }
      return;
    }
    if (_isPlaying) {
      await _player.pause();
    } else {
      if (_player.processingState == ProcessingState.idle ||
          _errorMessage != null) {
        await playTrack(_currentTrack!);
      } else {
        await _player.play();
      }
    }
  }

  Future<void> seek(Duration position) async {
    if (_currentTrack?.isRadio ?? false) return;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (_duration > Duration.zero && position > _duration
            ? _duration
            : position);
    await _player.seek(clamped);
    _position = clamped;
    _syncHandlerState();
  }

  Future<void> seekRelative(int seconds) async {
    if (_currentTrack?.isRadio ?? false) return;
    await seek(_position + Duration(seconds: seconds));
  }

  Future<void> setSpeed(double value) async {
    _speed = value;
    if (!(_currentTrack?.isRadio ?? true)) {
      await _player.setSpeed(value);
    }
    _syncHandlerState();
    notifyListeners();
  }

  void cycleRepeatMode() {
    final values = RepeatModeOption.values;
    _repeatMode = values[(_repeatMode.index + 1) % values.length];
    notifyListeners();
  }

  bool get canGoNext {
    final t = _currentTrack;
    if (t == null || t.isRadio || t.surahId == null || t.surahList.isEmpty) {
      return false;
    }
    final idx = t.surahList.indexOf(t.surahId!);
    return idx >= 0 && idx < t.surahList.length - 1;
  }

  bool get canGoPrevious {
    final t = _currentTrack;
    if (t == null || t.isRadio || t.surahId == null || t.surahList.isEmpty) {
      return false;
    }
    final idx = t.surahList.indexOf(t.surahId!);
    return idx > 0;
  }

  Future<void> playNext() async {
    if (!canGoNext) return;
    final t = _currentTrack!;
    final idx = t.surahList.indexOf(t.surahId!);
    final nextId = t.surahList[idx + 1];
    await _playAdjacentSurah(t, nextId);
  }

  Future<void> playPrevious() async {
    if (_position.inSeconds > 4 && !(_currentTrack?.isRadio ?? true)) {
      await seek(Duration.zero);
      return;
    }
    if (!canGoPrevious) return;
    final t = _currentTrack!;
    final idx = t.surahList.indexOf(t.surahId!);
    final prevId = t.surahList[idx - 1];
    await _playAdjacentSurah(t, prevId);
  }

  Future<void> _playAdjacentSurah(AudioTrack base, int targetSurahId) async {
    final server = base.serverBase;
    if (server == null || server.isEmpty) return;
    final normalized = server.endsWith('/') ? server : '$server/';
    final padded = targetSurahId.toString().padLeft(3, '0');
    final nextTrack = AudioTrack(
      kind: TrackKind.surah,
      title: 'سورة ${_surahName(targetSurahId)}',
      subtitle: base.subtitle,
      url: '$normalized$padded.mp3',
      reciterId: base.reciterId,
      reciterName: base.reciterName,
      moshafId: base.moshafId,
      moshafName: base.moshafName,
      surahId: targetSurahId,
      surahList: base.surahList,
      serverBase: normalized,
    );
    await playTrack(nextTrack);
  }

  void _handleTrackCompleted() {
    if (_stopAtEndOfSurah) {
      _stopAtEndOfSurah = false;
      _player.pause();
      notifyListeners();
      return;
    }
    if (_repeatMode == RepeatModeOption.repeatOne &&
        !(_currentTrack?.isRadio ?? true)) {
      _player.seek(Duration.zero);
      _player.play();
      return;
    }
    if (_repeatMode == RepeatModeOption.autoNext && canGoNext) {
      playNext();
      return;
    }
    _isPlaying = false;
  }

  void setSleepTimerMinutes(int? minutes) {
    _sleepTimer?.cancel();
    _stopAtEndOfSurah = false;
    if (minutes == null) {
      _sleepUntil = null;
      notifyListeners();
      return;
    }
    _sleepUntil = DateTime.now().add(Duration(minutes: minutes));
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      _sleepUntil = null;
      await _player.pause();
      notifyListeners();
    });
    notifyListeners();
  }

  void setStopAtEndOfSurah(bool value) {
    _sleepTimer?.cancel();
    _sleepUntil = null;
    _stopAtEndOfSurah = value;
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    _currentTrack = null;
    _isPlaying = false;
    _isBuffering = false;
    _processingState = ProcessingState.idle;
    _position = Duration.zero;
    _bufferedPosition = Duration.zero;
    _duration = Duration.zero;
    _audioHandler?.syncIdle();
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
