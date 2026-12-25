import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';

class IslamicRepository {
  static final IslamicRepository instance = IslamicRepository._();
  IslamicRepository._();

  List<DhikrCategory>? _adhkar;
  List<NameOfAllah>? _names;
  List<HadithItem>? _hadiths;
  List<HadithItem>? _qudsiHadiths;
  List<ProphetStory>? _prophets;
  ({List<HadithChapter> chapters, List<RiyadHadith> hadiths})? _riyad;

  Future<List<DhikrCategory>> getAdhkar() async {
    if (_adhkar != null) return _adhkar!;
    final raw = await rootBundle.loadString('assets/data/adhkar.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _adhkar = list
        .map((e) => DhikrCategory.fromJson(e as Map<String, dynamic>))
        .toList();
    return _adhkar!;
  }

  Future<List<NameOfAllah>> getNamesOfAllah() async {
    if (_names != null) return _names!;
    final raw = await rootBundle.loadString('assets/data/names_of_allah.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _names = list
        .map((e) => NameOfAllah.fromJson(e as Map<String, dynamic>))
        .toList();
    return _names!;
  }

  Future<List<HadithItem>> getNawawiHadiths() async {
    if (_hadiths != null) return _hadiths!;
    final raw = await rootBundle.loadString('assets/data/nawawi40.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _hadiths = list
        .map((e) => HadithItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return _hadiths!;
  }

  Future<List<HadithItem>> getQudsiHadiths() async {
    if (_qudsiHadiths != null) return _qudsiHadiths!;
    final raw = await rootBundle.loadString('assets/data/qudsi40.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _qudsiHadiths = list
        .map((e) => HadithItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return _qudsiHadiths!;
  }

  Future<List<ProphetStory>> getProphetsStories() async {
    if (_prophets != null) return _prophets!;
    final raw = await rootBundle.loadString('assets/data/prophets_stories.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _prophets = list
        .map((e) => ProphetStory.fromJson(e as Map<String, dynamic>))
        .toList();
    return _prophets!;
  }

  Future<({List<HadithChapter> chapters, List<RiyadHadith> hadiths})>
      getRiyadData() async {
    if (_riyad != null) return _riyad!;
    final raw = await rootBundle.loadString('assets/data/riyad_assalihin.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final chapters = (map['chapters'] as List<dynamic>)
        .map((e) => HadithChapter.fromJson(e as Map<String, dynamic>))
        .toList();
    final hadiths = (map['hadiths'] as List<dynamic>)
        .map((e) => RiyadHadith.fromJson(e as Map<String, dynamic>))
        .toList();
    _riyad = (chapters: chapters, hadiths: hadiths);
    return _riyad!;
  }

  static const List<Map<String, String>> dailyDhikrPool = [
    {
      'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
      'virtue': 'كلمتان خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن.',
    },
    {
      'text': 'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
      'virtue': 'دعوة ذي النون، ما دعا بها مسلم في شيء قط إلا استجاب الله له.',
    },
    {
      'text': 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
      'virtue': 'من قالها غُفرت ذنوبه وإن كان قد فرّ من الزحف.',
    },
    {
      'text': 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
      'virtue': 'من صلى عليَّ صلاة صلى الله عليه بها عشراً.',
    },
    {
      'text': 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      'virtue': 'كنز من كنوز الجنة.',
    },
    {
      'text': 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
      'virtue': 'تفويض الأمر إلى الله وكفايته لعباده المتوكلين.',
    },
    {
      'text': 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
      'virtue': 'من قالها حين يصبح وحين يمسي كان حقاً على الله أن يرضيه.',
    },
  ];

  Map<String, String> getDailyDhikr(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    return dailyDhikrPool[dayOfYear % dailyDhikrPool.length];
  }
}
