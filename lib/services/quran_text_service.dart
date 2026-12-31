import 'dart:convert';
import 'package:flutter/services.dart';

class QuranAyah {
  final int numberInSurah;
  final String text;
  const QuranAyah({required this.numberInSurah, required this.text});
}

class QuranSurahText {
  final int number;
  final String name;
  final String englishName;
  final String revelationType;
  final List<QuranAyah> ayahs;
  const QuranSurahText({
    required this.number,
    required this.name,
    required this.englishName,
    required this.revelationType,
    required this.ayahs,
  });
}

class QuranTextService {
  static List<QuranSurahText>? _cache;

  static Future<List<QuranSurahText>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/quran_uthmani.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final data = decoded['data'] as Map<String, dynamic>;
    final surahs = data['surahs'] as List<dynamic>;
    _cache = surahs.map((s) {
      final surah = s as Map<String, dynamic>;
      final ayahs = (surah['ayahs'] as List<dynamic>).map((a) {
        final ayah = a as Map<String, dynamic>;
        return QuranAyah(
          numberInSurah: ayah['numberInSurah'] as int,
          text: (ayah['text'] as String).trim(),
        );
      }).toList();
      return QuranSurahText(
        number: surah['number'] as int,
        name: surah['name'] as String,
        englishName: surah['englishName'] as String,
        revelationType: surah['revelationType'] as String,
        ayahs: ayahs,
      );
    }).toList();
    return _cache!;
  }
}
