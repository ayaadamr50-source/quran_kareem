import 'dart:async';
import 'notification_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import '../core/constants/cities.dart';
import '../data/fallback_surahs.dart';
import '../models/audio_track.dart';
import '../models/prayer_times.dart';
import '../models/radio_station.dart';
import '../models/reciter.dart';
import '../models/rewaya.dart';
import '../models/surah.dart';
import 'audio_player_service.dart';
import 'prayer_times_service.dart';
import 'quran_api_service.dart';
import 'storage_service.dart';

class AppState extends ChangeNotifier {
  final StorageService storage;
  final QuranApiService quranApi;
  final PrayerTimesService prayerApi;
  final AudioPlayerService audio;

  ThemeMode _themeMode = ThemeMode.light;
  List<Reciter> _reciters = const [];
  List<Surah> _suwar = kFallbackSurahs;
  List<Rewaya> _riwayat = const [];
  List<RadioStation> _radios = const [];
  bool _isLoadingCatalog = false;
  String? _catalogError;
  bool _catalogFromCache = false;

  Set<int> _favoriteReciterIds = {};
  List<AudioTrack> _favoriteTracks = [];

  CityOption _selectedCity = kArabCities.first;
  int _calculationMethod = 5;
  PrayerTimesData? _prayerTimes;
  bool _isLoadingPrayer = false;
  String? _prayerError;

  bool _adhanEnabled = true;
  MuezzinOption _muezzin = kMuezzins.first;
  Timer? _dayRolloverTimer;
  DateTime _lastKnownDay = DateTime.now();

  int _tasbihTotal = 0;

  AppState({
    required this.storage,
    required this.quranApi,
    required this.prayerApi,
    required this.audio,
  });

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  List<Reciter> get reciters => _reciters;
  List<Surah> get suwar => _suwar;
  List<Rewaya> get riwayat => _riwayat;
  List<RadioStation> get radios => _radios;
  bool get isLoadingCatalog => _isLoadingCatalog;
  String? get catalogError => _catalogError;
  bool get catalogFromCache => _catalogFromCache;

  Set<int> get favoriteReciterIds => _favoriteReciterIds;
  List<AudioTrack> get favoriteTracks => _favoriteTracks;

  CityOption get selectedCity => _selectedCity;
  int get calculationMethod => _calculationMethod;
  PrayerTimesData? get prayerTimes => _prayerTimes;
  bool get isLoadingPrayer => _isLoadingPrayer;
  String? get prayerError => _prayerError;

  bool get adhanEnabled => _adhanEnabled;
  MuezzinOption get muezzin => _muezzin;

  int get tasbihTotal => _tasbihTotal;

  List<Reciter> get featuredReciters {
    if (_reciters.isEmpty) return const [];
    final byId = {for (final r in _reciters) r.id: r};
    final ordered = <Reciter>[];
    for (final id in kFeaturedReciterIds) {
      final r = byId[id];
      if (r != null) ordered.add(r);
    }
    return ordered.isNotEmpty ? ordered : _reciters.take(15).toList();
  }

