class CityOption {
  final String id;
  final String nameAr;
  final String countryAr;
  final String apiCity;
  final String apiCountry;
  final double latitude;
  final double longitude;
  final int defaultMethod;

  const CityOption({
    required this.id,
    required this.nameAr,
    required this.countryAr,
    required this.apiCity,
    required this.apiCountry,
    required this.latitude,
    required this.longitude,
    this.defaultMethod = 5,
  });

  String get displayName => '$nameAr، $countryAr';

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameAr': nameAr,
        'countryAr': countryAr,
        'apiCity': apiCity,
        'apiCountry': apiCountry,
        'latitude': latitude,
        'longitude': longitude,
        'defaultMethod': defaultMethod,
      };

  factory CityOption.fromJson(Map<String, dynamic> json) => CityOption(
        id: json['id'] as String,
        nameAr: json['nameAr'] as String,
        countryAr: json['countryAr'] as String,
        apiCity: json['apiCity'] as String,
        apiCountry: json['apiCountry'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        defaultMethod: (json['defaultMethod'] as num?)?.toInt() ?? 5,
      );
}

class CalculationMethodOption {
  final int id;
  final String nameAr;

  const CalculationMethodOption(this.id, this.nameAr);
}

const List<CalculationMethodOption> kCalculationMethods = [
  CalculationMethodOption(5, 'الهيئة المصرية العامة للمساحة'),
  CalculationMethodOption(4, 'أم القرى - مكة المكرمة'),
  CalculationMethodOption(3, 'رابطة العالم الإسلامي'),
  CalculationMethodOption(8, 'دول الخليج'),
  CalculationMethodOption(9, 'الكويت'),
  CalculationMethodOption(10, 'قطر'),
  CalculationMethodOption(16, 'دبي'),
  CalculationMethodOption(18, 'تونس'),
  CalculationMethodOption(19, 'الجزائر'),
  CalculationMethodOption(21, 'المغرب'),
  CalculationMethodOption(23, 'الأردن'),
  CalculationMethodOption(2, 'أمريكا الشمالية (ISNA)'),
];

