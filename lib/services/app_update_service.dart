import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class AppReleaseInfo {
  final String version;
  final String tagName;
  final String apkUrl;
  final String releaseNotes;
  final int sizeBytes;

  const AppReleaseInfo({
    required this.version,
    required this.tagName,
    required this.apkUrl,
    required this.releaseNotes,
    required this.sizeBytes,
  });
}

enum ApkInstallResult { started, permissionRequired, failed }

class AppUpdateService {
  static const _latestReleaseUrl =
      'https://api.github.com/repos/ayaadamr50-source/quran_kareem/releases/latest';
  static const _installerChannel =
      MethodChannel('com.jamialqurra.quran_kareem/installer');

  final http.Client _client;

  AppUpdateService({http.Client? client}) : _client = client ?? http.Client();

  static String normalizeVersion(String raw) {
    var v = raw.trim();
    if (v.startsWith('v') || v.startsWith('V')) {
      v = v.substring(1);
    }
    final plusIndex = v.indexOf('+');
    if (plusIndex >= 0) {
      v = v.substring(0, plusIndex);
    }
    final dashIndex = v.indexOf('-');
    if (dashIndex >= 0) {
      v = v.substring(0, dashIndex);
    }
    return v.trim();
  }

  /// Returns true when [remoteVersion] is strictly newer than [currentVersion].
  static bool isVersionNewer(String remoteVersion, String currentVersion) {
    final remoteParts = normalizeVersion(remoteVersion)
        .split('.')
        .map((p) => int.tryParse(p) ?? 0)
        .toList();
    final currentParts = normalizeVersion(currentVersion)
        .split('.')
        .map((p) => int.tryParse(p) ?? 0)
        .toList();

    final maxLen = remoteParts.length > currentParts.length
        ? remoteParts.length
        : currentParts.length;
    for (var i = 0; i < maxLen; i++) {
      final r = i < remoteParts.length ? remoteParts[i] : 0;
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (r > c) return true;
      if (r < c) return false;
    }
    return false;
  }

  Future<String> getCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (_) {
      return '1.0.0';
    }
  }

  Future<AppReleaseInfo?> checkForUpdate({String? currentVersionOverride}) async {
    final currentVersion = currentVersionOverride ?? await getCurrentVersion();

    final response = await _client.get(
      Uri.parse(_latestReleaseUrl),
      headers: const {'Accept': 'application/vnd.github+json'},
    ).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('تعذّر التحقق من التحديثات (رمز ${response.statusCode})');
    }

    final map = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final tagName = (map['tag_name'] ?? '').toString().trim();
    if (tagName.isEmpty) return null;

    final remoteVersion = normalizeVersion(tagName);
    if (!isVersionNewer(remoteVersion, currentVersion)) {
      return null;
    }

    final assets = (map['assets'] as List<dynamic>?) ?? const [];
    Map<String, dynamic>? apkAsset;
    for (final item in assets) {
      if (item is Map<String, dynamic>) {
        final name = (item['name'] ?? '').toString().toLowerCase();
        if (name.endsWith('.apk')) {
          apkAsset = item;
          break;
        }
      }
    }

    if (apkAsset == null) return null;
    final apkUrl = (apkAsset['browser_download_url'] ?? '').toString().trim();
    if (apkUrl.isEmpty) return null;

    return AppReleaseInfo(
      version: remoteVersion,
      tagName: tagName,
      apkUrl: apkUrl,
      releaseNotes: (map['body'] ?? '').toString().trim(),
      sizeBytes: (apkAsset['size'] as num?)?.toInt() ?? 0,
    );
  }

  Future<String> downloadApk(
    AppReleaseInfo release, {
    required void Function(double progress, int received, int total) onProgress,
    bool Function()? isCancelled,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final safeVersion = release.version.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
    final file = File('${tempDir.path}/quran_kareem_update_$safeVersion.apk');

    if (await file.exists()) {
      await file.delete();
    }

    final request = http.Request('GET', Uri.parse(release.apkUrl));
    final streamed = await _client.send(request).timeout(const Duration(seconds: 30));

    if (streamed.statusCode != 200) {
      throw Exception('تعذّر تحميل التحديث (رمز ${streamed.statusCode})');
    }

    final total = streamed.contentLength ?? release.sizeBytes;
    var received = 0;
    final sink = file.openWrite();

    try {
      await for (final chunk in streamed.stream) {
        if (isCancelled?.call() ?? false) {
          await sink.close();
          if (await file.exists()) await file.delete();
          throw Exception('تم إلغاء التحميل');
        }
        sink.add(chunk);
        received += chunk.length;
        final progress = total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
        onProgress(progress, received, total);
      }
      await sink.flush();
      await sink.close();
      return file.path;
    } catch (e) {
      await sink.close();
      if (await file.exists()) await file.delete();
      rethrow;
    }
  }

  Future<ApkInstallResult> installApk(String filePath) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return ApkInstallResult.failed;
    }
    try {
      final result = await _installerChannel.invokeMethod<String>(
        'installApk',
        {'path': filePath},
      );
      if (result == 'started') return ApkInstallResult.started;
      if (result == 'permission_required') {
        return ApkInstallResult.permissionRequired;
      }
      return ApkInstallResult.failed;
    } catch (_) {
      return ApkInstallResult.failed;
    }
  }
}