  Future<void> initialize() async {
    _themeMode = storage.isDarkMode ? ThemeMode.dark : ThemeMode.light;
    _favoriteReciterIds = storage.getFavoriteReciters();
    _favoriteTracks = storage.getFavoriteTracks();
    _selectedCity = storage.getSelectedCity();
    _calculationMethod = storage.getCalculationMethod();
    _tasbihTotal = storage.getTasbihTotal();
    _adhanEnabled = storage.adhanEnabled;
    _muezzin = storage.selectedMuezzin;

    final cachedCatalog = quranApi.readCachedCatalog();
    if (cachedCatalog != null) {
      _reciters = cachedCatalog.reciters;
      _suwar = cachedCatalog.suwar;
      _riwayat = cachedCatalog.riwayat;
      _radios = cachedCatalog.radios;
      _catalogFromCache = true;
      audio.updateSuwar(_suwar);
    } else {
      audio.updateSuwar(_suwar);
    }

    _prayerTimes = prayerApi.readCached();
    notifyListeners();

    // لو اليوم قلب والتطبيق مفتوح، حدّث التاريخ والمواقيت تلقائياً
    _lastKnownDay = DateTime.now();
    _dayRolloverTimer?.cancel();
    _dayRolloverTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      final now = DateTime.now();
      if (now.day != _lastKnownDay.day ||
          now.month != _lastKnownDay.month ||
          now.year != _lastKnownDay.year) {
        _lastKnownDay = now;
        loadPrayerTimes();
      }
    });

    await Future.wait([
      loadCatalog(silentIfCached: cachedCatalog != null),
      loadPrayerTimes(),
    ]);
  }

  Future<void> _rescheduleAdhan() async {
    final data = _prayerTimes;
    if (data == null) return;
    await NotificationService.schedulePrayers(
      data.getItemsForDate(DateTime.now()),
      adhanEnabled: _adhanEnabled,
      muezzin: _muezzin,
    );
  }

  Future<void> setAdhanEnabled(bool value) async {
    _adhanEnabled = value;
    notifyListeners();
    await storage.setAdhanEnabled(value);
    await _rescheduleAdhan();
  }

  Future<void> selectMuezzin(MuezzinOption muezzin) async {
    _muezzin = muezzin;
    notifyListeners();
    await storage.setMuezzinId(muezzin.id);
    await _rescheduleAdhan();
  }

  Future<void> loadCatalog({bool silentIfCached = false}) async {
    if (!silentIfCached) {
      _isLoadingCatalog = true;
      _catalogError = null;
      notifyListeners();
    }
    try {
      final catalog = await quranApi.fetchCatalog();
      _reciters = catalog.reciters;
      _suwar = catalog.suwar;
      _riwayat = catalog.riwayat;
      _radios = catalog.radios;
      _catalogFromCache = false;
      _catalogError = null;
      audio.updateSuwar(_suwar);
    } catch (e) {
      if (_reciters.isEmpty) {
        _catalogError = 'تعذّر الاتصال بخادم القراء. تحقق من الإنترنت وأعد المحاولة.';
      }
    } finally {
      _isLoadingCatalog = false;
      notifyListeners();
    }
  }

  Future<void> loadPrayerTimes() async {
    _isLoadingPrayer = true;
    _prayerError = null;
    notifyListeners();
    try {
      _prayerTimes = await prayerApi.fetchByCity(
        _selectedCity,
        methodId: _calculationMethod,
      );
      _prayerError = null;
      await _rescheduleAdhan();
    } catch (_) {
      if (_prayerTimes == null) {
        _prayerError = 'تعذّر تحميل مواقيت الصلاة. تحقق من اتصالك بالإنترنت.';
      }
    } finally {
      _isLoadingPrayer = false;
      notifyListeners();
    }
  }

  Future<void> selectCity(CityOption city, {bool useCityMethod = true}) async {
    _selectedCity = city;
    await storage.saveSelectedCity(city);
    if (useCityMethod) {
      _calculationMethod = city.defaultMethod;
      await storage.saveCalculationMethod(_calculationMethod);
    }
    notifyListeners();
    await loadPrayerTimes();
  }

  Future<void> setCalculationMethod(int methodId) async {
    _calculationMethod = methodId;
    await storage.saveCalculationMethod(methodId);
    notifyListeners();
    await loadPrayerTimes();
  }

  Future<String?> updateLocationFromGps() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return 'يرجى تفعيل خدمة الموقع (GPS) على جهازك.';
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return 'تم رفض إذن الوصول إلى الموقع.';
        }
      }
      if (permission == LocationPermission.deniedForever) {
        return 'إذن الموقع مرفوض دائماً. يمكنك اختيار مدينتك يدوياً أو تفعيله من الإعدادات.';
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final gpsCity = CityOption(
        id: 'gps',
        nameAr: 'موقعي الحالي',
        countryAr: 'GPS',
        apiCity: 'GPS',
        apiCountry: '',
        latitude: pos.latitude,
        longitude: pos.longitude,
        defaultMethod: _calculationMethod,
      );
      _selectedCity = gpsCity;
      await storage.saveSelectedCity(gpsCity);

      _isLoadingPrayer = true;
      notifyListeners();
      _prayerTimes = await prayerApi.fetchByCoordinates(
        latitude: pos.latitude,
        longitude: pos.longitude,
        label: 'موقعي الحالي (GPS)',
        methodId: _calculationMethod,
      );
      _prayerError = null;
      await _rescheduleAdhan();
      _isLoadingPrayer = false;
      notifyListeners();
      return null;
    } catch (_) {
      _isLoadingPrayer = false;
      notifyListeners();
      return 'تعذّر تحديد موقعك حالياً. يمكنك اختيار مدينتك من القائمة.';
    }
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    storage.setDarkMode(isDarkMode);
    notifyListeners();
  }

  bool isFavoriteReciter(int reciterId) => _favoriteReciterIds.contains(reciterId);

  Future<void> toggleFavoriteReciter(int reciterId) async {
    if (_favoriteReciterIds.contains(reciterId)) {
      _favoriteReciterIds.remove(reciterId);
    } else {
      _favoriteReciterIds.add(reciterId);
    }
    notifyListeners();
    await storage.saveFavoriteReciters(_favoriteReciterIds);
  }

  bool isFavoriteTrack(AudioTrack track) =>
      _favoriteTracks.any((t) => t.uniqueKey == track.uniqueKey);

  Future<void> toggleFavoriteTrack(AudioTrack track) async {
    final idx = _favoriteTracks.indexWhere((t) => t.uniqueKey == track.uniqueKey);
    if (idx >= 0) {
      _favoriteTracks.removeAt(idx);
    } else {
      _favoriteTracks.insert(0, track);
    }
    notifyListeners();
    await storage.saveFavoriteTracks(_favoriteTracks);
  }

  Surah getSurahById(int id) {
    for (final s in _suwar) {
      if (s.id == id) return s;
    }
    return Surah(id: id, name: '$id', startPage: 1, endPage: 1, isMakki: true);
  }

  String rewayaNameForId(int rewayaId) {
    for (final r in _riwayat) {
      if (r.id == rewayaId) return r.name;
    }
    return '';
  }

  Future<void> incrementTasbihTotal([int delta = 1]) async {
    _tasbihTotal += delta;
    notifyListeners();
    await storage.saveTasbihTotal(_tasbihTotal);
  }

  Future<void> resetTasbihTotal() async {
    _tasbihTotal = 0;
    notifyListeners();
    await storage.saveTasbihTotal(0);
  }

  Future<void> clearCachesAndReload() async {
    await storage.clearApiCaches();
    await Future.wait([loadCatalog(), loadPrayerTimes()]);
  }
}