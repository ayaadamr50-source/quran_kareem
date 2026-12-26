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

  PrayerTimesData? readCached() {
    final raw = _storage.getPrayerCache();
    if (raw == null || raw.isEmpty) return null;
    try {
      return PrayerTimesData.fromCacheJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<PrayerTimesData> fetchByCity(CityOption city, {int? methodId}) async {
    final method = methodId ?? city.defaultMethod;
    final uri = Uri.parse('$_baseUrl/timingsByCity').replace(queryParameters: {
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
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
    final uri = Uri.parse('$_baseUrl/timings/$dateStr').replace(queryParameters: {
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