const List<CityOption> kArabCities = [
  // مصر
  CityOption(id: 'cairo', nameAr: 'القاهرة', countryAr: 'مصر', apiCity: 'Cairo', apiCountry: 'Egypt', latitude: 30.0444, longitude: 31.2357, defaultMethod: 5),
  CityOption(id: 'alex', nameAr: 'الإسكندرية', countryAr: 'مصر', apiCity: 'Alexandria', apiCountry: 'Egypt', latitude: 31.2001, longitude: 29.9187, defaultMethod: 5),
  CityOption(id: 'giza', nameAr: 'الجيزة', countryAr: 'مصر', apiCity: 'Giza', apiCountry: 'Egypt', latitude: 30.0131, longitude: 31.2089, defaultMethod: 5),
  CityOption(id: 'mansoura', nameAr: 'المنصورة', countryAr: 'مصر', apiCity: 'Mansoura', apiCountry: 'Egypt', latitude: 31.0409, longitude: 31.3785, defaultMethod: 5),
  CityOption(id: 'tanta', nameAr: 'طنطا', countryAr: 'مصر', apiCity: 'Tanta', apiCountry: 'Egypt', latitude: 30.7865, longitude: 31.0004, defaultMethod: 5),
  CityOption(id: 'zagazig', nameAr: 'الزقازيق', countryAr: 'مصر', apiCity: 'Zagazig', apiCountry: 'Egypt', latitude: 30.5877, longitude: 31.5020, defaultMethod: 5),
  CityOption(id: 'assiut', nameAr: 'أسيوط', countryAr: 'مصر', apiCity: 'Asyut', apiCountry: 'Egypt', latitude: 27.1783, longitude: 31.1859, defaultMethod: 5),
  CityOption(id: 'luxor', nameAr: 'الأقصر', countryAr: 'مصر', apiCity: 'Luxor', apiCountry: 'Egypt', latitude: 25.6872, longitude: 32.6396, defaultMethod: 5),
  CityOption(id: 'aswan', nameAr: 'أسوان', countryAr: 'مصر', apiCity: 'Aswan', apiCountry: 'Egypt', latitude: 24.0889, longitude: 32.8998, defaultMethod: 5),
  // السعودية والحرمين
  CityOption(id: 'makkah', nameAr: 'مكة المكرمة', countryAr: 'السعودية', apiCity: 'Makkah', apiCountry: 'Saudi Arabia', latitude: 21.4225, longitude: 39.8262, defaultMethod: 4),
  CityOption(id: 'madinah', nameAr: 'المدينة المنورة', countryAr: 'السعودية', apiCity: 'Madinah', apiCountry: 'Saudi Arabia', latitude: 24.5247, longitude: 39.5692, defaultMethod: 4),
  CityOption(id: 'riyadh', nameAr: 'الرياض', countryAr: 'السعودية', apiCity: 'Riyadh', apiCountry: 'Saudi Arabia', latitude: 24.7136, longitude: 46.6753, defaultMethod: 4),
  CityOption(id: 'jeddah', nameAr: 'جدة', countryAr: 'السعودية', apiCity: 'Jeddah', apiCountry: 'Saudi Arabia', latitude: 21.4858, longitude: 39.1925, defaultMethod: 4),
  // الخليج والشام والمغرب العربي
  CityOption(id: 'dubai', nameAr: 'دبي', countryAr: 'الإمارات', apiCity: 'Dubai', apiCountry: 'United Arab Emirates', latitude: 25.2048, longitude: 55.2708, defaultMethod: 16),
  CityOption(id: 'abudhabi', nameAr: 'أبو ظبي', countryAr: 'الإمارات', apiCity: 'Abu Dhabi', apiCountry: 'United Arab Emirates', latitude: 24.4539, longitude: 54.3773, defaultMethod: 16),
  CityOption(id: 'kuwait', nameAr: 'مدينة الكويت', countryAr: 'الكويت', apiCity: 'Kuwait City', apiCountry: 'Kuwait', latitude: 29.3759, longitude: 47.9774, defaultMethod: 9),
  CityOption(id: 'doha', nameAr: 'الدوحة', countryAr: 'قطر', apiCity: 'Doha', apiCountry: 'Qatar', latitude: 25.2854, longitude: 51.5310, defaultMethod: 10),
  CityOption(id: 'manama', nameAr: 'المنامة', countryAr: 'البحرين', apiCity: 'Manama', apiCountry: 'Bahrain', latitude: 26.2285, longitude: 50.5860, defaultMethod: 8),
  CityOption(id: 'muscat', nameAr: 'مسقط', countryAr: 'عُمان', apiCity: 'Muscat', apiCountry: 'Oman', latitude: 23.5880, longitude: 58.3829, defaultMethod: 8),
  CityOption(id: 'amman', nameAr: 'عمّان', countryAr: 'الأردن', apiCity: 'Amman', apiCountry: 'Jordan', latitude: 31.9539, longitude: 35.9106, defaultMethod: 23),
  CityOption(id: 'jerusalem', nameAr: 'القدس', countryAr: 'فلسطين', apiCity: 'Jerusalem', apiCountry: 'Palestine', latitude: 31.7683, longitude: 35.2137, defaultMethod: 4),
  CityOption(id: 'baghdad', nameAr: 'بغداد', countryAr: 'العراق', apiCity: 'Baghdad', apiCountry: 'Iraq', latitude: 33.3152, longitude: 44.3661, defaultMethod: 3),
  CityOption(id: 'damascus', nameAr: 'دمشق', countryAr: 'سوريا', apiCity: 'Damascus', apiCountry: 'Syria', latitude: 33.5138, longitude: 36.2765, defaultMethod: 3),
  CityOption(id: 'beirut', nameAr: 'بيروت', countryAr: 'لبنان', apiCity: 'Beirut', apiCountry: 'Lebanon', latitude: 33.8938, longitude: 35.5018, defaultMethod: 3),
  CityOption(id: 'khartoum', nameAr: 'الخرطوم', countryAr: 'السودان', apiCity: 'Khartoum', apiCountry: 'Sudan', latitude: 15.5007, longitude: 32.5599, defaultMethod: 5),
  CityOption(id: 'sanaa', nameAr: 'صنعاء', countryAr: 'اليمن', apiCity: 'Sanaa', apiCountry: 'Yemen', latitude: 15.3694, longitude: 44.1910, defaultMethod: 4),
  CityOption(id: 'tripoli', nameAr: 'طرابلس', countryAr: 'ليبيا', apiCity: 'Tripoli', apiCountry: 'Libya', latitude: 32.8872, longitude: 13.1913, defaultMethod: 5),
  CityOption(id: 'tunis', nameAr: 'تونس', countryAr: 'تونس', apiCity: 'Tunis', apiCountry: 'Tunisia', latitude: 36.8065, longitude: 10.1815, defaultMethod: 18),
  CityOption(id: 'algiers', nameAr: 'الجزائر', countryAr: 'الجزائر', apiCity: 'Algiers', apiCountry: 'Algeria', latitude: 36.7538, longitude: 3.0588, defaultMethod: 19),
  CityOption(id: 'rabat', nameAr: 'الرباط', countryAr: 'المغرب', apiCity: 'Rabat', apiCountry: 'Morocco', latitude: 34.0209, longitude: -6.8416, defaultMethod: 21),
];

/// Featured reciter IDs verified from MP3Quran v3 API (Egypt legends + world favorites)
const List<int> kFeaturedReciterIds = [
  118, // محمود خليل الحصري
  112, // محمد صديق المنشاوي
  51,  // عبدالباسط عبدالصمد
  241, // محمد رفعت
  125, // مصطفى إسماعيل
  106, // محمد الطبلاوي
  121, // محمود علي البنا
  111, // محمد جبريل
  123, // مشاري العفاسي
  102, // ماهر المعيقلي
  54,  // عبدالرحمن السديس
  31,  // سعود الشريم
  92,  // ياسر الدوسري
  86,  // ناصر القطامي
  30,  // سعد الغامدي
  12,  // إدريس أبكر
  81,  // فارس عباد
  5,   // أحمد بن علي العجمي
  109, // محمد أيوب
];
