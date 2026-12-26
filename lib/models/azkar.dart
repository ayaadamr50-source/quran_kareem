class ZikrItem {
  final String text;
  final int targetCount;
  final String reference;
  final String virtue;

  const ZikrItem({
    required this.text,
    required this.targetCount,
    this.reference = '',
    this.virtue = '',
  });
}

class AzkarCategory {
  final String id;
  final String title;
  final String subtitle;
  final String iconKey;
  final List<ZikrItem> items;

  const AzkarCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    required this.items,
  });
}
