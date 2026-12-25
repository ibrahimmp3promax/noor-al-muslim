import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'calendar_screen.dart';
import 'khatmah_screen.dart';
import 'names_screen.dart';
import 'prayer_screen.dart';
import 'prophetic_hadiths_screen.dart';
import 'prophets_screen.dart';
import 'settings_screen.dart';
import 'tasbih_screen.dart';
import 'zakat_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = <({
      String title,
      String subtitle,
      IconData icon,
      Color color,
      Widget page,
    })>[
      (
        title: 'قصص الأنبياء عليهم السلام',
        subtitle: '25 قصة موثوقة من القرآن مع العِبر والدروس',
        icon: Icons.history_edu_rounded,
        color: const Color(0xFF8B5E2B),
        page: const ProphetsScreen(),
      ),
      (
        title: 'أحاديث رسول الله ﷺ',
        subtitle: 'رياض الصالحين (1,896) والأربعون النووية والقدسية',
        icon: Icons.library_books_rounded,
        color: const Color(0xFF2F5D50),
        page: const PropheticHadithsScreen(),
      ),
      (
        title: 'المسبحة الإلكترونية',
        subtitle: 'عداد أذكار تفاعلي مع إحصائيات يومية',
        icon: Icons.touch_app_rounded,
        color: const Color(0xFFB5892E),
        page: const TasbihScreen(),
      ),
      (
        title: 'بوصلة القبلة',
        subtitle: 'تحديد دقيق لاتجاه الكعبة المشرفة',
        icon: Icons.explore_rounded,
        color: const Color(0xFF0F6B46),
        page: const PrayerScreen(initialTab: 1),
      ),
      (
        title: 'ختمة القرآن الكريم',
        subtitle: 'تخطيط ومتابعة ختم المصحف الشريف',
        icon: Icons.track_changes_rounded,
        color: const Color(0xFF6B4E71),
        page: const KhatmahScreen(),
      ),
      (
        title: 'أسماء الله الحسنى',
        subtitle: 'الـ 99 اسماً كاملة مع معانيها',
        icon: Icons.stars_rounded,
        color: const Color(0xFF9C6B21),
        page: const NamesScreen(),
      ),
      (
        title: 'التقويم الهجري والمناسبات',
        subtitle: 'عرض الشهر ومحول التاريخ والعد التنازلي',
        icon: Icons.calendar_month_rounded,
        color: const Color(0xFF3E606F),
        page: const CalendarScreen(),
      ),
      (
        title: 'حاسبة الزكاة',
        subtitle: 'زكاة المال والذهب والفضة والتجارة',
        icon: Icons.calculate_rounded,
        color: const Color(0xFF7D5A2A),
        page: const ZakatScreen(),
      ),
      (
        title: 'الإعدادات والتخصيص',
        subtitle: 'المدينة، طريقة الحساب، المظهر، وعن المطوّر',
        icon: Icons.settings_rounded,
        color: const Color(0xFF455A64),
        page: const SettingsScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('الأدوات الإسلامية والمزيد')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          EmeraldHeroCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.goldLight.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Icon(
                    Icons.mosque_rounded,
                    color: AppColors.goldLight,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تطبيق نور المسلم الشامل',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'كل أدوات المسلم اليومية في مكان واحد بدون إعلانات',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          for (final t in tools)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.borderColor),
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: t.color.withValues(alpha: context.isDark ? 0.28 : 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    t.icon,
                    color: context.isDark ? AppColors.goldLight : t.color,
                    size: 24,
                  ),
                ),
                title: Text(
                  t.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  t.subtitle,
                  style: TextStyle(fontSize: 12.5, color: context.textMuted),
                ),
                trailing: Icon(
                  Icons.chevron_left_rounded,
                  color: context.textMuted,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => t.page),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
