import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';

class QuranRepository {
  static final QuranRepository instance = QuranRepository._();
  QuranRepository._();

  List<Surah>? _surahs;
  List<List<String>>? _tafsir;
  List<List<String>>? _normalizedAyahs;

  static final RegExp _tashkeelRegex = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0640]',
  );

  static String normalizeArabic(String input) {
    var s = input.replaceAll(_tashkeelRegex, '');
    s = s.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
    s = s.replaceAll('ى', 'ي').replaceAll('ة', 'ه').replaceAll('ؤ', 'و').replaceAll('ئ', 'ي');
    return s.trim();
  }

  Future<List<Surah>> getSurahs() async {
    if (_surahs != null) return _surahs!;
    final raw = await rootBundle.loadString('assets/data/quran.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _surahs = list.map((e) => Surah.fromJson(e as Map<String, dynamic>)).toList();
    return _surahs!;
  }

  Future<Surah> getSurah(int number) async {
    final all = await getSurahs();
    return all[(number - 1).clamp(0, all.length - 1)];
  }

  Future<List<List<String>>> _getTafsir() async {
    if (_tafsir != null) return _tafsir!;
    final raw = await rootBundle.loadString('assets/data/tafsir_muyassar.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _tafsir = list
        .map((s) => (s as List<dynamic>).map((e) => e as String).toList())
        .toList();
    return _tafsir!;
  }

  Future<String> getAyahTafsir(int surahNumber, int ayahNumber) async {
    final tafsir = await _getTafsir();
    final sIdx = (surahNumber - 1).clamp(0, tafsir.length - 1);
    final aIdx = (ayahNumber - 1).clamp(0, tafsir[sIdx].length - 1);
    return tafsir[sIdx][aIdx];
  }

  Future<List<SearchAyahHit>> searchAyahs(String query, {int limit = 60}) async {
    final q = normalizeArabic(query);
    if (q.length < 2) return [];
    final surahs = await getSurahs();
    _normalizedAyahs ??= surahs
        .map((s) => s.ayahs.map((a) => normalizeArabic(a.text)).toList())
        .toList();

    final hits = <SearchAyahHit>[];
    for (var si = 0; si < surahs.length; si++) {
      final surah = surahs[si];
      final normList = _normalizedAyahs![si];
      for (var ai = 0; ai < normList.length; ai++) {
        if (normList[ai].contains(q)) {
          hits.add(SearchAyahHit(surah: surah, ayah: surah.ayahs[ai]));
          if (hits.length >= limit) return hits;
        }
      }
    }
    return hits;
  }

  /// Returns a curated inspiring ayah for the day (deterministic by day of year).
  Future<SearchAyahHit> getDailyAyah(DateTime date) async {
    const picks = [
      (2, 286), // لا يكلف الله نفسا إلا وسعها
      (94, 5), // فإن مع العسر يسرا
      (13, 28), // ألا بذكر الله تطمئن القلوب
      (2, 152), // فاذكروني أذكركم
      (65, 3), // ومن يتوكل على الله فهو حسبه
      (39, 53), // لا تقنطوا من رحمة الله
      (3, 139), // ولا تهنوا ولا تحزنوا
      (40, 60), // ادعوني أستجب لكم
      (14, 7), // لئن شكرتم لأزيدنكم
      (2, 186), // فإني قريب
      (57, 4), // وهو معكم أين ما كنتم
      (16, 97), // من عمل صالحا
      (24, 35), // الله نور السماوات والأرض
      (3, 159), // فتوكل على الله
      (20, 46), // إنني معكما أسمع وأرى
    ];
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final pick = picks[dayOfYear % picks.length];
    final surah = await getSurah(pick.$1);
    final ayah = surah.ayahs[pick.$2 - 1];
    return SearchAyahHit(surah: surah, ayah: ayah);
  }
}
