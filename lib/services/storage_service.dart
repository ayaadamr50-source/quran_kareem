import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/cities.dart';
import '../models/audio_track.dart';

class MuezzinOption {
  final String id;
  final String nameAr;
  final String rawName;
  final String previewUrl;
  const MuezzinOption(this.id, this.nameAr, this.rawName, this.previewUrl);
}

const kMuezzins = <MuezzinOption>[
  MuezzinOption('afasy', 'مشاري راشد العفاسي', 'adhan_afasy',
      'https://cdn.aladhan.com/audio/adhans/a1.mp3'),
  MuezzinOption('nafees', 'أحمد النفيس', 'adhan_nafees',
      'https://cdn.aladhan.com/audio/adhans/a2.mp3'),
  MuezzinOption('ozcan', 'حافظ مصطفى أوزجان', 'adhan_ozcan',
      'https://cdn.aladhan.com/audio/adhans/a3.mp3'),
  MuezzinOption('afasy2', 'مشاري العفاسي (تسجيل آخر)', 'adhan_afasy2',
      'https://cdn.aladhan.com/audio/adhans/a6.mp3'),
  MuezzinOption('zahrani', 'منصور الزهراني', 'adhan_zahrani',
      'https://cdn.aladhan.com/audio/adhans/a7.mp3'),
];

class StorageService {
  static const _keyDarkMode = 'dark_mode';
  static const _keyFavReciters = 'fav_reciters';
  static const _keyFavTracks = 'fav_tracks';
  static const _keyLastTrack = 'last_track';
  static const _keySelectedCity = 'selected_city';
  static const _keyCalcMethod = 'calc_method';
  static const _keyRecitersCache = 'cache_reciters_v3';
  static const _keySuwarCache = 'cache_suwar_v3';
  static const _keyRiwayatCache = 'cache_riwayat_v3';
  static const _keyRadiosCache = 'cache_radios_v3';
  static const _keyPrayerCache = 'cache_prayer_times';
  static const _keyTasbihTotal = 'tasbih_total';
  static const _keyAdhanEnabled = 'adhan_enabled';
  static const _keyMuezzinId = 'muezzin_id';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('StorageService.init() must be called before use.');
    }
    return prefs;
  }

  bool get isDarkMode => _p.getBool(_keyDarkMode) ?? false;
  Future<void> setDarkMode(bool value) => _p.setBool(_keyDarkMode, value);

  bool get adhanEnabled => _p.getBool(_keyAdhanEnabled) ?? true;
  Future<void> setAdhanEnabled(bool value) => _p.setBool(_keyAdhanEnabled, value);

  MuezzinOption get selectedMuezzin {
    final id = _p.getString(_keyMuezzinId);
    for (final m in kMuezzins) {
      if (m.id == id) return m;
    }
    return kMuezzins.first;
  }

  Future<void> setMuezzinId(String id) => _p.setString(_keyMuezzinId, id);

  Set<int> getFavoriteReciters() {
    final list = _p.getStringList(_keyFavReciters) ?? const [];
    return list.map((e) => int.tryParse(e)).whereType<int>().toSet();
  }

  Future<void> saveFavoriteReciters(Set<int> ids) {
    return _p.setStringList(_keyFavReciters, ids.map((e) => e.toString()).toList());
  }

  List<AudioTrack> getFavoriteTracks() {
    final raw = _p.getString(_keyFavTracks);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(AudioTrack.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFavoriteTracks(List<AudioTrack> tracks) {
    return _p.setString(_keyFavTracks, jsonEncode(tracks.map((t) => t.toJson()).toList()));
  }

  AudioTrack? getLastTrack() {
    final raw = _p.getString(_keyLastTrack);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AudioTrack.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastTrack(AudioTrack track) {
    return _p.setString(_keyLastTrack, jsonEncode(track.toJson()));
  }

  CityOption getSelectedCity() {
    final raw = _p.getString(_keySelectedCity);
    if (raw == null || raw.isEmpty) return kArabCities.first;
    try {
      return CityOption.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return kArabCities.first;
    }
  }

  Future<void> saveSelectedCity(CityOption city) {
    return _p.setString(_keySelectedCity, jsonEncode(city.toJson()));
  }

  int getCalculationMethod() => _p.getInt(_keyCalcMethod) ?? 5;
  Future<void> saveCalculationMethod(int method) => _p.setInt(_keyCalcMethod, method);

  String? getRecitersCache() => _p.getString(_keyRecitersCache);
  Future<void> saveRecitersCache(String json) => _p.setString(_keyRecitersCache, json);

  String? getSuwarCache() => _p.getString(_keySuwarCache);
  Future<void> saveSuwarCache(String json) => _p.setString(_keySuwarCache, json);

  String? getRiwayatCache() => _p.getString(_keyRiwayatCache);
  Future<void> saveRiwayatCache(String json) => _p.setString(_keyRiwayatCache, json);

  String? getRadiosCache() => _p.getString(_keyRadiosCache);
  Future<void> saveRadiosCache(String json) => _p.setString(_keyRadiosCache, json);

  String? getPrayerCache() => _p.getString(_keyPrayerCache);
  Future<void> savePrayerCache(String json) => _p.setString(_keyPrayerCache, json);

  int getTasbihTotal() => _p.getInt(_keyTasbihTotal) ?? 0;
  Future<void> saveTasbihTotal(int count) => _p.setInt(_keyTasbihTotal, count);

  Future<void> clearApiCaches() async {
    await Future.wait([
      _p.remove(_keyRecitersCache),
      _p.remove(_keySuwarCache),
      _p.remove(_keyRiwayatCache),
      _p.remove(_keyRadiosCache),
      _p.remove(_keyPrayerCache),
    ]);
  }
}