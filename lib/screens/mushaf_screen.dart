import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../services/quran_text_service.dart';

String _arabicNumber(int n) {
  const digits = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
  return n.toString().split('').map((d) => digits[int.parse(d)]).join();
}

class MushafScreen extends StatelessWidget {
  const MushafScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('المصحف'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<QuranSurahText>>(
        future: QuranTextService.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: AppColors.gold));
          }
          if (snapshot.hasError) {
            return Center(child: Text('حصلت مشكلة في تحميل المصحف', style: TextStyle(color: AppColors.textSecondary)));
          }
          final surahs = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: surahs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final s = surahs[i];
              final type = s.revelationType == 'Meccan' ? 'مكية' : 'مدنية';
              return Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.emerald.withValues(alpha: 0.25),
                    child: Text(_arabicNumber(s.number), style: const TextStyle(color: AppColors.gold, fontSize: 13)),
                  ),
                  title: Text(s.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                  subtitle: Text('$type • ${_arabicNumber(s.ayahs.length)} آية', style: TextStyle(color: AppColors.textSecondary)),
                  trailing: Text(s.englishName, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SurahReaderScreen(surah: s))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class SurahReaderScreen extends StatefulWidget {
  final QuranSurahText surah;
  const SurahReaderScreen({super.key, required this.surah});

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  double _fontSize = 26;

  @override
  Widget build(BuildContext context) {
    final s = widget.surah;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(s.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: () => setState(() => _fontSize = (_fontSize - 2).clamp(18, 44)),
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: () => setState(() => _fontSize = (_fontSize + 2).clamp(18, 44)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Text.rich(
            TextSpan(
              children: [
                for (final ayah in s.ayahs) ...[
                  TextSpan(text: '${ayah.text} '),
                  TextSpan(
                    text: '﴿${_arabicNumber(ayah.numberInSurah)}﴾ ',
                    style: const TextStyle(color: AppColors.gold),
                  ),
                ],
              ],
            ),
            textAlign: TextAlign.justify,
            style: TextStyle(color: AppColors.textPrimary, fontSize: _fontSize, height: 2.1),
          ),
        ),
      ),
    );
  }
}
