import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class KhatmahScreen extends StatelessWidget {
  const KhatmahScreen({super.key});

  static const int totalPages = 604;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final progress = (state.khatmahCurrentPage / totalPages).clamp(0.0, 1.0);
    final pagesPerDay = (totalPages / state.khatmahTargetDays).ceil();
    final remainingPages = (totalPages - state.khatmahCurrentPage).clamp(0, totalPages);
    final daysRemaining = (remainingPages / pagesPerDay).ceil();

    return Scaffold(
      appBar: AppBar(title: const Text('ختمة القرآن الكريم')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          EmeraldHeroCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const GoldPill(
                  text: 'خطة ختم المصحف الشريف',
                  icon: Icons.auto_stories_rounded,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 150,
                  height: 150,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: state.khatmahActive ? progress : 0,
                        strokeWidth: 11,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation(AppColors.goldLight),
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(progress * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${state.khatmahCurrentPage} / $totalPages ص',
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.khatmahActive) ...[
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _HeroStat('الورد اليومي', '$pagesPerDay صفحة'),
                      _HeroStat('المتبقي', '$remainingPages صفحة'),
                      _HeroStat('أيام متبقية', '$daysRemaining يوم'),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (!state.khatmahActive) ...[
            const Text(
              'اختر مدة الختمة المناسبة لك',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (final plan in const [
              (15, 'ختمة سريعة (15 يوماً)', 'جزءان يومياً (~41 صفحة)', Icons.bolt_rounded),
              (30, 'ختمة شهرية (30 يوماً)', 'جزء واحد يومياً (~21 صفحة)', Icons.calendar_today_rounded),
              (60, 'ختمة هادئة (60 يوماً)', 'نصف جزء يومياً (~10 صفحات)', Icons.self_improvement_rounded),
              (90, 'ختمة متأنية (90 يوماً)', 'ربع جزء+ يومياً (~7 صفحات)', Icons.menu_book_rounded),
            ]) ...[
              InkWell(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  state.startKhatmah(plan.$1);
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: context.cardAltBg,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(plan.$4, color: context.accentColor),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plan.$2, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                            Text(plan.$3, style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_left_rounded, color: context.accentColor),
                    ],
                  ),
                ),
              ),
            ],
          ] else ...[
            const Text(
              'تسجيل القراءة اليومية',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                children: [
                  Text(
                    'وصلت إلى الصفحة ${state.khatmahCurrentPage} من $totalPages',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Slider(
                    value: state.khatmahCurrentPage.toDouble(),
                    min: 0,
                    max: totalPages.toDouble(),
                    activeColor: context.accentColor,
                    onChanged: (v) => state.updateKhatmahPage(v.toInt()),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          state.updateKhatmahPage(state.khatmahCurrentPage + 4);
                        },
                        style: FilledButton.styleFrom(backgroundColor: AppColors.emerald),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('ورد صلاة (4 ص)'),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          state.updateKhatmahPage(state.khatmahCurrentPage + 20);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.emeraldDeep,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('جزء كامل (20 ص)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _confirmReset(context, state),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('بدء ختمة جديدة / إعادة تعيين'),
            ),
          ],
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إعادة تعيين الختمة'),
        content: const Text('هل تريد إنهاء خطة الختمة الحالية وبدء خطة جديدة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              state.resetKhatmah();
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('إعادة تعيين'),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  const _HeroStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.goldLight,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
