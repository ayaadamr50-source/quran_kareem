import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/fallback_surahs.dart';
import '../models/radio_station.dart';
import '../models/reciter.dart';
import '../models/rewaya.dart';
import '../models/surah.dart';
import 'storage_service.dart';

class QuranCatalog {
  final List<Reciter> reciters;
  final List<Surah> suwar;
  final List<Rewaya> riwayat;
  final List<RadioStation> radios;
  final bool fromCache;

  const QuranCatalog({
    required this.reciters,
    required this.suwar,
    required this.riwayat,
    required this.radios,
    this.fromCache = false,
  });
}

class QuranApiService {
  static const _baseUrl = 'https://www.mp3quran.net/api/v3';
  final StorageService _storage;
  final http.Client _client;

  QuranApiService(this._storage, {http.Client? client})
      : _client = client ?? http.Client();

  QuranCatalog? readCachedCatalog() {
    final recitersRaw = _storage.getRecitersCache();
    if (recitersRaw == null || recitersRaw.isEmpty) return null;

    try {
      final reciters = _parseReciters(recitersRaw);
      final suwarRaw = _storage.getSuwarCache();
      final riwayatRaw = _storage.getRiwayatCache();
      final radiosRaw = _storage.getRadiosCache();

      return QuranCatalog(
        reciters: reciters,
        suwar: suwarRaw != null ? _parseSuwar(suwarRaw) : kFallbackSurahs,
        riwayat: riwayatRaw != null ? _parseRiwayat(riwayatRaw) : const [],
        radios: radiosRaw != null ? _parseRadios(radiosRaw) : const [],
        fromCache: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<QuranCatalog> fetchCatalog() async {
    final results = await Future.wait([
      _client.get(Uri.parse('$_baseUrl/reciters?language=ar')).timeout(const Duration(seconds: 20)),
      _client.get(Uri.parse('$_baseUrl/suwar?language=ar')).timeout(const Duration(seconds: 15)),
      _client.get(Uri.parse('$_baseUrl/riwayat?language=ar')).timeout(const Duration(seconds: 15)),
      _client.get(Uri.parse('$_baseUrl/radios?language=ar')).timeout(const Duration(seconds: 15)),
    ]);

    if (results[0].statusCode != 200) {
      throw Exception('تعذّر تحميل قائمة القراء (رمز ${results[0].statusCode})');
    }

    final recitersBody = utf8.decode(results[0].bodyBytes);
    final suwarBody = results[1].statusCode == 200 ? utf8.decode(results[1].bodyBytes) : null;
    final riwayatBody = results[2].statusCode == 200 ? utf8.decode(results[2].bodyBytes) : null;
    final radiosBody = results[3].statusCode == 200 ? utf8.decode(results[3].bodyBytes) : null;

    final reciters = _parseReciters(recitersBody);
    final suwar = suwarBody != null ? _parseSuwar(suwarBody) : kFallbackSurahs;
    final riwayat = riwayatBody != null ? _parseRiwayat(riwayatBody) : const <Rewaya>[];
    final radios = radiosBody != null ? _parseRadios(radiosBody) : const <RadioStation>[];

    await Future.wait([
      _storage.saveRecitersCache(recitersBody),
      if (suwarBody != null) _storage.saveSuwarCache(suwarBody),
      if (riwayatBody != null) _storage.saveRiwayatCache(riwayatBody),
      if (radiosBody != null) _storage.saveRadiosCache(radiosBody),
    ]);

    return QuranCatalog(
      reciters: reciters,
      suwar: suwar.isEmpty ? kFallbackSurahs : suwar,
      riwayat: riwayat,
      radios: radios,
      fromCache: false,
    );
  }

  List<Reciter> _parseReciters(String body) {
    final map = jsonDecode(body) as Map<String, dynamic>;
    final list = (map['reciters'] as List<dynamic>?) ?? const [];
    final reciters = list
        .whereType<Map<String, dynamic>>()
        .map(Reciter.fromJson)
        .where((r) => r.moshaf.isNotEmpty)
        .toList();
    reciters.sort((a, b) => a.name.compareTo(b.name));
    return reciters;
  }

  List<Surah> _parseSuwar(String body) {
    final map = jsonDecode(body) as Map<String, dynamic>;
    final list = (map['suwar'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Surah.fromJson)
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  List<Rewaya> _parseRiwayat(String body) {
    final map = jsonDecode(body) as Map<String, dynamic>;
    final list = (map['riwayat'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Rewaya.fromJson)
        .where((r) => r.name.isNotEmpty)
        .toList();
  }

  List<RadioStation> _parseRadios(String body) {
    final map = jsonDecode(body) as Map<String, dynamic>;
    final list = (map['radios'] as List<dynamic>?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(RadioStation.fromJson)
        .where((r) => r.url.isNotEmpty)
        .toList();
  }
}
