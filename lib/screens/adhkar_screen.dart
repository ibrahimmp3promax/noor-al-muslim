import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/islamic_repository.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'adhkar_detail_screen.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  List<DhikrCategory> _categories = [];
  bool _loading = true;
  String _query = '';
  bool _onlyFavs = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await IslamicRepository.instance.getAdhkar();
    if (mounted) {
      setState(() {
        _categories = data;
        _loading = false;
      });
    }
  }

  IconData _pickIcon(String cat) {
    if (cat.contains('الصباح') || cat.contains('المساء')) return Icons.wb_sunny_outlined;
    if (cat.contains('النوم') || cat.contains('الاستيقاظ')) return Icons.bedtime_outlined;
    if (cat.contains('المسجد')) return Icons.mosque_outlined;
    if (cat.contains('الصلاة') || cat.contains('الركوع') || cat.contains('السجود')) return Icons.accessibility_new_rounded;
    if (cat.contains('الوضوء') || cat.contains('الخلاء')) return Icons.water_drop_outlined;
    if (cat.contains('الطعام') || cat.contains('الأكل')) return Icons.restaurant_outlined;
    if (cat.contains('السفر') || cat.contains('الركوب')) return Icons.flight_takeoff_rounded;
    if (cat.contains('الهم') || cat.contains('الكرب') || cat.contains('الحزن')) return Icons.healing_outlined;
    return Icons.auto_awesome_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final normQ = QuranRepository.normalizeArabic(_query);

    final filtered = _categories.where((c) {
      if (_onlyFavs && !state.favoriteAdhkarIds.contains(c.id)) return false;
      if (normQ.isEmpty) return true;
      return QuranRepository.normalizeArabic(c.category).contains(normQ);
    }).toList();

    // Quick featured cards at top when not searching
    final featured = _categories.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأذكار والأدعية (حصن المسلم)'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _onlyFavs = !_onlyFavs),
            icon: Icon(
              _onlyFavs ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _onlyFavs ? AppColors.danger : null,
            ),
            tooltip: 'المفضلة',
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.accentColor))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'ابحث في 132 باباً من حصن المسلم...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),

                if (normQ.isEmpty && !_onlyFavs && featured.isNotEmpty) ...[
                  const Text(
                    'الأذكار اليومية الأساسية',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.0,
                    children: [
                      for (final cat in featured)
                        InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdhkarDetailScreen(category: cat),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.emerald, AppColors.emeraldDark],
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(_pickIcon(cat.category),
                                    color: AppColors.goldLight, size: 20),
                                const SizedBox(height: 6),
                                Text(
                                  cat.category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${cat.items.length} ذِكر',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'جميع الأبواب (${filtered.length})',
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                ],

                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        _onlyFavs
                            ? 'لم تقم بإضافة أي أذكار إلى المفضلة بعد'
                            : 'لا توجد نتائج مطابقة',
                        style: TextStyle(color: context.textMuted),
                      ),
                    ),
                  )
                else
                  for (final cat in filtered)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.cardAltBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(_pickIcon(cat.category),
                              color: context.accentColor, size: 20),
                        ),
                        title: Text(
                          cat.category,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${cat.items.length} ذِكر',
                          style: TextStyle(fontSize: 12, color: context.textMuted),
                        ),
                        trailing: IconButton(
                          onPressed: () => state.toggleFavoriteAdhkar(cat.id),
                          icon: Icon(
                            state.favoriteAdhkarIds.contains(cat.id)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: state.favoriteAdhkarIds.contains(cat.id)
                                ? AppColors.danger
                                : context.textMuted,
                            size: 21,
                          ),
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AdhkarDetailScreen(category: cat),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}
