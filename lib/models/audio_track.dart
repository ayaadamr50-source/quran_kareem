enum TrackKind { surah, radio }

class AudioTrack {
  final TrackKind kind;
  final String title;
  final String subtitle;
  final String url;
  final int? reciterId;
  final String? reciterName;
  final int? moshafId;
  final String? moshafName;
  final int? surahId;
  final List<int> surahList;
  final String? serverBase;
  final int? radioId;

  const AudioTrack({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.url,
    this.reciterId,
    this.reciterName,
    this.moshafId,
    this.moshafName,
    this.surahId,
    this.surahList = const [],
    this.serverBase,
    this.radioId,
  });

  bool get isRadio => kind == TrackKind.radio;

  String get uniqueKey => isRadio
      ? 'radio_$radioId'
      : 'surah_${reciterId}_${moshafId}_$surahId';

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'title': title,
        'subtitle': subtitle,
        'url': url,
        'reciterId': reciterId,
        'reciterName': reciterName,
        'moshafId': moshafId,
        'moshafName': moshafName,
        'surahId': surahId,
        'surahList': surahList,
        'serverBase': serverBase,
        'radioId': radioId,
      };

  factory AudioTrack.fromJson(Map<String, dynamic> json) => AudioTrack(
        kind: (json['kind'] == 'radio') ? TrackKind.radio : TrackKind.surah,
        title: (json['title'] ?? '').toString(),
        subtitle: (json['subtitle'] ?? '').toString(),
        url: (json['url'] ?? '').toString(),
        reciterId: (json['reciterId'] as num?)?.toInt(),
        reciterName: json['reciterName'] as String?,
        moshafId: (json['moshafId'] as num?)?.toInt(),
        moshafName: json['moshafName'] as String?,
        surahId: (json['surahId'] as num?)?.toInt(),
        surahList: ((json['surahList'] as List<dynamic>?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        serverBase: json['serverBase'] as String?,
        radioId: (json['radioId'] as num?)?.toInt(),
      );
}
