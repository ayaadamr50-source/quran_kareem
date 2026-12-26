class Surah {
  final int id;
  final String name;
  final int startPage;
  final int endPage;
  final bool isMakki;

  const Surah({
    required this.id,
    required this.name,
    required this.startPage,
    required this.endPage,
    required this.isMakki,
  });

  String get revelationLabel => isMakki ? 'مكية' : 'مدنية';

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString().trim(),
      startPage: (json['start_page'] as num?)?.toInt() ?? 1,
      endPage: (json['end_page'] as num?)?.toInt() ?? 1,
      isMakki: ((json['makkia'] as num?)?.toInt() ?? 1) == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'start_page': startPage,
        'end_page': endPage,
        'makkia': isMakki ? 1 : 0,
      };
}
