import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_kareem/services/app_update_service.dart';
import 'package:quran_kareem/widgets/update_dialog.dart';

void main() {
  group('AppUpdateService', () {
    test('compares semver versions accurately', () {
      expect(AppUpdateService.isVersionNewer('v1.0.1', '1.0.0'), isTrue);
      expect(AppUpdateService.isVersionNewer('1.1.0', '1.0.9'), isTrue);
      expect(AppUpdateService.isVersionNewer('2.0.0', '1.9.9'), isTrue);
      expect(AppUpdateService.isVersionNewer('v1.0.1', '1.0.1'), isFalse);
      expect(AppUpdateService.isVersionNewer('v1.0.0', '1.0.1'), isFalse);
      expect(AppUpdateService.isVersionNewer('v1.0.1+5', '1.0.1'), isFalse);
    });

    test('returns AppReleaseInfo when GitHub has a newer APK release', () async {
      final client = MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'tag_name': 'v1.0.2',
              'body': 'تحسينات في الأداء',
              'assets': [
                {
                  'name': 'app-release.apk',
                  'size': 56000000,
                  'browser_download_url':
                      'https://github.com/ayaadamr50-source/quran_kareem/releases/download/v1.0.2/app-release.apk',
                }
              ],
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = AppUpdateService(client: client);
      final release = await service.checkForUpdate(currentVersionOverride: '1.0.1');
      expect(release, isNotNull);
      expect(release!.version, '1.0.2');
      expect(release.releaseNotes, 'تحسينات في الأداء');
      expect(release.apkUrl, endsWith('app-release.apk'));

      final none = await service.checkForUpdate(currentVersionOverride: '1.0.2');
      expect(none, isNull);
    });
  });

  testWidgets('AppUpdateDialog renders required Arabic title and actions', (tester) async {
    const release = AppReleaseInfo(
      version: '1.0.2',
      tagName: 'v1.0.2',
      apkUrl: 'https://example.com/app-release.apk',
      releaseNotes: 'إصلاحات عامة',
      sizeBytes: 56000000,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppUpdateDialog(
            release: release,
            currentVersion: '1.0.1',
            service: AppUpdateService(),
          ),
        ),
      ),
    );

    expect(find.text('يوجد تحديث جديد'), findsOneWidget);
    expect(find.text('تحديث الآن'), findsOneWidget);
    expect(find.text('لاحقاً'), findsOneWidget);
    expect(find.textContaining('1.0.2'), findsOneWidget);
  });
}
