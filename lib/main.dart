import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'services/app_state.dart';
import 'services/audio_player_service.dart';
import 'services/prayer_times_service.dart';
import 'services/quran_api_service.dart';
import 'services/quran_audio_handler.dart';
import 'services/storage_service.dart';import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  await storage.init();  await NotificationService.init();

  QuranAudioHandler? audioHandler;
  try {
    audioHandler = await AudioService.init<QuranAudioHandler>(
      builder: () => QuranAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.jamialqurra.quran_kareem.audio',
        androidNotificationChannelName: 'تلاوات القرآن الكريم',
        androidNotificationChannelDescription:
            'إشعار تشغيل تلاوات القرآن الكريم في الخلفية',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'mipmap/ic_launcher',
        androidShowNotificationBadge: false,
        fastForwardInterval: Duration(seconds: 10),
        rewindInterval: Duration(seconds: 10),
      ),
    );
  } catch (_) {
    audioHandler = null;
  }

  final quranApi = QuranApiService(storage);
  final prayerApi = PrayerTimesService(storage);
  final audio = AudioPlayerService(storage, audioHandler: audioHandler);

  final appState = AppState(
    storage: storage,
    quranApi: quranApi,
    prayerApi: prayerApi,
    audio: audio,
  );
  await appState.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider.value(value: audio),
      ],
      child: const QuranKareemApp(),
    ),
  );
}

class QuranKareemApp extends StatelessWidget {
  const QuranKareemApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<AppState, ThemeMode>((s) => s.themeMode);

    return MaterialApp(
      title: 'جامع القراء - القرآن الكريم',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeMode,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainShell(),
    );
  }
}
