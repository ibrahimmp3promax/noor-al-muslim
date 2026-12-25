import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:provider/provider.dart';
import '../data/cities_data.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);

  // Date converter state
  DateTime _selectedGreg = DateTime.now();
  int _convHYear = 1448;
  int _convHMonth = 1;
  int _convHDay = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final h = HijriCalendar.fromDate(DateTime.now());
    _convHYear = h.hYear;
    _convHMonth = h.hMonth;
    _convHDay = h.hDay;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقويم الهجري والمناسبات'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.accentColor,
          unselectedLabelColor: context.textMuted,
          indicatorColor: context.accentColor,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'الشهر'),
            Tab(text: 'المناسبات'),
            Tab(text: 'تحويل التاريخ'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMonthTab(context, state),
          _buildEventsTab(context, state),
          _buildConverterTab(context, state),
        ],
      ),
    );
  }

  Widget _buildMonthTab(BuildContext context, AppState state) {
    final now = DateTime.now();
    final todayH = state.getHijriDate(now);
    final firstDay = _visibleMonth;
    final daysInMonth = DateTime(firstDay.year, firstDay.month + 1, 0).day;
    final startOffset = firstDay.weekday % 7; // Sunday=0 .. Saturday=6
    final firstHijri = state.getHijriDate(firstDay);
    final lastHijri = state.getHijriDate(DateTime(firstDay.year, firstDay.month, daysInMonth));

    final hijriRange = firstHijri.hMonth == lastHijri.hMonth
        ? '${kHijriMonthsAr[firstHijri.hMonth - 1]} ${firstHijri.hYear} هـ'
        : '${kHijriMonthsAr[firstHijri.hMonth - 1]} - ${kHijriMonthsAr[lastHijri.hMonth - 1]} ${lastHijri.hYear} هـ';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        EmeraldHeroCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('اليوم', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text(
                    '${todayH.hDay} ${kHijriMonthsAr[todayH.hMonth - 1]} ${todayH.hYear} هـ',
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${kWeekdaysAr[now.weekday - 1]} ${now.day} ${kGregorianMonthsAr[now.month - 1]} ${now.year} م',
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'تعديل: ${state.hijriOffset >= 0 ? '+${state.hijriOffset}' : state.hijriOffset} يوم',
                  style: const TextStyle(color: Colors.white, fontSize: 11.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Month Header Controls
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.borderColor),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _visibleMonth =
                    DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1)),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${kGregorianMonthsAr[firstDay.month - 1]} ${firstDay.year}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      hijriRange,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _visibleMonth =
                    DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1)),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Calendar Grid
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  for (final d in const ['أحد', 'إثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت'])
                    Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: d == 'جمع'
                                ? context.accentColor
                                : context.textMuted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 4,
                  childAspectRatio: 0.85,
                ),
                itemCount: startOffset + daysInMonth,
                itemBuilder: (_, idx) {
                  if (idx < startOffset) return const SizedBox.shrink();
                  final day = idx - startOffset + 1;
                  final dt = DateTime(firstDay.year, firstDay.month, day);
                  final h = state.getHijriDate(dt);
                  final isToday = dt.year == now.year &&
                      dt.month == now.month &&
                      dt.day == now.day;
                  final isFriday = dt.weekday == DateTime.friday;
                  return Container(
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppColors.emerald
                          : (isFriday
                              ? context.cardAltBg
                              : Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                      border: isToday
                          ? Border.all(color: AppColors.gold, width: 1.5)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isToday ? Colors.white : context.textMain,
                          ),
                        ),
                        Text(
                          '${h.hDay}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isToday
                                ? AppColors.goldLight
                                : context.accentColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'الرقم الكبير يمثل اليوم الميلادي، والرقم الصغير تحته يمثل اليوم الهجري.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: context.textMuted),
        ),
      ],
    );
  }

  Widget _buildEventsTab(BuildContext context, AppState state) {
    final now = DateTime.now();
    final todayH = state.getHijriDate(now);
    final items = <({IslamicEventItem ev, int daysLeft, DateTime gDate, int hYear})>[];

    for (final ev in kIslamicEvents) {
      var year = todayH.hYear;
      DateTime g;
      try {
        g = HijriCalendar().hijriToGregorian(year, ev.hijriMonth, ev.hijriDay);
        g = g.subtract(Duration(days: state.hijriOffset));
        if (g.isBefore(DateTime(now.year, now.month, now.day))) {
          year++;
          g = HijriCalendar()
              .hijriToGregorian(year, ev.hijriMonth, ev.hijriDay)
              .subtract(Duration(days: state.hijriOffset));
        }
        final diff = g.difference(DateTime(now.year, now.month, now.day)).inDays;
        items.add((ev: ev, daysLeft: diff, gDate: g, hYear: year));
      } catch (_) {}
    }
    items.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final it = items[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: i == 0 ? AppColors.gold : context.borderColor,
              width: i == 0 ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      it.ev.title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${it.ev.hijriDay} ${kHijriMonthsAr[it.ev.hijriMonth - 1]} ${it.hYear} هـ • ${it.gDate.day} ${kGregorianMonthsAr[it.gDate.month - 1]} ${it.gDate.year}',
                      style: TextStyle(fontSize: 12.5, color: context.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      it.ev.subtitle,
                      style: TextStyle(fontSize: 11.5, color: context.accentColor),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: i == 0 ? AppColors.emerald : context.cardAltBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      it.daysLeft == 0 ? 'اليوم' : '${it.daysLeft}',
                      style: TextStyle(
                        fontSize: it.daysLeft == 0 ? 14 : 18,
                        fontWeight: FontWeight.w800,
                        color: i == 0 ? AppColors.goldLight : context.accentColor,
                      ),
                    ),
                    if (it.daysLeft > 0)
                      Text(
                        'يوم',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: i == 0 ? Colors.white70 : context.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConverterTab(BuildContext context, AppState state) {
    final gToH = state.getHijriDate(_selectedGreg);
    DateTime? hToG;
    try {
      hToG = HijriCalendar().hijriToGregorian(_convHYear, _convHMonth, _convHDay);
    } catch (_) {}

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Greg -> Hijri
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'من ميلادي إلى هجري',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedGreg,
                    firstDate: DateTime(1950),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _selectedGreg = picked);
                },
                icon: const Icon(Icons.date_range_rounded),
                label: Text(
                  '${_selectedGreg.day} ${kGregorianMonthsAr[_selectedGreg.month - 1]} ${_selectedGreg.year} م',
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.cardAltBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${kWeekdaysAr[_selectedGreg.weekday - 1]}، ${gToH.hDay} ${kHijriMonthsAr[gToH.hMonth - 1]} ${gToH.hYear} هـ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Hijri -> Greg
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'من هجري إلى ميلادي',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _convHDay,
                      decoration: const InputDecoration(labelText: 'اليوم'),
                      items: [
                        for (var d = 1; d <= 30; d++)
                          DropdownMenuItem(value: d, child: Text('$d')),
                      ],
                      onChanged: (v) => setState(() => _convHDay = v ?? 1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      value: _convHMonth,
                      decoration: const InputDecoration(labelText: 'الشهر'),
                      items: [
                        for (var m = 1; m <= 12; m++)
                          DropdownMenuItem(
                              value: m, child: Text(kHijriMonthsAr[m - 1])),
                      ],
                      onChanged: (v) => setState(() => _convHMonth = v ?? 1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _convHYear,
                      decoration: const InputDecoration(labelText: 'السنة'),
                      items: [
                        for (var y = 1400; y <= 1480; y++)
                          DropdownMenuItem(value: y, child: Text('$y')),
                      ],
                      onChanged: (v) => setState(() => _convHYear = v ?? 1448),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.cardAltBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  hToG == null
                      ? 'تاريخ غير صالح'
                      : '${kWeekdaysAr[hToG.weekday - 1]}، ${hToG.day} ${kGregorianMonthsAr[hToG.month - 1]} ${hToG.year} م',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
