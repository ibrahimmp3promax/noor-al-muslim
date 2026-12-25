import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../data/islamic_repository.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/islamic_patterns.dart';

class ProphetsScreen extends StatefulWidget {
  const ProphetsScreen({super.key});

  @override
  State<ProphetsScreen> createState() => _ProphetsScreenState();
}

class _ProphetsScreenState extends State<ProphetsScreen> {
  List<ProphetStory> _stories = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await IslamicRepository.instance.getProphetsStories();
    if (mounted) {
      setState(() {
        _stories = data;
        _loading = false;
      });
    }
  }

  void _openStory(ProphetStory story) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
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
            Center(
              child: RubElHizbBadge(label: toArabicDigits(story.id), size: 48),
            ),
            const SizedBox(height: 10),
            Text(
              story.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: context.accentColor,
              ),
            ),
            Text(
              story.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(icon: Icons.place_outlined, label: story.place),
                _InfoChip(
                  icon: Icons.menu_book_outlined,
                  label: 'السور: ${story.surahs}',
                ),
              ],
            ),
            const SizedBox(height: 16),
            const IslamicDivider(),
            const SizedBox(height: 14),
            Text(
              'ملخص القصة',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: context.accentColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cardAltBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                story.summary,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  height: 1.95,
                  color: context.textMain,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'العِبر والدروس المستفادة',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: context.accentColor,
              ),
            ),
            const SizedBox(height: 8),
            for (final lesson in story.lessons)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: context.isDark
                      ? AppColors.darkCardAlt
                      : AppColors.emeraldSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: context.accentColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: AppColors.goldDark,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lesson,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: context.textMain,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    final txt = _shareText(story);
                    Clipboard.setData(ClipboardData(text: txt));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ القصة')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('نسخ'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () =>
                      SharePlus.instance.share(ShareParams(text: _shareText(story))),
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

  String _shareText(ProphetStory s) {
    final lessons = s.lessons.map((l) => '• $l').join('\n');
    return '${s.name} — ${s.title}\n\n${s.summary}\n\nالعِبر والدروس:\n$lessons\n\nالسور: ${s.surahs}\n— تطبيق نور المسلم';
  }

  @override
  Widget build(BuildContext context) {
    final normQ = QuranRepository.normalizeArabic(_query);
    final filtered = normQ.isEmpty
        ? _stories
        : _stories.where((s) {
            return QuranRepository.normalizeArabic(s.name).contains(normQ) ||
                QuranRepository.normalizeArabic(s.title).contains(normQ) ||
                QuranRepository.normalizeArabic(s.summary).contains(normQ) ||
                QuranRepository.normalizeArabic(s.surahs).contains(normQ);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('قصص الأنبياء عليهم السلام')),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.accentColor))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                const EmeraldHeroCard(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    children: [
                      GoldPill(
                        text: '25 نبياً ورسولاً بالترتيب',
                        icon: Icons.history_edu_rounded,
                      ),
                      SizedBox(height: 10),
                      Text(
                        '﴿لَقَدْ كَانَ فِي قَصَصِهِمْ عِبْرَةٌ لِّأُولِي الْأَلْبَابِ﴾',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'ملخصات موثوقة مستمدة من القرآن الكريم مع العِبر والدروس',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'ابحث باسم النبي أو السورة أو القصة...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(36),
                    child: Center(
                      child: Text(
                        'لا توجد نتائج مطابقة',
                        style: TextStyle(color: context.textMuted),
                      ),
                    ),
                  )
                else
                  for (final s in filtered)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _openStory(s),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              RubElHizbBadge(
                                label: toArabicDigits(s.id),
                                size: 42,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.name,
                                      style: const TextStyle(
                                        fontFamily: 'Amiri',
                                        fontSize: 21,
                                        fontWeight: FontWeight.w700,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      s.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: context.accentColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'السور: ${s.surahs}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: context.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_left_rounded,
                                color: context.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.cardAltBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.accentColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: context.textMain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
