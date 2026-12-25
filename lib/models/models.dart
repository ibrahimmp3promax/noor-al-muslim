class CityInfo {
  final String nameAr;
  final String countryAr;
  final double lat;
  final double lng;
  final String timezoneId;

  const CityInfo({
    required this.nameAr,
    required this.countryAr,
    required this.lat,
    required this.lng,
    this.timezoneId = 'Africa/Casablanca',
  });

  Map<String, dynamic> toJson() => {
        'nameAr': nameAr,
        'countryAr': countryAr,
        'lat': lat,
        'lng': lng,
        'timezoneId': timezoneId,
      };

  factory CityInfo.fromJson(Map<String, dynamic> json) => CityInfo(
        nameAr: json['nameAr'] as String,
        countryAr: json['countryAr'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        timezoneId: (json['timezoneId'] as String?) ?? 'Africa/Casablanca',
      );
}

class Ayah {
  final int numberInSurah;
  final int globalNumber;
  final String text;
  final int juz;
  final int page;
  final int hizbQuarter;
  final bool sajda;

  const Ayah({
    required this.numberInSurah,
    required this.globalNumber,
    required this.text,
    required this.juz,
    required this.page,
    required this.hizbQuarter,
    this.sajda = false,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) => Ayah(
        numberInSurah: json['n'] as int,
        globalNumber: json['g'] as int,
        text: json['t'] as String,
        juz: json['j'] as int,
        page: json['p'] as int,
        hizbQuarter: json['h'] as int,
        sajda: json['s'] == true,
      );
}

class Surah {
  final int number;
  final String name;
  final String englishName;
  final String revelationType; // Meccan / Medinan
  final List<Ayah> ayahs;

  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.revelationType,
    required this.ayahs,
  });

  bool get isMeccan => revelationType.toLowerCase() == 'meccan';
  String get revelationLabel => isMeccan ? 'مكية' : 'مدنية';
  int get firstPage => ayahs.isNotEmpty ? ayahs.first.page : 1;
  int get firstJuz => ayahs.isNotEmpty ? ayahs.first.juz : 1;

  factory Surah.fromJson(Map<String, dynamic> json) => Surah(
        number: json['num'] as int,
        name: json['name'] as String,
        englishName: json['en'] as String,
        revelationType: json['rev'] as String,
        ayahs: (json['ayahs'] as List<dynamic>)
            .map((e) => Ayah.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class QuranBookmark {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String ayahSnippet;
  final int savedAtMs;

  const QuranBookmark({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.ayahSnippet,
    required this.savedAtMs,
  });

  String get key => '$surahNumber:$ayahNumber';

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        'ayahSnippet': ayahSnippet,
        'savedAtMs': savedAtMs,
      };

  factory QuranBookmark.fromJson(Map<String, dynamic> json) => QuranBookmark(
        surahNumber: json['surahNumber'] as int,
        surahName: json['surahName'] as String,
        ayahNumber: json['ayahNumber'] as int,
        ayahSnippet: json['ayahSnippet'] as String,
        savedAtMs: json['savedAtMs'] as int,
      );
}

class DhikrItem {
  final int id;
  final String text;
  final int count;

  const DhikrItem({
    required this.id,
    required this.text,
    required this.count,
  });

  factory DhikrItem.fromJson(Map<String, dynamic> json) => DhikrItem(
        id: json['id'] as int,
        text: json['text'] as String,
        count: (json['count'] as int?) ?? 1,
      );
}

class DhikrCategory {
  final int id;
  final String category;
  final List<DhikrItem> items;

  const DhikrCategory({
    required this.id,
    required this.category,
    required this.items,
  });

  factory DhikrCategory.fromJson(Map<String, dynamic> json) => DhikrCategory(
        id: json['id'] as int,
        category: json['category'] as String,
        items: (json['items'] as List<dynamic>)
            .map((e) => DhikrItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class NameOfAllah {
  final int id;
  final String name;
  final String meaning;

  const NameOfAllah({
    required this.id,
    required this.name,
    required this.meaning,
  });

  factory NameOfAllah.fromJson(Map<String, dynamic> json) => NameOfAllah(
        id: json['id'] as int,
        name: json['name'] as String,
        meaning: json['meaning'] as String,
      );
}

class HadithItem {
  final int id;
  final String arabic;

  const HadithItem({required this.id, required this.arabic});

  factory HadithItem.fromJson(Map<String, dynamic> json) => HadithItem(
        id: json['id'] as int,
        arabic: json['arabic'] as String,
      );
}

class HadithChapter {
  final int id;
  final String title;

  const HadithChapter({required this.id, required this.title});

  factory HadithChapter.fromJson(Map<String, dynamic> json) => HadithChapter(
        id: json['id'] as int,
        title: json['title'] as String,
      );
}

class RiyadHadith {
  final int id;
  final int chapterId;
  final String text;

  const RiyadHadith({
    required this.id,
    required this.chapterId,
    required this.text,
  });

  factory RiyadHadith.fromJson(Map<String, dynamic> json) => RiyadHadith(
        id: json['id'] as int,
        chapterId: json['c'] as int,
        text: json['t'] as String,
      );
}

class ProphetStory {
  final int id;
  final String name;
  final String title;
  final String place;
  final String surahs;
  final String summary;
  final List<String> lessons;

  const ProphetStory({
    required this.id,
    required this.name,
    required this.title,
    required this.place,
    required this.surahs,
    required this.summary,
    required this.lessons,
  });

  factory ProphetStory.fromJson(Map<String, dynamic> json) => ProphetStory(
        id: json['id'] as int,
        name: json['name'] as String,
        title: json['title'] as String,
        place: json['place'] as String,
        surahs: json['surahs'] as String,
        summary: json['summary'] as String,
        lessons: (json['lessons'] as List<dynamic>).cast<String>(),
      );
}

class TasbihPreset {
  final String id;
  final String text;
  final int target;
  final bool isCustom;

  const TasbihPreset({
    required this.id,
    required this.text,
    required this.target,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'target': target,
        'isCustom': isCustom,
      };

  factory TasbihPreset.fromJson(Map<String, dynamic> json) => TasbihPreset(
        id: json['id'] as String,
        text: json['text'] as String,
        target: json['target'] as int,
        isCustom: json['isCustom'] == true,
      );
}

class IslamicEventItem {
  final String title;
  final String subtitle;
  final int hijriMonth;
  final int hijriDay;

  const IslamicEventItem({
    required this.title,
    required this.subtitle,
    required this.hijriMonth,
    required this.hijriDay,
  });
}

class ReciterInfo {
  final String id;
  final String nameAr;
  final String styleAr;
  final String baseUrl; // everyayah.com folder

  const ReciterInfo({
    required this.id,
    required this.nameAr,
    required this.styleAr,
    required this.baseUrl,
  });

  String ayahAudioUrl(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return '$baseUrl/$s$a.mp3';
  }
}

enum PrayerMethodOption {
  morocco,
  mwl,
  ummAlQura,
  egyptian,
  karachi,
  dubai,
  qatar,
  kuwait,
  northAmerica,
}

extension PrayerMethodOptionX on PrayerMethodOption {
  String get key => name;
  String get labelAr {
    switch (this) {
      case PrayerMethodOption.morocco:
        return 'وزارة الأوقاف والشؤون الإسلامية (المغرب)';
      case PrayerMethodOption.mwl:
        return 'رابطة العالم الإسلامي';
      case PrayerMethodOption.ummAlQura:
        return 'أم القرى (مكة المكرمة)';
      case PrayerMethodOption.egyptian:
        return 'الهيئة المصرية العامة للمساحة';
      case PrayerMethodOption.karachi:
        return 'جامعة العلوم الإسلامية بكراتشي';
      case PrayerMethodOption.dubai:
        return 'دائرة الشؤون الإسلامية بدبي';
      case PrayerMethodOption.qatar:
        return 'قطر';
      case PrayerMethodOption.kuwait:
        return 'الكويت';
      case PrayerMethodOption.northAmerica:
        return 'الجمعية الإسلامية بأمريكا الشمالية (ISNA)';
    }
  }

  String get shortLabelAr {
    switch (this) {
      case PrayerMethodOption.morocco:
        return 'المغرب (الأوقاف)';
      case PrayerMethodOption.mwl:
        return 'رابطة العالم الإسلامي';
      case PrayerMethodOption.ummAlQura:
        return 'أم القرى';
      case PrayerMethodOption.egyptian:
        return 'الهيئة المصرية';
      case PrayerMethodOption.karachi:
        return 'كراتشي';
      case PrayerMethodOption.dubai:
        return 'دبي';
      case PrayerMethodOption.qatar:
        return 'قطر';
      case PrayerMethodOption.kuwait:
        return 'الكويت';
      case PrayerMethodOption.northAmerica:
        return 'ISNA';
    }
  }
}

class SearchAyahHit {
  final Surah surah;
  final Ayah ayah;
  const SearchAyahHit({required this.surah, required this.ayah});
}

enum AdhanSoundOption {
  alafasy,
  zahrani,
  nafees,
  defaultTone,
  silent,
}

extension AdhanSoundOptionX on AdhanSoundOption {
  String get labelAr {
    switch (this) {
      case AdhanSoundOption.alafasy:
        return 'أذان مشاري راشد العفاسي';
      case AdhanSoundOption.zahrani:
        return 'أذان منصور الزهراني';
      case AdhanSoundOption.nafees:
        return 'أذان أحمد النفيس';
      case AdhanSoundOption.defaultTone:
        return 'نغمة إشعارات الهاتف الافتراضية';
      case AdhanSoundOption.silent:
        return 'صامت (إشعار بدون صوت)';
    }
  }

  String get subtitleAr {
    switch (this) {
      case AdhanSoundOption.alafasy:
        return 'يعمل بدون إنترنت • صوت أذان كامل';
      case AdhanSoundOption.zahrani:
        return 'يعمل بدون إنترنت • صوت أذان كامل';
      case AdhanSoundOption.nafees:
        return 'يعمل بدون إنترنت • صوت أذان كامل';
      case AdhanSoundOption.defaultTone:
        return 'تنبيه قصير بنغمة النظام';
      case AdhanSoundOption.silent:
        return 'إشعار مرئي مع اهتزاز فقط';
    }
  }

  /// Android res/raw resource name (without .mp3 extension).
  String? get rawResName {
    switch (this) {
      case AdhanSoundOption.alafasy:
        return 'adhan_alafasy';
      case AdhanSoundOption.zahrani:
        return 'adhan_zahrani';
      case AdhanSoundOption.nafees:
        return 'adhan_nafees';
      case AdhanSoundOption.defaultTone:
      case AdhanSoundOption.silent:
        return null;
    }
  }

  /// Distinct channel ID per sound because Android 8+ caches channel sounds permanently.
  String get channelId => 'prayer_channel_$name';
  bool get hasAdhanAudio => rawResName != null;
}
