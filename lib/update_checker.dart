import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
bool _updateChecked = false;
Future<void> checkForUpdate(BuildContext context) async {
  if (kIsWeb) return;
    if (_updateChecked) return;
  _updateChecked = true;
  try {
    final response = await http.get(
      Uri.parse(
        'https://api.github.com/repos/ayaadamr50-source/quran_kareem/releases/latest',
      ),
      headers: {'Accept': 'application/vnd.github+json'},
    );
    if (response.statusCode != 200) return;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final latestVersion =
        (data['tag_name'] as String).replaceAll('v', '').trim();
    final info = await PackageInfo.fromPlatform();

    if (!_isNewer(latestVersion, info.version)) return;

    String? apkUrl;
    for (final asset in data['assets'] as List) {
      if (asset['name'] == 'app-release.apk') {
        apkUrl = asset['browser_download_url'] as String;
      }
    }
    if (apkUrl == null || !context.mounted) return;

    final shouldUpdate = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('في تحديث جديد'),
        content: Text('نزلت نسخة جديدة $latestVersion، تحدّث دلوقتي؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('بعدين'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حدّث دلوقتي'),
          ),
        ],
      ),
    );

    if (shouldUpdate != true || !context.mounted) return;
    _downloadAndInstall(context, apkUrl);
  } catch (_) {}
}

bool _isNewer(String latest, String current) {
  final a = latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  final b = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  for (var i = 0; i < 3; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

void _downloadAndInstall(BuildContext context, String url) {
  final progress = ValueNotifier<String>('جاري تنزيل التحديث...');
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('التحديث'),
      content: ValueListenableBuilder<String>(
        valueListenable: progress,
        builder: (context, value, child) => Text(value),
      ),
    ),
  );

  OtaUpdate()
      .execute(url, destinationFilename: 'quran_kareem_update.apk')
      .listen(
        (event) {
          if (event.status == OtaStatus.DOWNLOADING) {
            progress.value = 'جاري تنزيل التحديث... ${event.value}%';
          } else if (event.status == OtaStatus.INSTALLING) {
            progress.value = 'خلص التنزيل، جاري التثبيت...';
          } else if (event.status == OtaStatus.PERMISSION_NOT_GRANTED_ERROR) {
            progress.value =
                'اسمح للبرنامج بتثبيت التطبيقات من الإعدادات وحاول تاني';
          }
        },
        onError: (_) {
          progress.value = 'حصلت مشكلة في التنزيل، حاول تاني';
        },
      );
}
