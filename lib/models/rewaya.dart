class Rewaya {
  final int id;
  final String name;

  const Rewaya({
    required this.id,
    required this.name,
  });

  factory Rewaya.fromJson(Map<String, dynamic> json) {
    return Rewaya(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}
