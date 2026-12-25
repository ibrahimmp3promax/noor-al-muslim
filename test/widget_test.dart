import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_muslim/data/quran_repository.dart';
import 'package:noor_al_muslim/providers/app_state.dart';
import 'package:noor_al_muslim/widgets/islamic_patterns.dart';

void main() {
  test('toArabicDigits converts western digits accurately', () {
    expect(toArabicDigits(1234567890), '١٢٣٤٥٦٧٨٩٠');
    expect(toArabicDigits(114), '١١٤');
  });

  test('normalizeArabic strips tashkeel and normalizes letters', () {
    expect(
      QuranRepository.normalizeArabic('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'),
      'بسم الله الرحمن الرحيم',
    );
    expect(QuranRepository.normalizeArabic('إِسْلَامُ'), 'اسلام');
  });

  test('AppState computes Casablanca prayer times and Qibla bearing', () {
    final state = AppState();
    final pt = state.getPrayerTimes(DateTime(2026, 12, 24));
    expect(pt.fajr.isBefore(pt.sunrise), isTrue);
    expect(pt.sunrise.isBefore(pt.dhuhr), isTrue);
    expect(pt.dhuhr.isBefore(pt.asr), isTrue);
    expect(pt.asr.isBefore(pt.maghrib), isTrue);
    expect(pt.maghrib.isBefore(pt.isha), isTrue);

    final qibla = state.getQiblaDirection();
    // Casablanca -> Makkah Qibla bearing is roughly 93° - 95° (East-Southeast)
    expect(qibla, greaterThan(85));
    expect(qibla, lessThan(105));
  });
}
