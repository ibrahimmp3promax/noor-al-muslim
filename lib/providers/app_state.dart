import 'dart:convert';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/cities_data.dart';
import '../models/models.dart';
import '../services/notification_service.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;
  bool _loaded = false;
  bool get loaded => _loaded;

  // Appearance
  ThemeMode _themeMode = ThemeMode.light;
  double _quranFontSize = 26;
  bool _mushafMode = true;

  // Location & Prayer settings (default Morocco)
  CityInfo _city = kDefaultCity;
  PrayerMethodOption _method = PrayerMethodOption.morocco;
  Madhab _madhab = Madhab.shafi;
  int _hijriOffset = 0; // -2 to +2 days (helpful in Morocco/North Africa)
  Map<String, int> _prayerAdjustments = {
    'fajr': 0,
    'sunrise': 0,
    'dhuhr': 0,
    'asr': 0,
    'maghrib': 0,
    'isha': 0,
  };
  Map<String, bool> _prayerNotifs = {
    'fajr': true,
    'dhuhr': true,
    'asr': true,
    'maghrib': true,
    'isha': true,
  };
  AdhanSoundOption _adhanSound = AdhanSoundOption.alafasy;

  // Quran state
  int _lastSurah = 1;
  String _lastSurahName = 'سُورَةُ ٱلْفَاتِحَةِ';
  int _lastAyah = 1;
  int _lastPage = 1;
  List<QuranBookmark> _bookmarks = [];

  // Khatmah planner (604 standard Madani pages)
  bool _khatmahActive = false;
  int _khatmahTargetDays = 30;
  int _khatmahCurrentPage = 0;
  int _khatmahStartMs = 0;

  // Prayer tracker (keyed by YYYY-MM-DD -> set of prayed keys)
  Map<String, List<String>> _prayerTracker = {};

  // Adhkar favorites
  Set<int> _favoriteAdhkarIds = {};

  // Tasbih
  List<TasbihPreset> _customTasbih = [];
  int _tasbihTotalAllTime = 0;
  int _tasbihToday = 0;
  String _tasbihTodayDate = '';

  // Getters
  ThemeMode get themeMode => _themeMode;
  double get quranFontSize => _quranFontSize;
  bool get mushafMode => _mushafMode;
  CityInfo get city => _city;
  PrayerMethodOption get method => _method;
  Madhab get madhab => _madhab;
  int get hijriOffset => _hijriOffset;
  Map<String, int> get prayerAdjustments => Map.unmodifiable(_prayerAdjustments);
  Map<String, bool> get prayerNotifs => Map.unmodifiable(_prayerNotifs);
  AdhanSoundOption get adhanSound => _adhanSound;

  int get lastSurah => _lastSurah;
  String get lastSurahName => _lastSurahName;
  int get lastAyah => _lastAyah;
  int get lastPage => _lastPage;
  List<QuranBookmark> get bookmarks => List.unmodifiable(_bookmarks);

  bool get khatmahActive => _khatmahActive;
  int get khatmahTargetDays => _khatmahTargetDays;
  int get khatmahCurrentPage => _khatmahCurrentPage;
  int get khatmahStartMs => _khatmahStartMs;

  Set<int> get favoriteAdhkarIds => Set.unmodifiable(_favoriteAdhkarIds);
  List<TasbihPreset> get customTasbih => List.unmodifiable(_customTasbih);
  int get tasbihTotalAllTime => _tasbihTotalAllTime;
  int get tasbihToday => _tasbihToday;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;

    final tm = p.getString('themeMode');
    if (tm == 'dark') _themeMode = ThemeMode.dark;
    if (tm == 'system') _themeMode = ThemeMode.system;

    _quranFontSize = p.getDouble('quranFontSize') ?? 26;
    _mushafMode = p.getBool('mushafMode') ?? true;

    final cityStr = p.getString('city');
    if (cityStr != null) {
      try {
        _city = CityInfo.fromJson(jsonDecode(cityStr) as Map<String, dynamic>);
      } catch (_) {}
    }

    final mStr = p.getString('method');
    if (mStr != null) {
      _method = PrayerMethodOption.values.firstWhere(
        (e) => e.name == mStr,
        orElse: () => PrayerMethodOption.morocco,
      );
    }

    final madStr = p.getString('madhab');
    if (madStr == 'hanafi') _madhab = Madhab.hanafi;
    _hijriOffset = p.getInt('hijriOffset') ?? 0;

    final adjStr = p.getString('prayerAdjustments');
    if (adjStr != null) {
      try {
        final map = jsonDecode(adjStr) as Map<String, dynamic>;
        _prayerAdjustments = map.map((k, v) => MapEntry(k, (v as num).toInt()));
      } catch (_) {}
    }

    final notifStr = p.getString('prayerNotifs');
    if (notifStr != null) {
      try {
        final map = jsonDecode(notifStr) as Map<String, dynamic>;
        _prayerNotifs = map.map((k, v) => MapEntry(k, v == true));
      } catch (_) {}
    }

    final adhanStr = p.getString('adhanSound');
    if (adhanStr != null) {
      _adhanSound = AdhanSoundOption.values.firstWhere(
        (e) => e.name == adhanStr,
        orElse: () => AdhanSoundOption.alafasy,
      );
    }

    _lastSurah = p.getInt('lastSurah') ?? 1;
    _lastSurahName = p.getString('lastSurahName') ?? 'سُورَةُ ٱلْفَاتِحَةِ';
    _lastAyah = p.getInt('lastAyah') ?? 1;
    _lastPage = p.getInt('lastPage') ?? 1;

    final bmStr = p.getString('bookmarks');
    if (bmStr != null) {
      try {
        final list = jsonDecode(bmStr) as List<dynamic>;
        _bookmarks = list
            .map((e) => QuranBookmark.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    _khatmahActive = p.getBool('khatmahActive') ?? false;
    _khatmahTargetDays = p.getInt('khatmahTargetDays') ?? 30;
    _khatmahCurrentPage = p.getInt('khatmahCurrentPage') ?? 0;
    _khatmahStartMs = p.getInt('khatmahStartMs') ?? 0;

    final trStr = p.getString('prayerTracker');
    if (trStr != null) {
      try {
        final map = jsonDecode(trStr) as Map<String, dynamic>;
        _prayerTracker = map.map(
          (k, v) => MapEntry(k, (v as List<dynamic>).cast<String>()),
        );
      } catch (_) {}
    }

    final favList = p.getStringList('favoriteAdhkarIds');
    if (favList != null) {
      _favoriteAdhkarIds = favList.map((e) => int.tryParse(e) ?? -1).where((e) => e > 0).toSet();
    }

    final ctStr = p.getString('customTasbih');
    if (ctStr != null) {
      try {
        final list = jsonDecode(ctStr) as List<dynamic>;
        _customTasbih = list
            .map((e) => TasbihPreset.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    _tasbihTotalAllTime = p.getInt('tasbihTotalAllTime') ?? 0;
    _tasbihTodayDate = p.getString('tasbihTodayDate') ?? _todayKey();
    _tasbihToday = _tasbihTodayDate == _todayKey()
        ? (p.getInt('tasbihToday') ?? 0)
        : 0;

    _loaded = true;
    notifyListeners();
  }

  String _todayKey([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  HijriCalendar getHijriDate([DateTime? dt]) {
    final base = (dt ?? DateTime.now()).add(Duration(days: _hijriOffset));
    return HijriCalendar.fromDate(base);
  }

  CalculationParameters getCalculationParameters() {
    CalculationParameters params;
    switch (_method) {
      case PrayerMethodOption.morocco:
        // Official Morocco Ministry of Habous & Islamic Affairs standard
        params = CalculationParameters(
          fajrAngle: 19.0,
          ishaAngle: 17.0,
          methodAdjustments: PrayerAdjustments(dhuhr: 5, maghrib: 5),
        );
        break;
      case PrayerMethodOption.mwl:
        params = CalculationMethod.muslim_world_league.getParameters();
        break;
      case PrayerMethodOption.ummAlQura:
        params = CalculationMethod.umm_al_qura.getParameters();
        break;
      case PrayerMethodOption.egyptian:
        params = CalculationMethod.egyptian.getParameters();
        break;
      case PrayerMethodOption.karachi:
        params = CalculationMethod.karachi.getParameters();
        break;
      case PrayerMethodOption.dubai:
        params = CalculationMethod.dubai.getParameters();
        break;
      case PrayerMethodOption.qatar:
        params = CalculationMethod.qatar.getParameters();
        break;
      case PrayerMethodOption.kuwait:
        params = CalculationMethod.kuwait.getParameters();
        break;
      case PrayerMethodOption.northAmerica:
        params = CalculationMethod.north_america.getParameters();
        break;
    }
    params.madhab = _madhab;
    params.adjustments = PrayerAdjustments(
      fajr: _prayerAdjustments['fajr'] ?? 0,
      sunrise: _prayerAdjustments['sunrise'] ?? 0,
      dhuhr: _prayerAdjustments['dhuhr'] ?? 0,
      asr: _prayerAdjustments['asr'] ?? 0,
      maghrib: _prayerAdjustments['maghrib'] ?? 0,
      isha: _prayerAdjustments['isha'] ?? 0,
    );
    return params;
  }

  PrayerTimes getPrayerTimes([DateTime? date]) {
    final coords = Coordinates(_city.lat, _city.lng);
    final d = date ?? DateTime.now();
    final dc = DateComponents(d.year, d.month, d.day);
    return PrayerTimes(coords, dc, getCalculationParameters());
  }

  double getQiblaDirection() {
    final coords = Coordinates(_city.lat, _city.lng);
    return Qibla(coords).direction;
  }

  Future<void> rescheduleNotifications() async {
    await NotificationService.instance.schedulePrayerNotifications(
      prayerTimes: getPrayerTimes(),
      enabledMap: _prayerNotifs,
      cityName: _city.nameAr,
      sound: _adhanSound,
    );
  }

  Future<void> setAdhanSound(AdhanSoundOption sound) async {
    _adhanSound = sound;
    _prefs?.setString('adhanSound', sound.name);
    notifyListeners();
    await rescheduleNotifications();
  }

  // Mutators
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _prefs?.setString('themeMode', mode.name);
    notifyListeners();
  }

  void setQuranFontSize(double size) {
    _quranFontSize = size.clamp(18, 42);
    _prefs?.setDouble('quranFontSize', _quranFontSize);
    notifyListeners();
  }

  void setMushafMode(bool mushaf) {
    _mushafMode = mushaf;
    _prefs?.setBool('mushafMode', mushaf);
    notifyListeners();
  }

  Future<void> setCity(CityInfo city) async {
    _city = city;
    _prefs?.setString('city', jsonEncode(city.toJson()));
    notifyListeners();
    await rescheduleNotifications();
  }

  Future<void> setMethod(PrayerMethodOption m) async {
    _method = m;
    _prefs?.setString('method', m.name);
    notifyListeners();
    await rescheduleNotifications();
  }

  Future<void> setMadhab(Madhab madhab) async {
    _madhab = madhab;
    _prefs?.setString('madhab', madhab == Madhab.hanafi ? 'hanafi' : 'shafi');
    notifyListeners();
    await rescheduleNotifications();
  }

  void setHijriOffset(int offset) {
    _hijriOffset = offset.clamp(-2, 2);
    _prefs?.setInt('hijriOffset', _hijriOffset);
    notifyListeners();
  }

  Future<void> setPrayerAdjustment(String key, int minutes) async {
    _prayerAdjustments[key] = minutes.clamp(-30, 30);
    _prefs?.setString('prayerAdjustments', jsonEncode(_prayerAdjustments));
    notifyListeners();
    await rescheduleNotifications();
  }

  Future<void> togglePrayerNotif(String key, bool enabled) async {
    _prayerNotifs[key] = enabled;
    _prefs?.setString('prayerNotifs', jsonEncode(_prayerNotifs));
    notifyListeners();
    await rescheduleNotifications();
  }

  void saveLastRead({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int page,
  }) {
    _lastSurah = surahNumber;
    _lastSurahName = surahName;
    _lastAyah = ayahNumber;
    _lastPage = page;
    _prefs?.setInt('lastSurah', surahNumber);
    _prefs?.setString('lastSurahName', surahName);
    _prefs?.setInt('lastAyah', ayahNumber);
    _prefs?.setInt('lastPage', page);
    notifyListeners();
  }

  bool isBookmarked(int surahNumber, int ayahNumber) {
    final k = '$surahNumber:$ayahNumber';
    return _bookmarks.any((b) => b.key == k);
  }

  void toggleBookmark(QuranBookmark bookmark) {
    final idx = _bookmarks.indexWhere((b) => b.key == bookmark.key);
    if (idx >= 0) {
      _bookmarks.removeAt(idx);
    } else {
      _bookmarks.insert(0, bookmark);
    }
    _prefs?.setString(
      'bookmarks',
      jsonEncode(_bookmarks.map((b) => b.toJson()).toList()),
    );
    notifyListeners();
  }

  // Khatmah
  void startKhatmah(int targetDays) {
    _khatmahActive = true;
    _khatmahTargetDays = targetDays;
    _khatmahCurrentPage = 0;
    _khatmahStartMs = DateTime.now().millisecondsSinceEpoch;
    _saveKhatmah();
  }

  void updateKhatmahPage(int page) {
    _khatmahCurrentPage = page.clamp(0, 604);
    _saveKhatmah();
  }

  void resetKhatmah() {
    _khatmahActive = false;
    _khatmahCurrentPage = 0;
    _khatmahStartMs = 0;
    _saveKhatmah();
  }

  void _saveKhatmah() {
    _prefs?.setBool('khatmahActive', _khatmahActive);
    _prefs?.setInt('khatmahTargetDays', _khatmahTargetDays);
    _prefs?.setInt('khatmahCurrentPage', _khatmahCurrentPage);
    _prefs?.setInt('khatmahStartMs', _khatmahStartMs);
    notifyListeners();
  }

  // Daily Prayer Tracker
  bool isPrayerCompleted(String prayerKey, [DateTime? date]) {
    final k = _todayKey(date);
    return _prayerTracker[k]?.contains(prayerKey) ?? false;
  }

  void togglePrayerCompleted(String prayerKey, [DateTime? date]) {
    final k = _todayKey(date);
    final list = List<String>.from(_prayerTracker[k] ?? []);
    if (list.contains(prayerKey)) {
      list.remove(prayerKey);
    } else {
      list.add(prayerKey);
    }
    _prayerTracker[k] = list;
    _prefs?.setString('prayerTracker', jsonEncode(_prayerTracker));
    notifyListeners();
  }

  int todayPrayersCompletedCount() {
    return _prayerTracker[_todayKey()]?.length ?? 0;
  }

  int prayerStreakDays() {
    int streak = 0;
    var day = DateTime.now();
    for (var i = 0; i < 365; i++) {
      final list = _prayerTracker[_todayKey(day)] ?? [];
      if (list.length >= 5) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        if (i == 0) {
          day = day.subtract(const Duration(days: 1));
          continue;
        }
        break;
      }
    }
    return streak;
  }

  // Favorite Adhkar
  void toggleFavoriteAdhkar(int categoryId) {
    if (_favoriteAdhkarIds.contains(categoryId)) {
      _favoriteAdhkarIds.remove(categoryId);
    } else {
      _favoriteAdhkarIds.add(categoryId);
    }
    _prefs?.setStringList(
      'favoriteAdhkarIds',
      _favoriteAdhkarIds.map((e) => e.toString()).toList(),
    );
    notifyListeners();
  }

  // Tasbih
  void incrementTasbihStats() {
    final today = _todayKey();
    if (_tasbihTodayDate != today) {
      _tasbihTodayDate = today;
      _tasbihToday = 0;
    }
    _tasbihToday++;
    _tasbihTotalAllTime++;
    _prefs?.setString('tasbihTodayDate', _tasbihTodayDate);
    _prefs?.setInt('tasbihToday', _tasbihToday);
    _prefs?.setInt('tasbihTotalAllTime', _tasbihTotalAllTime);
    notifyListeners();
  }

  void addCustomTasbih(TasbihPreset preset) {
    _customTasbih.add(preset);
    _prefs?.setString(
      'customTasbih',
      jsonEncode(_customTasbih.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  void deleteCustomTasbih(String id) {
    _customTasbih.removeWhere((e) => e.id == id);
    _prefs?.setString(
      'customTasbih',
      jsonEncode(_customTasbih.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }
}
