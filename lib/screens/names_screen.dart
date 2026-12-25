import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/islamic_repository.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/islamic_patterns.dart';

class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key});

  @override
  State<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends State<NamesScreen> {
  List<NameOfAllah> _names = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await IslamicRepository.instance.getNamesOfAllah();
    if (mounted) {
      setState(() {
        _names = data;
        _loading = false;
      });
    }
  }

  void _showDetail(NameOfAllah n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RubElHizbBadge(label: toArabicDigits(n.id), size: 46),
              const SizedBox(height: 12),
              Text(
                n.name,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  color: context.accentColor,
                ),
              ),
              const SizedBox(height: 10),
              const IslamicDivider(),
              const SizedBox(height: 10),
              Text(
                n.meaning,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.8,
                  color: context.textMain,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: '${n.name}\n${n.meaning}'));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ الاسم ومعناه')),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('نسخ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final normQ = QuranRepository.normalizeArabic(_query);
    final filtered = normQ.isEmpty
        ? _names
        : _names.where((n) {
            return QuranRepository.normalizeArabic(n.name).contains(normQ) ||
                QuranRepository.normalizeArabic(n.meaning).contains(normQ);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('أسماء الله الحسنى')),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.accentColor))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                const EmeraldHeroCard(
                  padding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                  child: Column(
                    children: [
                      Text(
                        'اللَّهُ',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 44,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldLight,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '﴿وَلِلَّهِ الْأَسْمَاءُ الْحُسْنَىٰ فَادْعُوهُ بِهَا﴾',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'ابحث في أسماء الله الحسنى أو معانيها...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.96,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final n = filtered[i];
                    return InkWell(
                      onTap: () => _showDetail(n),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              toArabicDigits(n.id),
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.goldDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                n.name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: context.accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
