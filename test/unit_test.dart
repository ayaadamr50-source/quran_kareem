import 'package:flutter_test/flutter_test.dart';
import 'package:quran_kareem/core/utils/formatters.dart';
import 'package:quran_kareem/core/utils/qibla_utils.dart';
import 'package:quran_kareem/models/prayer_times.dart';
import 'package:quran_kareem/models/reciter.dart';

void main() {
  group('QiblaUtils', () {
    test('calculates Cairo Qibla bearing matching Aladhan (~136.1 deg)', () {
      final bearing = QiblaUtils.calculateQiblaBearing(30.0444, 31.2357);
      expect(bearing, closeTo(136.14, 0.25));
      expect(QiblaUtils.directionLabelAr(bearing), 'الجنوب الشرقي');
    });

    test('calculates distance from Cairo to Kaaba (~1280 km)', () {
      final km = QiblaUtils.distanceToKaabaKm(30.0444, 31.2357);
      expect(km, greaterThan(1200));
      expect(km, lessThan(1350));
    });

    test('normalizes shortest signed angle delta', () {
      expect(QiblaUtils.normalizeDelta(10, 350), closeTo(20, 0.001));
      expect(QiblaUtils.normalizeDelta(350, 10), closeTo(-20, 0.001));
      expect(QiblaUtils.normalizeDelta(136, 136), closeTo(0, 0.001));
    });
  });

  group('Formatters', () {
    test('normalizes Arabic text for search', () {
      expect(Formatters.normalizeArabic('إبْرَاهِيمُ'), 'ابراهيم');
      expect(Formatters.normalizeArabic('سُورَةُ الْبَقَرَةِ'), 'سوره البقره');
      expect(Formatters.normalizeArabic('مصطفى'), 'مصطفي');
    });

    test('formats durations correctly', () {
      expect(Formatters.formatDuration(const Duration(seconds: 45)), '00:45');
      expect(Formatters.formatDuration(const Duration(minutes: 5, seconds: 7)), '05:07');
      expect(Formatters.formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
    });

    test('formats 24h time to 12h Arabic', () {
      expect(Formatters.formatTime12Ar('05:16'), '5:16 ص');
      expect(Formatters.formatTime12Ar('12:00'), '12:00 م');
      expect(Formatters.formatTime12Ar('17:02'), '5:02 م');
      expect(Formatters.formatTime12Ar('00:15'), '12:15 ص');
    });
  });

  group('Models', () {
    test('builds valid zero-padded MP3Quran audio URL', () {
      final reciter = Reciter.fromJson({
        'id': 118,
        'name': 'محمود خليل الحصري',
        'letter': 'م',
        'moshaf': [
          {
            'id': 1,
            'name': 'حفص عن عاصم - مرتل',
            'rewaya_id': 1,
            'server': 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1',
            'surah_total': 114,
            'moshaf_type': 11,
            'surah_list': '1,2,114',
          }
        ],
      });
      final moshaf = reciter.primaryMoshaf!;
      expect(moshaf.audioUrlForSurah(1), 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1/001.mp3');
      expect(moshaf.audioUrlForSurah(114), 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1/114.mp3');
    });

    test('computes next prayer correctly including rollover after Isha', () {
      final data = PrayerTimesData(
        fajr: '05:16',
        sunrise: '06:49',
        dhuhr: '11:56',
        asr: '14:43',
        maghrib: '17:02',
        isha: '18:25',
        hijriDate: '17-07-1448',
        hijriWeekdayAr: 'السبت',
        hijriMonthAr: 'رجب',
        hijriDay: '17',
        hijriYear: '1448',
        gregorianDate: '26-12-2026',
        cityName: 'القاهرة',
        methodId: 5,
        fetchedForDate: DateTime(2026, 12, 26),
      );
      final beforeDhuhr = data.getNextPrayer(DateTime(2026, 12, 26, 10, 0));
      expect(beforeDhuhr.key, 'Dhuhr');

      final afterIsha = data.getNextPrayer(DateTime(2026, 12, 26, 20, 0));
      expect(afterIsha.key, 'Fajr');
      expect(afterIsha.dateTime.day, 27);
    });
  });
}
