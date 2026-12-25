import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../data/cities_data.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class PrayerScreen extends StatefulWidget {
  final int initialTab;
  const PrayerScreen({super.key, this.initialTab = 0});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Timer? _ticker;
  DateTime _now = DateTime.now();
  bool _locatingGps = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _detectGpsLocation(AppState state) async {
    setState(() => _locatingGps = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('يرجى تفعيل خدمة الموقع (GPS) على الهاتف')),
          );
        }
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم رفض إذن الموقع — يمكنك اختيار المدينة يدوياً')),
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      await state.setCity(
        CityInfo(
          nameAr: 'موقعي الحالي',
          countryAr:
              '${pos.latitude.toStringAsFixed(2)}°, ${pos.longitude.toStringAsFixed(2)}°',
          lat: pos.latitude,
          lng: pos.longitude,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث مواقيت الصلاة حسب موقعك بنجاح')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحديد الموقع — يمكنك اختيار المدينة من القائمة')),
        );
      }
    } finally {
      if (mounted) setState(() => _locatingGps = false);
    }
  }

  void _showCityPicker(AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => _CityPickerSheet(
        selectedCity: state.city,
        onSelect: (c) async {
          await state.setCity(c);
          if (mounted) Navigator.pop(context);
        },
      ),
    );
  }

  void _showMethodPicker(AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'طريقة حساب مواقيت الصلاة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (final m in PrayerMethodOption.values)
              RadioListTile<PrayerMethodOption>(
                value: m,
                groupValue: state.method,
                activeColor: context.accentColor,
                title: Text(m.labelAr, style: const TextStyle(fontSize: 14.5)),
                onChanged: (val) async {
                  if (val != null) await state.setMethod(val);
                  if (mounted) Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAdhanPicker(AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Consumer2<AppState, QuranAudioService>(
          builder: (context, liveState, audio, _) => ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'صوت الأذان وتنبيهات الصلاة',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final opt in AdhanSoundOption.values)
                ListTile(
                  leading: Radio<AdhanSoundOption>(
                    value: opt,
                    groupValue: liveState.adhanSound,
                    activeColor: context.accentColor,
                    onChanged: (val) async {
                      if (val != null) {
                        await NotificationService.instance.requestPermissions();
                        await liveState.setAdhanSound(val);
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
                        )
                      : null,
                  onTap: () async {
                    await NotificationService.instance.requestPermissions();
                    await liveState.setAdhanSound(opt);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقيت الصلاة والقبلة'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.accentColor,
          unselectedLabelColor: context.textMuted,
          indicatorColor: context.accentColor,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
          ),
          tabs: const [
            Tab(icon: Icon(Icons.schedule_rounded, size: 20), text: 'أوقات الصلاة'),
            Tab(icon: Icon(Icons.explore_rounded, size: 20), text: 'اتجاه القبلة'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTimesTab(context, state),
          _QiblaTab(state: state),
        ],
      ),
    );
  }

  Widget _buildTimesTab(BuildContext context, AppState state) {
    final pt = state.getPrayerTimes(_now);
    final timeFmt = DateFormat('HH:mm');
    final hijri = state.getHijriDate(_now);

    final rows = <({String key, String name, DateTime time, IconData icon, bool hasNotif})>[
      (key: 'fajr', name: 'الفجر', time: pt.fajr, icon: Icons.nights_stay_outlined, hasNotif: true),
      (key: 'sunrise', name: 'الشروق', time: pt.sunrise, icon: Icons.wb_twilight_rounded, hasNotif: false),
      (key: 'dhuhr', name: 'الظهر', time: pt.dhuhr, icon: Icons.wb_sunny_outlined, hasNotif: true),
      (key: 'asr', name: 'العصر', time: pt.asr, icon: Icons.light_mode_outlined, hasNotif: true),
      (key: 'maghrib', name: 'المغرب', time: pt.maghrib, icon: Icons.wb_twilight_outlined, hasNotif: true),
      (key: 'isha', name: 'العشاء', time: pt.isha, icon: Icons.bedtime_outlined, hasNotif: true),
    ];

    // Identify next prayer
    String nextKey = 'fajr';
    for (final r in rows) {
      if (r.key != 'sunrise' && r.time.isAfter(_now)) {
        nextKey = r.key;
        break;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Location & Date Header
        EmeraldHeroCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.city.nameAr}، ${state.city.countryAr}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${hijri.hDay} ${kHijriMonthsAr[hijri.hMonth - 1]} ${hijri.hYear} هـ • ${state.method.shortLabelAr}',
                          style: const TextStyle(
                            color: AppColors.goldLight,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _locatingGps ? null : () => _detectGpsLocation(state),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.emeraldDeep,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    icon: _locatingGps
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location_rounded, size: 18),
                    label: const Text('GPS', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showCityPicker(state),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                      ),
                      icon: const Icon(Icons.location_city_rounded, size: 18),
                      label: const Text('تغيير المدينة'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showMethodPicker(state),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                      ),
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('طريقة الحساب'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Prayer Rows
        for (final r in rows) ...[
          _PrayerRowCard(
            name: r.name,
            timeText: timeFmt.format(r.time),
            icon: r.icon,
            isNext: r.key == nextKey,
            hasNotif: r.hasNotif,
            notifEnabled: state.prayerNotifs[r.key] ?? false,
            onToggleNotif: r.hasNotif
                ? (v) async {
                    if (v) {
                      await NotificationService.instance.requestPermissions();
                    }
                    await state.togglePrayerNotif(r.key, v);
                  }
                : null,
          ),
          const SizedBox(height: 10),
        ],

        const SizedBox(height: 8),
        // Offline Adhan Sound Bar
        Consumer<QuranAudioService>(
          builder: (context, audio, _) {
            final playingThis = audio.isPlayingAdhan &&
                audio.playingAdhanOption == state.adhanSound;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(
                        alpha: context.isDark ? 0.35 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.volume_up_rounded,
                      color: context.accentColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _showAdhanPicker(state),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'صوت الأذان (اضغط للتغيير)',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.textMuted,
                            ),
                          ),
                          Text(
                            state.adhanSound.labelAr,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.adhanSound.hasAdhanAudio)
                    IconButton(
                      onPressed: () =>
                          audio.toggleAdhanPreview(state.adhanSound),
                      icon: Icon(
                        playingThis
                            ? Icons.stop_circle_rounded
                            : Icons.play_circle_fill_rounded,
                        color: context.accentColor,
                        size: 32,
                      ),
                      tooltip: playingThis ? 'إيقاف الأذان' : 'سماع الأذان',
                    )
                  else
                    TextButton(
                      onPressed: () => _showAdhanPicker(state),
                      child: const Text('تغيير'),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        // Extra times (Midnight & Last third of the night)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.borderColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'منتصف الليل الشرعي',
                      style: TextStyle(fontSize: 12, color: context.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeFmt.format(_calcMidnight(pt.maghrib, state.getPrayerTimes(_now.add(const Duration(days: 1))).fajr)),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: context.borderColor),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'الثلث الأخير من الليل',
                      style: TextStyle(fontSize: 12, color: context.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeFmt.format(_calcLastThird(pt.maghrib, state.getPrayerTimes(_now.add(const Duration(days: 1))).fajr)),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'يمكنك تعديل الدقائق يدوياً لكل صلاة وتحديد المذهب (جمهور / حنفي) من صفحة الإعدادات.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: context.textMuted),
        ),
      ],
    );
  }

  DateTime _calcMidnight(DateTime maghrib, DateTime nextFajr) {
    final diff = nextFajr.difference(maghrib);
    return maghrib.add(Duration(seconds: diff.inSeconds ~/ 2));
  }

  DateTime _calcLastThird(DateTime maghrib, DateTime nextFajr) {
    final diff = nextFajr.difference(maghrib);
    return maghrib.add(Duration(seconds: (diff.inSeconds * 2) ~/ 3));
  }
}

class _PrayerRowCard extends StatelessWidget {
  final String name;
  final String timeText;
  final IconData icon;
  final bool isNext;
  final bool hasNotif;
  final bool notifEnabled;
  final ValueChanged<bool>? onToggleNotif;

  const _PrayerRowCard({
    required this.name,
    required this.timeText,
    required this.icon,
    required this.isNext,
    required this.hasNotif,
    required this.notifEnabled,
    this.onToggleNotif,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isNext
            ? (context.isDark ? AppColors.darkCardAlt : AppColors.emeraldSoft)
            : context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNext
              ? (context.isDark ? AppColors.gold : AppColors.emerald)
              : context.borderColor,
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isNext
                  ? AppColors.emerald
                  : context.cardAltBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isNext ? AppColors.goldLight : context.accentColor,
              size: 21,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
                    color: context.textMain,
                  ),
                ),
                if (isNext) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.emerald,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'القادمة',
                      style: TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            timeText,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: isNext ? context.accentColor : context.textMain,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (hasNotif) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => onToggleNotif?.call(!notifEnabled),
              icon: Icon(
                notifEnabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                color: notifEnabled ? context.accentColor : context.textMuted,
                size: 22,
              ),
              tooltip: 'تنبيه الصلاة',
            ),
          ] else
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _CityPickerSheet extends StatefulWidget {
  final CityInfo selectedCity;
  final ValueChanged<CityInfo> onSelect;
  const _CityPickerSheet({required this.selectedCity, required this.onSelect});

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = kMajorCities.where((c) {
      if (_query.trim().isEmpty) return true;
      return c.nameAr.contains(_query) || c.countryAr.contains(_query);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (_, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.borderColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'اختر مدينتك',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'ابحث عن المدينة أو الدولة...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final c = filtered[i];
                  final selected = c.nameAr == widget.selectedCity.nameAr &&
                      c.countryAr == widget.selectedCity.countryAr;
                  return ListTile(
                    leading: Icon(
                      Icons.location_on_rounded,
                      color: selected ? context.accentColor : context.textMuted,
                    ),
                    title: Text(
                      c.nameAr,
                      style: TextStyle(
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(c.countryAr),
                    trailing: selected
                        ? Icon(Icons.check_circle_rounded, color: context.accentColor)
                        : null,
                    onTap: () => widget.onSelect(c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QiblaTab extends StatefulWidget {
  final AppState state;
  const _QiblaTab({required this.state});

  @override
  State<_QiblaTab> createState() => _QiblaTabState();
}

class _QiblaTabState extends State<_QiblaTab> {
  StreamSubscription<MagnetometerEvent>? _magSub;
  StreamSubscription<AccelerometerEvent>? _accSub;
  double _heading = 0; // degrees from North
  bool _hasSensor = false;
  bool _wasAligned = false;

  double _ax = 0, _ay = 0, _az = 9.8;

  @override
  void initState() {
    super.initState();
    _initSensors();
  }

  void _initSensors() {
    try {
      _accSub = accelerometerEventStream().listen(
        (e) {
          _ax = _ax * 0.8 + e.x * 0.2;
          _ay = _ay * 0.8 + e.y * 0.2;
          _az = _az * 0.8 + e.z * 0.2;
        },
        onError: (_) {},
      );
      _magSub = magnetometerEventStream().listen(
        (e) {
          final normA = math.sqrt(_ax * _ax + _ay * _ay + _az * _az);
          if (normA == 0) return;
          final ax = _ax / normA;
          final ay = _ay / normA;
          final az = _az / normA;

          // Tilt-compensated compass heading
          final mx = e.x;
          final my = e.y;
          final mz = e.z;

          final hx = my * az - mz * ay;
          final hy = mz * ax - mx * az;
          final hz = mx * ay - my * ax;
          final normH = math.sqrt(hx * hx + hy * hy + hz * hz);
          if (normH < 0.1) return;

          final hxx = hx / normH;
          final hyy = hy / normH;
          final mDotH = math.atan2(hxx, hyy);
          var deg = mDotH * 180 / math.pi;
          if (deg < 0) deg += 360;

          if (mounted) {
            setState(() {
              _hasSensor = true;
              _heading = _smoothAngle(_heading, deg);
            });
          }
        },
        onError: (_) {
          if (mounted) setState(() => _hasSensor = false);
        },
      );
    } catch (_) {
      _hasSensor = false;
    }
  }

  double _smoothAngle(double current, double target) {
    var diff = target - current;
    while (diff > 180) {
      diff -= 360;
    }
    while (diff < -180) {
      diff += 360;
    }
    var result = current + diff * 0.18;
    if (result < 0) result += 360;
    if (result >= 360) result -= 360;
    return result;
  }

  double _distanceToKaabaKm(double lat, double lng) {
    const kaabaLat = 21.4225;
    const kaabaLng = 39.8262;
    const r = 6371.0;
    final dLat = (kaabaLat - lat) * math.pi / 180;
    final dLng = (kaabaLng - lng) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat * math.pi / 180) *
            math.cos(kaabaLat * math.pi / 180) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  @override
  void dispose() {
    _magSub?.cancel();
    _accSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qiblaAngle = widget.state.getQiblaDirection();
    final distanceKm =
        _distanceToKaabaKm(widget.state.city.lat, widget.state.city.lng);
    var delta = (qiblaAngle - _heading) % 360;
    if (delta > 180) delta -= 360;
    final aligned = _hasSensor && delta.abs() <= 6;

    if (aligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = aligned;

    final dialRotation = _hasSensor ? -_heading * math.pi / 180 : 0.0;
    final needleRotation = (qiblaAngle - (_hasSensor ? _heading : 0)) * math.pi / 180;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: aligned
                  ? AppColors.emerald
                  : context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: aligned ? AppColors.gold : context.borderColor,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  aligned
                      ? Icons.check_circle_rounded
                      : Icons.explore_rounded,
                  color: aligned ? AppColors.goldLight : context.accentColor,
                ),
                const SizedBox(width: 8),
                Text(
                  aligned
                      ? 'أنت الآن متجه نحو القبلة المشرفة'
                      : 'زاوية القبلة: ${qiblaAngle.toStringAsFixed(1)}° من الشمال',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: aligned ? Colors.white : context.textMain,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Compass Dial
          SizedBox(
            width: 290,
            height: 290,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glowing ring when aligned
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: 284,
                  height: 284,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.cardBg,
                    border: Border.all(
                      color: aligned
                          ? AppColors.success
                          : AppColors.gold.withValues(alpha: 0.6),
                      width: aligned ? 4 : 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: aligned
                            ? AppColors.success.withValues(alpha: 0.35)
                            : AppColors.emeraldDark.withValues(alpha: 0.14),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                ),
                // Rotating compass ticks & cardinal letters
                Transform.rotate(
                  angle: dialRotation,
                  child: CustomPaint(
                    size: const Size(264, 264),
                    painter: _CompassDialPainter(
                      isDark: context.isDark,
                      textColor: context.textMain,
                    ),
                  ),
                ),
                // Rotating Qibla Needle pointing toward Kaaba
                Transform.rotate(
                  angle: needleRotation,
                  child: SizedBox(
                    width: 230,
                    height: 230,
                    child: Column(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.emerald,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppColors.goldLight, width: 1.8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              '🕋',
                              style: TextStyle(fontSize: 17),
                            ),
                          ),
                        ),
                        Container(
                          width: 4,
                          height: 76,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [AppColors.gold, AppColors.emerald],
                            ),
                            borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(4)),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
                // Center jewel
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: _QiblaInfoBox(
                  label: 'المدينة الحالية',
                  value: widget.state.city.nameAr,
                  icon: Icons.location_on_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QiblaInfoBox(
                  label: 'المسافة إلى مكة',
                  value: '${distanceKm.toStringAsFixed(0)} كم',
                  icon: Icons.straighten_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.cardAltBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: context.accentColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _hasSensor
                        ? 'ضع الهاتف بشكل أفقي بعيداً عن المعادن، وحرّك الهاتف على شكل رقم (8) لمعايرة البوصلة.'
                        : 'جهازك لا يرسل بيانات مستشعر البوصلة حالياً. اتجاه القبلة لمدينتك هو ${qiblaAngle.toStringAsFixed(1)}° باتجاه الشرق/الشمال الشرقي من الشمال الحقيقي.',
                    style: TextStyle(fontSize: 12.5, color: context.textMuted, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QiblaInfoBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _QiblaInfoBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Icon(icon, color: context.accentColor, size: 22),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 11.5, color: context.textMuted)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  final bool isDark;
  final Color textColor;
  const _CompassDialPainter({required this.isDark, required this.textColor});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    final tickPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    final majorPaint = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 2.2;

    for (var deg = 0; deg < 360; deg += 10) {
      final rad = (deg - 90) * math.pi / 180;
      final isMajor = deg % 90 == 0;
      final isMid = deg % 30 == 0;
      final len = isMajor ? 14.0 : (isMid ? 10.0 : 6.0);
      final p1 = Offset(c.dx + (r - 2) * math.cos(rad), c.dy + (r - 2) * math.sin(rad));
      final p2 = Offset(c.dx + (r - 2 - len) * math.cos(rad), c.dy + (r - 2 - len) * math.sin(rad));
      canvas.drawLine(p1, p2, isMajor ? majorPaint : tickPaint);
    }

    // Inner subtle geometric star ring
    final ringPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(c, r * 0.62, ringPaint);

    // Cardinal letters
    const labels = [
      (0, 'ش', true),
      (90, 'ق', false),
      (180, 'ج', false),
      (270, 'غ', false),
    ];
    for (final item in labels) {
      final rad = (item.$1 - 90) * math.pi / 180;
      final dist = r - 30;
      final tp = TextPainter(
        text: TextSpan(
          text: item.$2,
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: item.$3 ? AppColors.danger : textColor.withValues(alpha: 0.8),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(
        canvas,
        Offset(c.dx + dist * math.cos(rad) - tp.width / 2,
            c.dy + dist * math.sin(rad) - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.textColor != textColor;
}
