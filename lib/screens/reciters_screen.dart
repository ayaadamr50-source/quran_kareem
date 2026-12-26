import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/utils/formatters.dart';
import '../models/reciter.dart';
import '../services/app_state.dart';
import '../widgets/reciter_card.dart';
import 'reciter_detail_screen.dart';

class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key});

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  int? _selectedRewayaId; // null => All
  bool _onlyFavorites = false;
  bool _onlyComplete = false;
  String? _selectedLetter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Reciter> _filterReciters(AppState state) {
    final normQuery = Formatters.normalizeArabic(_query);
    return state.reciters.where((r) {
      if (_onlyFavorites && !state.isFavoriteReciter(r.id)) return false;
      if (_onlyComplete && r.maxSurahCount < 114) return false;
      if (_selectedRewayaId != null && !r.hasRewaya(_selectedRewayaId!)) return false;
      if (_selectedLetter != null && r.letter != _selectedLetter) return false;
      if (normQuery.isNotEmpty) {
        final normName = Formatters.normalizeArabic(r.name);
        final matchesName = normName.contains(normQuery);
        final matchesMoshaf = r.moshaf.any(
          (m) => Formatters.normalizeArabic(m.name).contains(normQuery),
        );
        if (!matchesName && !matchesMoshaf) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final filtered = _filterReciters(state);
    final letters = state.reciters
        .map((r) => r.letter)
        .where((l) => l.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    // Only show riwayat that actually have at least one reciter
    final availableRewayaIds = <int>{};
    for (final r in state.reciters) {
      for (final m in r.moshaf) {
        availableRewayaIds.add(m.rewayaId);
      }
    }
    final riwayat = state.riwayat
        .where((rw) => availableRewayaIds.contains(rw.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('القراء والمشايخ (${filtered.length})'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _onlyFavorites = !_onlyFavorites),
            icon: Icon(
              _onlyFavorites ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _onlyFavorites ? Colors.redAccent : null,
            ),
            tooltip: 'عرض المفضلة فقط',
          ),
          IconButton(
            onPressed: state.loadCatalog,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تحديث القائمة',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search box
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'ابحث باسم الشيخ أو الرواية (مثل: الحصري، المنشاوي، ورش)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),

          // Rewaya & Complete-Moshaf filter chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    label: const Text('الكل'),
                    selected: _selectedRewayaId == null && !_onlyComplete,
                    onSelected: (_) => setState(() {
                      _selectedRewayaId = null;
                      _onlyComplete = false;
                      _selectedLetter = null;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    label: const Text('المصحف كامل'),
                    selected: _onlyComplete,
                    onSelected: (v) => setState(() => _onlyComplete = v),
                  ),
                ),
                for (final rw in riwayat)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(rw.name),
                      selected: _selectedRewayaId == rw.id,
                      onSelected: (selected) {
                        setState(() => _selectedRewayaId = selected ? rw.id : null);
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Quick Arabic letter filter strip
          if (letters.isNotEmpty) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: letters.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final selected = _selectedLetter == null;
                    return Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: InkWell(
                        onTap: () => setState(() => _selectedLetter = null),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Theme.of(context).dividerColor),
                          ),
                          child: Text(
                            'الكل',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  final letter = letters[index - 1];
                  final selected = _selectedLetter == letter;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: InkWell(
                      onTap: () => setState(
                        () => _selectedLetter = selected ? null : letter,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Text(
                          letter,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Theme.of(context).colorScheme.onPrimary
                                : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 8),

          // Main list
          Expanded(
            child: _buildBody(context, state, filtered),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppState state, List<Reciter> filtered) {
    if (state.isLoadingCatalog && state.reciters.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('جارٍ تحميل قائمة جميع القراء والمشايخ...'),
          ],
        ),
      );
    }

    if (state.reciters.isEmpty && state.catalogError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 52, color: Colors.grey),
              const SizedBox(height: 12),
              Text(state.catalogError!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: state.loadCatalog,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off_rounded, size: 48, color: Colors.grey),
              const SizedBox(height: 10),
              Text(
                _onlyFavorites
                    ? 'لم تضف أي قارئ إلى المفضلة بعد.'
                    : 'لا توجد نتائج مطابقة لبحثك.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() {
                    _query = '';
                    _selectedRewayaId = null;
                    _onlyFavorites = false;
                    _onlyComplete = false;
                    _selectedLetter = null;
                  });
                },
                child: const Text('إعادة تعيين الفلاتر'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: state.loadCatalog,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final reciter = filtered[index];
          return ReciterCard(
            reciter: reciter,
            isFavorite: state.isFavoriteReciter(reciter.id),
            onFavoriteTap: () => state.toggleFavoriteReciter(reciter.id),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ReciterDetailScreen(reciter: reciter),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
