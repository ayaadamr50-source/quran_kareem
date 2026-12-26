class PrayerItem {
  final String key;
  final String nameAr;
  final String time24;
  final DateTime dateTime;

  const PrayerItem({
    required this.key,
    required this.nameAr,
    required this.time24,
    required this.dateTime,
  });
}

class PrayerTimesData {
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String hijriDate;
  final String hijriWeekdayAr;
  final String hijriMonthAr;
  final String hijriDay;
  final String hijriYear;
  final String gregorianDate;
  final String cityName;
  final int methodId;
  final DateTime fetchedForDate;

  const PrayerTimesData({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.hijriDate,
    required this.hijriWeekdayAr,
    required this.hijriMonthAr,
    required this.hijriDay,
    required this.hijriYear,
    required this.gregorianDate,
    required this.cityName,
    required this.methodId,
    required this.fetchedForDate,
  });

  String get fullHijriDisplay =>
      hijriWeekdayAr.isNotEmpty ? '$hijriWeekdayAr، $hijriDay $hijriMonthAr $hijriYear هـ' : hijriDate;

  List<PrayerItem> getItemsForDate(DateTime baseDate) {
    DateTime parseTime(String time24) {
      final clean = time24.split(' ').first;
      final parts = clean.split(':');
      final hour = int.tryParse(parts.isNotEmpty ? parts[0] : '0') ?? 0;
      final min = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
      return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, min);
    }

    return [
      PrayerItem(key: 'Fajr', nameAr: 'الفجر', time24: fajr, dateTime: parseTime(fajr)),
      PrayerItem(key: 'Sunrise', nameAr: 'الشروق', time24: sunrise, dateTime: parseTime(sunrise)),
      PrayerItem(key: 'Dhuhr', nameAr: 'الظهر', time24: dhuhr, dateTime: parseTime(dhuhr)),
      PrayerItem(key: 'Asr', nameAr: 'العصر', time24: asr, dateTime: parseTime(asr)),
      PrayerItem(key: 'Maghrib', nameAr: 'المغرب', time24: maghrib, dateTime: parseTime(maghrib)),
      PrayerItem(key: 'Isha', nameAr: 'العشاء', time24: isha, dateTime: parseTime(isha)),
    ];
  }

  /// Returns next upcoming prayer (excluding Sunrise unless desired; we track fard prayers).
  PrayerItem getNextPrayer(DateTime now) {
    final items = getItemsForDate(now).where((p) => p.key != 'Sunrise').toList();
    for (final p in items) {
      if (p.dateTime.isAfter(now)) {
        return p;
      }
    }
    // After Isha -> next prayer is tomorrow's Fajr
    final tomorrowItems = getItemsForDate(now.add(const Duration(days: 1)));
    return tomorrowItems.first;
  }

  factory PrayerTimesData.fromAladhanJson(
    Map<String, dynamic> json, {
    required String cityName,
    required int methodId,
  }) {
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    final timings = (data['timings'] as Map<String, dynamic>?) ?? {};
    final date = (data['date'] as Map<String, dynamic>?) ?? {};
    final hijri = (date['hijri'] as Map<String, dynamic>?) ?? {};
    final hijriWeekday = (hijri['weekday'] as Map<String, dynamic>?) ?? {};
    final hijriMonth = (hijri['month'] as Map<String, dynamic>?) ?? {};
    final gregorian = (date['gregorian'] as Map<String, dynamic>?) ?? {};

    String clean(dynamic v) => (v ?? '00:00').toString().split(' ').first;

    return PrayerTimesData(
      fajr: clean(timings['Fajr']),
      sunrise: clean(timings['Sunrise']),
      dhuhr: clean(timings['Dhuhr']),
      asr: clean(timings['Asr']),
      maghrib: clean(timings['Maghrib']),
      isha: clean(timings['Isha']),
      hijriDate: (hijri['date'] ?? '').toString(),
      hijriWeekdayAr: (hijriWeekday['ar'] ?? '').toString(),
      hijriMonthAr: (hijriMonth['ar'] ?? '').toString(),
      hijriDay: (hijri['day'] ?? '').toString(),
      hijriYear: (hijri['year'] ?? '').toString(),
      gregorianDate: (gregorian['date'] ?? '').toString(),
      cityName: cityName,
      methodId: methodId,
      fetchedForDate: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'fajr': fajr,
        'sunrise': sunrise,
        'dhuhr': dhuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
        'hijriDate': hijriDate,
        'hijriWeekdayAr': hijriWeekdayAr,
        'hijriMonthAr': hijriMonthAr,
        'hijriDay': hijriDay,
        'hijriYear': hijriYear,
        'gregorianDate': gregorianDate,
        'cityName': cityName,
        'methodId': methodId,
        'fetchedForDate': fetchedForDate.toIso8601String(),
      };

  factory PrayerTimesData.fromCacheJson(Map<String, dynamic> json) => PrayerTimesData(
        fajr: (json['fajr'] ?? '05:00').toString(),
        sunrise: (json['sunrise'] ?? '06:30').toString(),
        dhuhr: (json['dhuhr'] ?? '12:00').toString(),
        asr: (json['asr'] ?? '15:00').toString(),
        maghrib: (json['maghrib'] ?? '17:30').toString(),
        isha: (json['isha'] ?? '19:00').toString(),
        hijriDate: (json['hijriDate'] ?? '').toString(),
        hijriWeekdayAr: (json['hijriWeekdayAr'] ?? '').toString(),
        hijriMonthAr: (json['hijriMonthAr'] ?? '').toString(),
        hijriDay: (json['hijriDay'] ?? '').toString(),
        hijriYear: (json['hijriYear'] ?? '').toString(),
        gregorianDate: (json['gregorianDate'] ?? '').toString(),
        cityName: (json['cityName'] ?? 'القاهرة').toString(),
        methodId: (json['methodId'] as num?)?.toInt() ?? 5,
        fetchedForDate: DateTime.tryParse((json['fetchedForDate'] ?? '').toString()) ?? DateTime.now(),
      );
}
