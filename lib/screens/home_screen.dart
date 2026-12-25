import 'dart:async';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/cities_data.dart';
import '../data/islamic_repository.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/islamic_patterns.dart';
import 'calendar_screen.dart';
import 'khatmah_screen.dart';
import 'names_screen.dart';
import 'prayer_screen.dart';
import 'prophetic_hadiths_screen.dart';
import 'settings_screen.dart';
import 'surah_reader_screen.dart';
import 'tasbih_screen.dart';
import 'zakat_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onSelectTab;
  const HomeScreen({super.key, required this.onSelectTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  SearchAyahHit? _dailyAyah;

  @override
  void initState() {
    super.initState();
    _loadDailyAyah();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadDailyAyah() async {
    final hit = await QuranRepository.instance.getDailyAyah(DateTime.now());
    if (mounted) setState(() => _dailyAyah = hit);
  }

  ({String name, DateTime time, Prayer prayer}) _nextPrayerInfo(AppState state) {
    final today = state.getPrayerTimes(_now);
    final list = <({Prayer p, String name, DateTime time})>[
      (p: Prayer.fajr, name: 'الفجر', time: today.fajr),
      (p: Prayer.dhuhr, name: 'الظهر', time: today.dhuhr),
      (p: Prayer.asr, name: 'العصر', time: today.asr),
      (p: Prayer.maghrib, name: 'المغرب', time: today.maghrib),
      (p: Prayer.isha, name: 'العشاء', time: today.isha),
    ];
    for (final item in list) {
      if (item.time.isAfter(_now)) {
        return (name: item.name, time: item.time, prayer: item.p);
      }
    }
    final tomorrow = state.getPrayerTimes(_now.add(const Duration(days: 1)));
    return (name: 'الفجر', time: tomorrow.fajr, prayer: Prayer.fajr);
  }

  String _formatCountdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pt = state.getPrayerTimes(_now);
    final next = _nextPrayerInfo(state);
    final countdown = next.time.difference(_now);
    final hijri = state.getHijriDate(_now);
    final weekday = kWeekdaysAr[_now.weekday - 1];
    final gregStr =
        '${_now.day} ${kGregorianMonthsAr[_now.month - 1]} ${_now.year}';
    final hijriStr =
        '${hijri.hDay} ${kHijriMonthsAr[hijri.hMonth - 1]} ${hijri.hYear} هـ';
    final dailyDhikr = IslamicRepository.instance.getDailyDhikr(_now);
    final timeFmt = DateFormat('HH:mm');
    final completedToday = state.todayPrayersCompletedCount();
    final streak = state.prayerStreakDays();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadDailyAyah,
        color: context.accentColor,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Top Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'السَّلامُ عَلَيْكُم',
                        style: TextStyle(
                          fontSize: 13,
                          color: context.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'نور المسلم',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$weekday • $hijriStr',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: context.accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {
                    final nextMode =
                        context.isDark ? ThemeMode.light : ThemeMode.dark;
                    state.setThemeMode(nextMode);
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: context.cardBg,
                    side: BorderSide(color: context.borderColor),
                  ),
                  icon: Icon(
                    context.isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    color: context.accentColor,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: context.cardBg,
                    side: BorderSide(color: context.borderColor),
                  ),
                  icon: Icon(
                    Icons.settings_outlined,
                    color: context.textMain,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Hero Prayer Card
            EmeraldHeroCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GoldPill(
                        text: '${state.city.nameAr}، ${state.city.countryAr}',
                        icon: Icons.location_on_rounded,
                      ),
                      const Spacer(),
                      Text(
                        gregStr,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الصلاة القادمة',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  next.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  timeFmt.format(next.time),
                                  style: const TextStyle(
                                    color: AppColors.goldLight,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.goldLight.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'المتبقي',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatCountdown(countdown),
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(color: Colors.white12, height: 1),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _HeroPrayerMini('الفجر', timeFmt.format(pt.fajr), next.prayer == Prayer.fajr),
                      _HeroPrayerMini('الشروق', timeFmt.format(pt.sunrise), false),
                      _HeroPrayerMini('الظهر', timeFmt.format(pt.dhuhr), next.prayer == Prayer.dhuhr),
                      _HeroPrayerMini('العصر', timeFmt.format(pt.asr), next.prayer == Prayer.asr),
                      _HeroPrayerMini('المغرب', timeFmt.format(pt.maghrib), next.prayer == Prayer.maghrib),
                      _HeroPrayerMini('العشاء', timeFmt.format(pt.isha), next.prayer == Prayer.isha),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Continue Reading Card
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SurahReaderScreen(
                    surahNumber: state.lastSurah,
                    initialAyah: state.lastAyah,
                  ),
                ),
              ),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.emerald, AppColors.emeraldDark],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: AppColors.goldLight,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'متابعة القراءة',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${state.lastSurahName} • آية ${toArabicDigits(state.lastAyah)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: context.cardAltBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'ص ${state.lastPage}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Quick Access Grid
            const SectionHeader(
              title: 'الوصول السريع',
              icon: Icons.apps_rounded,
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.90,
              children: [
                _QuickTile(
                  icon: Icons.explore_rounded,
                  label: 'القبلة',
                  color: const Color(0xFF0F6B46),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrayerScreen(initialTab: 1),
                    ),
                  ),
                ),
                _QuickTile(
                  icon: Icons.touch_app_rounded,
                  label: 'المسبحة',
                  color: const Color(0xFFB5892E),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TasbihScreen()),
                  ),
                ),
                _QuickTile(
                  icon: Icons.auto_awesome_rounded,
                  label: 'الأذكار',
                  color: const Color(0xFF1E5B70),
                  onTap: () => widget.onSelectTab(3),
                ),
                _QuickTile(
                  icon: Icons.track_changes_rounded,
                  label: 'الختمة',
                  color: const Color(0xFF6B4E71),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const KhatmahScreen()),
                  ),
                ),
                _QuickTile(
                  icon: Icons.stars_rounded,
                  label: 'الأسماء',
                  color: const Color(0xFF9C6B21),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NamesScreen()),
                  ),
                ),
                _QuickTile(
                  icon: Icons.library_books_rounded,
                  label: 'الأحاديث',
                  color: const Color(0xFF2F5D50),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PropheticHadithsScreen()),
                  ),
                ),
                _QuickTile(
                  icon: Icons.calendar_month_rounded,
                  label: 'التقويم',
                  color: const Color(0xFF3E606F),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CalendarScreen()),
                  ),
                ),
                _QuickTile(
                  icon: Icons.calculate_rounded,
                  label: 'الزكاة',
                  color: const Color(0xFF7D5A2A),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ZakatScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Daily Prayer Tracker
            SectionHeader(
              title: 'صلواتي اليوم ($completedToday/5)',
              icon: Icons.check_circle_outline_rounded,
              actionLabel: streak > 0 ? 'سلسلة $streak يوم' : null,
              onAction: streak > 0 ? () {} : null,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final entry in const [
                    ('fajr', 'الفجر'),
                    ('dhuhr', 'الظهر'),
                    ('asr', 'العصر'),
                    ('maghrib', 'المغرب'),
                    ('isha', 'العشاء'),
                  ])
                    _PrayerCheckChip(
                      label: entry.$2,
                      done: state.isPrayerCompleted(entry.$1),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        state.togglePrayerCompleted(entry.$1);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Daily Ayah Card
            if (_dailyAyah != null) ...[
              const SectionHeader(
                title: 'آية اليوم',
                icon: Icons.menu_book_outlined,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.isDark
                      ? AppColors.darkSurface
                      : AppColors.mushafLightBg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '﴿ ${_dailyAyah!.ayah.text} ﴾',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 23,
                        height: 1.9,
                        color: context.textMain,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const IslamicDivider(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${_dailyAyah!.surah.name} — آية ${toArabicDigits(_dailyAyah!.ayah.numberInSurah)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: context.accentColor,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            final txt =
                                '﴿${_dailyAyah!.ayah.text}﴾\n[${_dailyAyah!.surah.name} : ${_dailyAyah!.ayah.numberInSurah}]';
                            Clipboard.setData(ClipboardData(text: txt));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم نسخ الآية الكريمة')),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 19),
                          tooltip: 'نسخ',
                        ),
                        IconButton(
                          onPressed: () {
                            final txt =
                                '﴿${_dailyAyah!.ayah.text}﴾\n[${_dailyAyah!.surah.name} : ${_dailyAyah!.ayah.numberInSurah}]\n— تطبيق نور المسلم';
                            SharePlus.instance.share(ShareParams(text: txt));
                          },
                          icon: const Icon(Icons.share_rounded, size: 19),
                          tooltip: 'مشاركة',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Daily Dhikr Card
            const SectionHeader(
              title: 'ذِكر اليوم',
              icon: Icons.favorite_border_rounded,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    dailyDhikr['text']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.8,
                      color: context.accentColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dailyDhikr['virtue']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.textMuted,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPrayerMini extends StatelessWidget {
  final String name;
  final String time;
  final bool active;
  const _HeroPrayerMini(this.name, this.time, this.active);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? AppColors.gold.withValues(alpha: 0.24)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: active
            ? Border.all(color: AppColors.goldLight.withValues(alpha: 0.6))
            : null,
      ),
      child: Column(
        children: [
          Text(
            name,
            style: TextStyle(
              color: active ? AppColors.goldLight : Colors.white70,
              fontSize: 10.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            time,
            style: TextStyle(
              color: active ? Colors.white : Colors.white.withValues(alpha: 0.9),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: context.isDark ? 0.25 : 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: context.isDark ? AppColors.goldLight : color,
                size: 22,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerCheckChip extends StatelessWidget {
  final String label;
  final bool done;
  final VoidCallback onTap;

  const _PrayerCheckChip({
    required this.label,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.emerald
                  : context.cardAltBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: done ? AppColors.gold : context.borderColor,
                width: done ? 1.8 : 1,
              ),
            ),
            child: Icon(
              done ? Icons.check_rounded : Icons.circle_outlined,
              color: done ? AppColors.goldLight : context.textMuted,
              size: 22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: done ? FontWeight.w700 : FontWeight.w500,
              color: done ? context.accentColor : context.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
