class Moshaf {
  final int id;
  final String name;
  final int rewayaId;
  final String server;
  final int surahTotal;
  final int moshafType;
  final List<int> surahList;

  const Moshaf({
    required this.id,
    required this.name,
    required this.rewayaId,
    required this.server,
    required this.surahTotal,
    required this.moshafType,
    required this.surahList,
  });

  String get normalizedServer => server.endsWith('/') ? server : '$server/';

  String audioUrlForSurah(int surahId) {
    final padded = surahId.toString().padLeft(3, '0');
    return '$normalizedServer$padded.mp3';
  }

  factory Moshaf.fromJson(Map<String, dynamic> json) {
    final rawList = (json['surah_list'] ?? '').toString();
    final surahs = rawList
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toList();

    return Moshaf(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString().trim(),
      rewayaId: (json['rewaya_id'] as num?)?.toInt() ?? 0,
      server: (json['server'] ?? '').toString().trim(),
      surahTotal: (json['surah_total'] as num?)?.toInt() ?? surahs.length,
      moshafType: (json['moshaf_type'] as num?)?.toInt() ?? 0,
      surahList: surahs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rewaya_id': rewayaId,
        'server': server,
        'surah_total': surahTotal,
        'moshaf_type': moshafType,
        'surah_list': surahList.join(','),
      };
}

class Reciter {
  final int id;
  final String name;
  final String letter;
  final List<Moshaf> moshaf;

  const Reciter({
    required this.id,
    required this.name,
    required this.letter,
    required this.moshaf,
  });

  int get maxSurahCount {
    if (moshaf.isEmpty) return 0;
    return moshaf.map((m) => m.surahTotal).reduce((a, b) => a > b ? a : b);
  }

  Moshaf? get primaryMoshaf {
    if (moshaf.isEmpty) return null;
    final sorted = [...moshaf]..sort((a, b) => b.surahTotal.compareTo(a.surahTotal));
    return sorted.first;
  }

  bool hasRewaya(int rewayaId) => moshaf.any((m) => m.rewayaId == rewayaId);

  factory Reciter.fromJson(Map<String, dynamic> json) {
    final moshafRaw = (json['moshaf'] as List<dynamic>?) ?? const [];
    return Reciter(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString().trim(),
      letter: (json['letter'] ?? '').toString().trim(),
      moshaf: moshafRaw
          .whereType<Map<String, dynamic>>()
          .map(Moshaf.fromJson)
          .where((m) => m.server.isNotEmpty && m.surahList.isNotEmpty)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'letter': letter,
        'moshaf': moshaf.map((m) => m.toJson()).toList(),
      };
}
