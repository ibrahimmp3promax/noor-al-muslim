import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/islamic_patterns.dart';
import 'khatmah_screen.dart';
import 'surah_reader_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<Surah> _surahs = [];
  bool _loading = true;
  String _searchQuery = '';
  List<SearchAyahHit> _ayahHits = [];
  bool _searchingAyahs = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final surahs = await QuranRepository.instance.getSurahs();
    if (mounted) {
      setState(() {
        _surahs = surahs;
        _loading = false;
      });
    }
  }

  Future<void> _onSearch(String q) async {
    setState(() {
      _searchQuery = q;
      _searchingAyahs = q.trim().length >= 2;
    });
    if (q.trim().length >= 2) {
      final hits = await QuranRepository.instance.searchAyahs(q, limit: 40);
      if (mounted && _searchQuery == q) {
        setState(() {
          _ayahHits = hits;
          _searchingAyahs = false;
        });
      }
    } else {
      setState(() {
        _ayahHits = [];
        _searchingAyahs = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<({int juz, Surah surah, int ayahNumber, int page})> _buildJuzIndex() {
    final result = <({int juz, Surah surah, int ayahNumber, int page})>[];
    final seen = <int>{};
    for (final s in _surahs) {
      for (final a in s.ayahs) {
        if (!seen.contains(a.juz)) {
          seen.add(a.juz);
          result.add((juz: a.juz, surah: s, ayahNumber: a.numberInSurah, page: a.page));
        }
      }
    }
    result.sort((a, b) => a.juz.compareTo(b.juz));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final normQ = QuranRepository.normalizeArabic(_searchQuery);
    final filteredSurahs = normQ.isEmpty
        ? _surahs
        : _surahs.where((s) {
            final nName = QuranRepository.normalizeArabic(s.name);
            return nName.contains(normQ) ||
                s.englishName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                s.number.toString() == _searchQuery.trim();
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('القرآن الكريم'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const KhatmahScreen()),
            ),
            icon: const Icon(Icons.track_changes_rounded),
            tooltip: 'خطة الختمة',
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.accentColor))
          : Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: TextField(
                    onChanged: _onSearch,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن سورة أو آية في المصحف...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () => _onSearch(''),
                              icon: const Icon(Icons.clear_rounded, size: 18),
                            )
                          : null,
                    ),
                  ),
                ),

                if (_searchQuery.trim().isNotEmpty)
                  Expanded(
                    child: _buildSearchResults(filteredSurahs),
                  )
                else ...[
                  // Last Read & Khatmah Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SurahReaderScreen(
                            surahNumber: state.lastSurah,
                            initialAyah: state.lastAyah,
                          ),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(22),
                      child: EmeraldHeroCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 22,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const GoldPill(
                                    text: 'آخر قراءة',
                                    icon: Icons.bookmark_rounded,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    state.lastSurahName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Amiri',
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'الآية ${toArabicDigits(state.lastAyah)} • الصفحة ${toArabicDigits(state.lastPage)}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.goldLight.withValues(alpha: 0.5),
                                ),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: AppColors.goldLight,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TabBar(
                    controller: _tabController,
                    labelColor: context.accentColor,
                    unselectedLabelColor: context.textMuted,
                    indicatorColor: context.accentColor,
                    indicatorWeight: 3,
                    labelStyle: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    tabs: [
                      const Tab(text: 'السور (114)'),
                      const Tab(text: 'الأجزاء (30)'),
                      Tab(text: 'العلامات (${state.bookmarks.length})'),
                    ],
                  ),

                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSurahList(_surahs),
                        _buildJuzList(_buildJuzIndex()),
                        _buildBookmarksList(state),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildSearchResults(List<Surah> surahMatches) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (surahMatches.isNotEmpty) ...[
          Text(
            'السور المطابقة (${surahMatches.length})',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.accentColor,
            ),
          ),
          const SizedBox(height: 8),
          for (final s in surahMatches) ...[
            _SurahTile(surah: s),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 14),
        ],
        if (_searchingAyahs)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_ayahHits.isNotEmpty) ...[
          Text(
            'نتائج الآيات (${_ayahHits.length})',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.accentColor,
            ),
          ),
          const SizedBox(height: 8),
          for (final hit in _ayahHits) ...[
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SurahReaderScreen(
                    surahNumber: hit.surah.number,
                    initialAyah: hit.ayah.numberInSurah,
                  ),
                ),
              ),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      hit.ayah.text,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 20,
                        height: 1.7,
                        color: context.textMain,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${hit.surah.name} • آية ${toArabicDigits(hit.ayah.numberInSurah)} • ص ${hit.ayah.page}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ] else if (surahMatches.isEmpty)
          Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
              child: Text(
                'لم يتم العثور على نتائج مطابقة',
                style: TextStyle(color: context.textMuted, fontSize: 15),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSurahList(List<Surah> surahs) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: surahs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _SurahTile(surah: surahs[i]),
    );
  }

  Widget _buildJuzList(List<({int juz, Surah surah, int ayahNumber, int page})> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final it = items[i];
        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SurahReaderScreen(
                surahNumber: it.surah.number,
                initialAyah: it.ayahNumber,
              ),
            ),
          ),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                RubElHizbBadge(label: toArabicDigits(it.juz), size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الجزء ${toArabicDigits(it.juz)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'يبدأ من ${it.surah.name} — آية ${toArabicDigits(it.ayahNumber)}',
                        style: TextStyle(fontSize: 12.5, color: context.textMuted),
                      ),
                    ],
                  ),
                ),
                Text(
                  'ص ${it.page}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: context.accentColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookmarksList(AppState state) {
    if (state.bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_border_rounded, size: 54, color: context.textMuted),
              const SizedBox(height: 12),
              Text(
                'لا توجد علامات مرجعية بعد',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.textMain,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'اضغط على أي آية أثناء القراءة لحفظها هنا والرجوع إليها بسهولة.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: context.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: state.bookmarks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final bm = state.bookmarks[i];
        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SurahReaderScreen(
                surahNumber: bm.surahNumber,
                initialAyah: bm.ayahNumber,
              ),
            ),
          ),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.bookmark_rounded, color: AppColors.gold, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${bm.surahName} — آية ${toArabicDigits(bm.ayahNumber)}',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bm.ayahSnippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 17,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => state.toggleBookmark(bm),
                  icon: Icon(Icons.delete_outline_rounded, color: context.textMuted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SurahTile extends StatelessWidget {
  final Surah surah;
  const _SurahTile({required this.surah});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SurahReaderScreen(surahNumber: surah.number),
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            RubElHizbBadge(label: toArabicDigits(surah.number), size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.name,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${surah.revelationLabel} • ${surah.ayahs.length} آية • ص ${surah.firstPage}',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              surah.englishName,
              style: TextStyle(
                fontSize: 11.5,
                color: context.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
