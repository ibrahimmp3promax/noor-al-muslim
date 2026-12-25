import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../data/islamic_repository.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_patterns.dart';

class HadithsScreen extends StatefulWidget {
  const HadithsScreen({super.key});

  @override
  State<HadithsScreen> createState() => _HadithsScreenState();
}

class _HadithsScreenState extends State<HadithsScreen> {
  List<HadithItem> _hadiths = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await IslamicRepository.instance.getNawawiHadiths();
    if (mounted) {
      setState(() {
        _hadiths = data;
        _loading = false;
      });
    }
  }

  void _openHadith(HadithItem h) {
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
            Center(
              child: RubElHizbBadge(label: toArabicDigits(h.id), size: 46),
            ),
            const SizedBox(height: 8),
            Text(
              'الحديث ${toArabicDigits(h.id)} من الأربعين النووية',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.accentColor,
              ),
            ),
            const SizedBox(height: 14),
            const IslamicDivider(),
            const SizedBox(height: 14),
            Text(
              h.arabic,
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
                    Clipboard.setData(ClipboardData(text: h.arabic));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ الحديث الشريف')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('نسخ'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text:
                            'الحديث ${h.id} (الأربعون النووية):\n\n${h.arabic}\n\n— تطبيق نور المسلم',
                      ),
                    );
                  },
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
        ? _hadiths
        : _hadiths
            .where((h) => QuranRepository.normalizeArabic(h.arabic).contains(normQ))
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('الأربعون النووية')),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.accentColor))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'ابحث في أحاديث الأربعين النووية...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                for (final h in filtered)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _openHadith(h),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RubElHizbBadge(label: toArabicDigits(h.id), size: 38),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'الحديث ${toArabicDigits(h.id)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: context.accentColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    h.arabic,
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
                  ),
              ],
            ),
    );
  }
}
