import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quran_kareem/main.dart';
import 'package:quran_kareem/services/app_state.dart';
import 'package:quran_kareem/services/audio_player_service.dart';
import 'package:quran_kareem/services/prayer_times_service.dart';
import 'package:quran_kareem/services/quran_api_service.dart';
import 'package:quran_kareem/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App renders main Arabic navigation tabs cleanly', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();

    final audio = AudioPlayerService(storage);
    final appState = AppState(
      storage: storage,
      quranApi: QuranApiService(storage),
      prayerApi: PrayerTimesService(storage),
      audio: audio,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: appState),
          ChangeNotifierProvider.value(value: audio),
        ],
        child: const QuranKareemApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('جامع القراء'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('القراء'), findsOneWidget);
    expect(find.text('المواقيت'), findsOneWidget);
    expect(find.text('الأذكار'), findsOneWidget);
    expect(find.text('القبلة'), findsOneWidget);

    // Switch to Azkar tab
    await tester.tap(find.text('الأذكار'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('أذكار الصباح'), findsOneWidget);
    expect(find.text('أذكار المساء'), findsOneWidget);

    // Switch to Qibla tab
    await tester.tap(find.text('القبلة'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('اتجاه القبلة'), findsOneWidget);

    // Dispose cleanly before timer checks
    await tester.pumpWidget(const SizedBox.shrink());
    audio.dispose();
  });
}
