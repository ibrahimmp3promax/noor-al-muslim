import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../data/islamic_repository.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/islamic_patterns.dart';

class PropheticHadithsScreen extends StatefulWidget {
  final int initialTab;
  const PropheticHadithsScreen({super.key, this.initialTab = 0});

  @override
  State<PropheticHadithsScreen> createState() => _PropheticHadithsScreenState();
}

class _PropheticHadithsScreenState extends State<PropheticHadithsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<HadithChapter> _chapters = [];
  List<RiyadHadith> _riyadHadiths = [];
  List<HadithItem> _nawawi = [];
  List<HadithItem> _qudsi = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _load();
  }

  Future<void> _load() async {
    final repo = IslamicRepository.instance;
    final riyad = await repo.getRiyadData();
    final nawawi = await repo.getNawawiHadiths();
    final qudsi = await repo.getQudsiHadiths();
    if (mounted) {
      setState(() {
        _chapters = riyad.chapters;
        _riyadHadiths = riyad.hadiths;
        _nawawi = nawawi;
        _qudsi = qudsi;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openHadithSheet(String title, String body) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: context.accentColor,
              ),
            ),
            const SizedBox(height: 12),
            const IslamicDivider(),
            const SizedBox(height: 14),
            Text(
              body,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 22,
                height: 2.0,
                color: context.textMain,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: body));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ الحديث الشريف')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('نسخ'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(text: '$title\n\n$body\n\n— تطبيق نور المسلم'),
                  ),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.emerald),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('مشاركة'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('أحاديث رسول الله ﷺ'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.accentColor,
          unselectedLabelColor: context.textMuted,
          indicatorColor: context.accentColor,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
          tabs: const [
            Tab(text: 'رياض الصالحين'),
            Tab(text: 'الأربعون النووية'),
            Tab(text: 'الأحاديث القدسية'),
          ],
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.accentColor))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'ابحث في الأحاديث النبوية أو الأبواب...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildRiyadTab(context),
                      _buildSimpleHadithTab(
                        context,
                        _nawawi,
                        'الأربعون النووية',
                      ),
                      _buildSimpleHadithTab(
                        context,
                        _qudsi,
                        'الأحاديث القدسية',
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRiyadTab(BuildContext context) {
    final normQ = QuranRepository.normalizeArabic(_searchQuery);
    if (normQ.length >= 2) {
      final matches = _riyadHadiths
          .where((h) => QuranRepository.normalizeArabic(h.text).contains(normQ))
          .take(60)
          .toList();
      if (matches.isEmpty) {
        return Center(
          child: Text(
            'لا توجد أحاديث مطابقة',
            style: TextStyle(color: context.textMuted),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        itemCount: matches.length,
        itemBuilder: (_, i) {
          final h = matches[i];
          return _HadithPreviewCard(
            badge: toArabicDigits(h.id),
            label: 'حديث ${toArabicDigits(h.id)} — رياض الصالحين',
            text: h.text,
            onTap: () => _openHadithSheet(
              'حديث ${toArabicDigits(h.id)} — رياض الصالحين',
              h.text,
            ),
          );
        },
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      children: [
        const EmeraldHeroCard(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.menu_book_rounded, color: AppColors.goldLight, size: 32),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'كتاب رياض الصالحين (1,896 حديثاً)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'للإمام النووي — 20 كتاباً وباباً بدون إنترنت',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final ch in _chapters) ...[
          _ChapterTile(
            chapter: ch,
            count: _riyadHadiths.where((h) => h.chapterId == ch.id).length,
            onTap: () {
              final items = _riyadHadiths
                  .where((h) => h.chapterId == ch.id)
                  .toList();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _RiyadChapterScreen(
                    chapter: ch,
                    hadiths: items,
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildSimpleHadithTab(
    BuildContext context,
    List<HadithItem> list,
    String sourceLabel,
  ) {
    final normQ = QuranRepository.normalizeArabic(_searchQuery);
    final filtered = normQ.isEmpty
        ? list
        : list
            .where((h) => QuranRepository.normalizeArabic(h.arabic).contains(normQ))
            .toList();
    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'لا توجد نتائج مطابقة',
          style: TextStyle(color: context.textMuted),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      itemCount: filtered.length,
      itemBuilder: (_, i) {
        final h = filtered[i];
        return _HadithPreviewCard(
          badge: toArabicDigits(h.id),
          label: 'الحديث ${toArabicDigits(h.id)} — $sourceLabel',
          text: h.arabic,
          onTap: () => _openHadithSheet(
            'الحديث ${toArabicDigits(h.id)} — $sourceLabel',
            h.arabic,
          ),
        );
      },
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final HadithChapter chapter;
  final int count;
  final VoidCallback onTap;

  const _ChapterTile({
    required this.chapter,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: context.cardAltBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.auto_stories_outlined,
              color: context.accentColor, size: 20),
        ),
        title: Text(
          chapter.title,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '$count حديث',
          style: TextStyle(fontSize: 12, color: context.textMuted),
        ),
        trailing: Icon(Icons.chevron_left_rounded, color: context.textMuted),
        onTap: onTap,
      ),
    );
  }
}

class _HadithPreviewCard extends StatelessWidget {
  final String badge;
  final String label;
  final String text;
  final VoidCallback onTap;

  const _HadithPreviewCard({
    required this.badge,
    required this.label,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RubElHizbBadge(label: badge, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: context.accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 17.5,
                        height: 1.65,
                        color: context.textMain,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RiyadChapterScreen extends StatefulWidget {
  final HadithChapter chapter;
  final List<RiyadHadith> hadiths;

  const _RiyadChapterScreen({
    required this.chapter,
    required this.hadiths,
  });

  @override
  State<_RiyadChapterScreen> createState() => _RiyadChapterScreenState();
}

class _RiyadChapterScreenState extends State<_RiyadChapterScreen> {
  String _query = '';

  void _open(RiyadHadith h) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${widget.chapter.title} — حديث ${toArabicDigits(h.id)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: context.accentColor,
              ),
            ),
            const SizedBox(height: 12),
            const IslamicDivider(),
            const SizedBox(height: 14),
            Text(
              h.text,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 22,
                height: 2.0,
                color: context.textMain,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: h.text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ الحديث الشريف')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('نسخ'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text:
                          '${widget.chapter.title} (حديث ${h.id}):\n\n${h.text}\n\n— تطبيق نور المسلم',
                    ),
                  ),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.emerald),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('مشاركة'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final normQ = QuranRepository.normalizeArabic(_query);
    final filtered = normQ.isEmpty
        ? widget.hadiths
        : widget.hadiths
            .where((h) => QuranRepository.normalizeArabic(h.text).contains(normQ))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.chapter.title,
          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'ابحث في أحاديث هذا الباب (${widget.hadiths.length})...',
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final h = filtered[i];
                return _HadithPreviewCard(
                  badge: toArabicDigits(h.id),
                  label: 'حديث ${toArabicDigits(h.id)}',
                  text: h.text,
                  onTap: () => _open(h),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
