import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          _SectionCard(
            title: 'المظهر والعرض',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, label: Text('فاتح'), icon: Icon(Icons.light_mode_rounded, size: 17)),
                    ButtonSegment(value: ThemeMode.dark, label: Text('داكن'), icon: Icon(Icons.dark_mode_rounded, size: 17)),
                    ButtonSegment(value: ThemeMode.system, label: Text('تلقائي'), icon: Icon(Icons.brightness_auto_rounded, size: 17)),
                  ],
                  selected: {state.themeMode},
                  onSelectionChanged: (s) => state.setThemeMode(s.first),
                ),
              ),
              ListTile(
                title: const Text('وضع قراءة القرآن الافتراضي'),
                subtitle: Text(state.mushafMode ? 'صفحة المصحف المتصلة' : 'بطاقات الآيات مع الأزرار'),
                trailing: Switch(
                  value: state.mushafMode,
                  onChanged: state.setMushafMode,
                ),
              ),
              ListTile(
                title: Text('حجم خط المصحف (${state.quranFontSize.toInt()})'),
                subtitle: Slider(
                  value: state.quranFontSize,
                  min: 18,
                  max: 40,
                  divisions: 22,
                  onChanged: state.setQuranFontSize,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'مواقيت الصلاة والتقويم',
            children: [
              ListTile(
                title: const Text('طريقة الحساب'),
                subtitle: Text(state.method.labelAr),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _pickMethod(context, state),
              ),
              ListTile(
                title: const Text('المذهب الفقهي (حساب العصر)'),
                subtitle: Text(
                  state.madhab == Madhab.hanafi ? 'الحنفي' : 'الجمهور (المالكي / الشافعي / الحنبلي)',
                ),
                trailing: SegmentedButton<Madhab>(
                  segments: const [
                    ButtonSegment(value: Madhab.shafi, label: Text('جمهور')),
                    ButtonSegment(value: Madhab.hanafi, label: Text('حنفي')),
                  ],
                  selected: {state.madhab},
                  onSelectionChanged: (s) => state.setMadhab(s.first),
                ),
              ),
              ListTile(
                title: const Text('تعديل التاريخ الهجري'),
                subtitle: Text('الإزاحة الحالية: ${state.hijriOffset >= 0 ? '+${state.hijriOffset}' : state.hijriOffset} يوم'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => state.setHijriOffset(state.hijriOffset - 1),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    Text('${state.hijriOffset}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    IconButton(
                      onPressed: () => state.setHijriOffset(state.hijriOffset + 1),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              for (final p in const [
                ('fajr', 'تعديل الفجر'),
                ('dhuhr', 'تعديل الظهر'),
                ('asr', 'تعديل العصر'),
                ('maghrib', 'تعديل المغرب'),
                ('isha', 'تعديل العشاء'),
              ])
                ListTile(
                  dense: true,
                  title: Text(p.$2),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => state.setPrayerAdjustment(
                            p.$1, (state.prayerAdjustments[p.$1] ?? 0) - 1),
                        icon: const Icon(Icons.remove_rounded, size: 19),
                      ),
                      Text(
                        '${(state.prayerAdjustments[p.$1] ?? 0) >= 0 ? '+' : ''}${state.prayerAdjustments[p.$1] ?? 0} د',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        onPressed: () => state.setPrayerAdjustment(
                            p.$1, (state.prayerAdjustments[p.$1] ?? 0) + 1),
                        icon: const Icon(Icons.add_rounded, size: 19),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'الأذان والتنبيهات',
            children: [
              Consumer<QuranAudioService>(
                builder: (context, audio, _) => Column(
                  children: [
                    for (final opt in AdhanSoundOption.values)
                      ListTile(
                        leading: Radio<AdhanSoundOption>(
                          value: opt,
                          groupValue: state.adhanSound,
                          activeColor: context.accentColor,
                          onChanged: (val) async {
                            if (val != null) {
                              await NotificationService.instance.requestPermissions();
                              await state.setAdhanSound(val);
                            }
                          },
                        ),
                        title: Text(
                          opt.labelAr,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          opt.subtitleAr,
                          style: TextStyle(fontSize: 11.5, color: context.textMuted),
                        ),
                        trailing: opt.hasAdhanAudio
                            ? IconButton(
                                onPressed: () => audio.toggleAdhanPreview(opt),
                                icon: Icon(
                                  audio.isPlayingAdhan &&
                                          audio.playingAdhanOption == opt
                                      ? Icons.stop_circle_rounded
                                      : Icons.play_circle_outline_rounded,
                                  color: context.accentColor,
                                  size: 28,
                                ),
                                tooltip: 'سماع الأذان',
                              )
                            : null,
                        onTap: () async {
                          await NotificationService.instance.requestPermissions();
                          await state.setAdhanSound(opt);
                        },
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.notifications_active_outlined, color: context.accentColor),
                title: const Text('تحديث جدولة تنبيهات الصلوات'),
                subtitle: const Text('إعادة تفعيل إشعارات اليوم بصوت الأذان المختار'),
                onTap: () async {
                  await NotificationService.instance.requestPermissions();
                  await state.rescheduleNotifications();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تمت جدولة تنبيهات الأذان بنجاح')),
                    );
                  }
                },
              ),
              ListTile(
                leading: Icon(Icons.send_rounded, color: context.accentColor),
                title: const Text('إرسال إشعار أذان تجريبي'),
                subtitle: const Text('للتأكد من عمل صوت الأذان والتنبيهات على هاتفك'),
                onTap: () async {
                  await NotificationService.instance.requestPermissions();
                  await NotificationService.instance
                      .showTestNotification(sound: state.adhanSound);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'عن المطوّر',
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF146340), Color(0xFF0A3A24)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.goldLight.withValues(alpha: 0.55),
                          ),
                        ),
                        child: const Icon(
                          Icons.code_rounded,
                          color: AppColors.goldLight,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'إبراهيم — المغرب 🇲🇦',
                              style: TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'تم تطوير التطبيق من طرف إبراهيم من المغرب، 18 سنة، شخص شغوف بالبرمجة وتطوير التطبيقات.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                height: 1.65,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'عن التطبيق',
            children: [
              ListTile(
                leading: Image.asset('assets/icon/app_icon.png', width: 42, height: 42),
                title: const Text(
                  'نور المسلم — الإصدار 1.2.0',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'تطبيق إسلامي شامل يحتوي على المصحف الشريف كاملاً بالرسم العثماني مع التفسير الميسر بدون إنترنت، ومواقيت الصلاة مع صوت الأذان بدون إنترنت، والقبلة، وحصن المسلم، وقصص الأنبياء عليهم السلام، وأحاديث رسول الله ﷺ (رياض الصالحين والأربعون النووية والقدسية)، والمسبحة، وأسماء الله الحسنى، والتقويم الهجري، وحاسبة الزكاة.',
                  style: TextStyle(height: 1.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _pickMethod(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'اختر طريقة الحساب',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final m in PrayerMethodOption.values)
              RadioListTile<PrayerMethodOption>(
                value: m,
                groupValue: state.method,
                title: Text(m.labelAr),
                onChanged: (val) async {
                  if (val != null) await state.setMethod(val);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: context.accentColor,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
