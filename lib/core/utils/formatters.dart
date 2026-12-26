class Formatters {
  static String formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400 * 10);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$mm:$ss';
  }

  /// Normalizes Arabic text for forgiving search (removes tashkeel and unifies alef/ya/taa marbuta).
  static String normalizeArabic(String input) {
    var s = input.trim().toLowerCase();
    // Remove Arabic diacritics (tashkeel) and tatweel
    s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
    // Unify Alef forms
    s = s.replaceAll(RegExp(r'[إأآٱ]'), 'ا');
    // Unify Alef Maksura & Ya
    s = s.replaceAll('ى', 'ي');
    // Unify Taa Marbuta
    s = s.replaceAll('ة', 'ه');
    // Remove extra spaces
    s = s.replaceAll(RegExp(r'\s+'), ' ');
    return s;
  }

  /// Formats 24-hour "HH:mm" time into 12-hour Arabic format (e.g. 05:16 ص).
  static String formatTime12Ar(String time24) {
    final clean = time24.split(' ').first;
    final parts = clean.split(':');
    if (parts.length < 2) return clean;
    final hour24 = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1].padLeft(2, '0');
    final isPm = hour24 >= 12;
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    final suffix = isPm ? 'م' : 'ص';
    return '$hour12:$minute $suffix';
  }

  static String formatCountdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    final hours = d.inHours.toString().padLeft(2, '0');
    final mins = (d.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }

  static String formatSurahCount(int count) {
    if (count == 114) return 'المصحف كامل (114 سورة)';
    if (count == 1) return 'سورة واحدة';
    if (count == 2) return 'سورتان';
    if (count >= 3 && count <= 10) return '$count سور';
    return '$count سورة';
  }
}
