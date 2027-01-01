import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/cities.dart';
import '../models/prayer_times.dart';
import 'storage_service.dart';

class PrayerTimesService {
  static const _baseUrl = 'https://api.aladhan.com/v1';
  final StorageService _storage;
  final http.Client _client;

  PrayerTimesService(this._storage, {http.Client? client})
      : _client = client ?? http.Client();

  String _todayStr() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
  }

  PrayerTimesData? readCached() {
    final raw = _storage.getPrayerCache();
    if (raw == null || raw.isEmpty) return null;
    try {
      final data =
          PrayerTimesData.fromCacheJson(jsonDecode(raw) as Map<String, dynamic>);
      final now = DateTime.now();
      final f = data.fetchedForDate;
      final isToday = f.year == now.year && f.month == now.month && f.day == now.day;
      // كاش قديم من يوم فات: ما نعرضش تاريخه، نجبر التطبيق يجيب تاريخ النهاردة
      if (!isToday) return null;
      return data;
    } catch (_) {
      return null;
    }
  }

  Future<PrayerTimesData> fetchByCity(CityOption city, {int? methodId}) async {
    final method = methodId ?? city.defaultMethod;
    final uri = Uri.parse('$_baseUrl/timingsByCity/${_todayStr()}')
        .replace(queryParameters: {
      'city': city.apiCity,
      'country': city.apiCountry,
      'method': method.toString(),
    });

    final res = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('تعذّر تحميل مواقيت الصلاة');
    }
    final map = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final data = PrayerTimesData.fromAladhanJson(
      map,
      cityName: city.displayName,
      methodId: method,
    );
    await _storage.savePrayerCache(jsonEncode(data.toJson()));
    return data;
  }

  Future<PrayerTimesData> fetchByCoordinates({
    required double latitude,
    required double longitude,
    required String label,
    required int methodId,
  }) async {
    final uri = Uri.parse('$_baseUrl/timings/${_todayStr()}')
        .replace(queryParameters: {
      'latitude': latitude.toStringAsFixed(4),
      'longitude': longitude.toStringAsFixed(4),
      'method': methodId.toString(),
    });

    final res = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('تعذّر تحميل مواقيت الصلاة لموقعك');
    }
    final map = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final data = PrayerTimesData.fromAladhanJson(
      map,
      cityName: label,
      methodId: methodId,
    );
    await _storage.savePrayerCache(jsonEncode(data.toJson()));
    return data;
  }
}