import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/cities_data.dart';
import '../data/quran_repository.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_patterns.dart';

class SurahReaderScreen extends StatefulWidget {
  final int surahNumber;
  final int initialAyah;

  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialAyah = 1,
  });

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  late int _surahNumber;
  Surah? _surah;
  bool _loading = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.surahNumber;
    _loadSurah(_surahNumber, saveLastRead: true, targetAyah: widget.initialAyah);
  }

  Future<void> _loadSurah(
    int number, {
    bool saveLastRead = true,
    int targetAyah = 1,
  }) async {
    setState(() => _loading = true);
    final s = await QuranRepository.instance.getSurah(number);
    if (!mounted) return;
    setState(() {
      _surahNumber = number;
      _surah = s;
      _loading = false;
    });
    if (saveLastRead && s.ayahs.isNotEmpty) {
      final a = s.ayahs[(targetAyah - 1).clamp(0, s.ayahs.length - 1)];
      context.read<AppState>().saveLastRead(
            surahNumber: s.number,
            surahName: s.name,
            ayahNumber: a.numberInSurah,
            page: a.page,
          );
    }
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _showReciterSheet() {
    final audio = context.read<QuranAudioService>();
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'اختر القارئ (يتطلب اتصالاً بالإنترنت)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (final r in kReciters)
              RadioListTile<String>(
                value: r.id,
                groupValue: audio.reciter.id,
                activeColor: context.accentColor,
                title: Text(r.nameAr, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(r.styleAr),
                onChanged: (_) {
                  audio.setReciter(r);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAyahSheet(Surah surah, Ayah ayah) {
    final state = context.read<AppState>();
    final audio = context.read<QuranAudioService>();
    state.saveLastRead(
      surahNumber: surah.number,
      surahName: surah.name,
      ayahNumber: ayah.numberInSurah,
      page: ayah.page,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => _AyahDetailSheet(
        surah: surah,
        ayah: ayah,
        onPlay: () {
          Navigator.pop(context);
          audio.playAyah(
            surahNumber: surah.number,
            surahName: surah.name,
            ayahNumber: ayah.numberInSurah,
            totalAyahs: surah.ayahs.length,
          );
        },
      ),
    );
  }

  void _showFontSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Consumer<AppState>(
        builder: (context, state, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'إعدادات العرض',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text('حجم الخط', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text('${state.quranFontSize.toInt()}', style: TextStyle(color: context.accentColor, fontWeight: FontWeight.w700)),
                  ],
                ),
                Slider(
                  value: state.quranFontSize,
                  min: 18,
                  max: 40,
                  divisions: 22,
                  activeColor: context.accentColor,
                  onChanged: state.setQuranFontSize,
                ),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('وضع المصحف'), icon: Icon(Icons.menu_book_rounded)),
                    ButtonSegment(value: false, label: Text('وضع الآيات'), icon: Icon(Icons.view_agenda_outlined)),
                  ],
                  selected: {state.mushafMode},
                  onSelectionChanged: (s) => state.setMushafMode(s.first),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final audio = context.watch<QuranAudioService>();
    final bgColor = context.isDark ? AppColors.mushafDarkBg : AppColors.mushafLightBg;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: _surah == null
            ? const Text('القرآن الكريم')
            : Column(
                children: [
                  Text(
                    _surah!.name,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${_surah!.revelationLabel} • ${_surah!.ayahs.length} آية • جزء ${toArabicDigits(_surah!.firstJuz)}',
                    style: TextStyle(fontSize: 11, color: context.textMuted),
                  ),
                ],
              ),
        actions: [
          IconButton(
            onPressed: _showReciterSheet,
            icon: const Icon(Icons.record_voice_over_outlined),
            tooltip: 'القارئ',
          ),
          IconButton(
            onPressed: () {
              if (_surah != null) {
                audio.playAyah(
                  surahNumber: _surah!.number,
                  surahName: _surah!.name,
                  ayahNumber: 1,
                  totalAyahs: _surah!.ayahs.length,
                );
              }
            },
            icon: Icon(
              audio.currentSurah == _surahNumber && audio.isPlaying
                  ? Icons.pause_circle_outline_rounded
                  : Icons.play_circle_outline_rounded,
              color: context.accentColor,
            ),
            tooltip: 'استماع للسورة',
          ),
          IconButton(
            onPressed: _showFontSettings,
            icon: const Icon(Icons.text_fields_rounded),
            tooltip: 'الخط والعرض',
          ),
        ],
      ),
      body: _loading || _surah == null
          ? Center(child: CircularProgressIndicator(color: context.accentColor))
          : ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
              children: [
                // Ornamental Surah Banner
                _SurahHeaderBanner(surah: _surah!),
                const SizedBox(height: 16),

                // Bismillah for all surahs except Al-Fatihah (1) and At-Tawbah (9)
                if (_surah!.number != 1 && _surah!.number != 9) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: state.quranFontSize + 2,
                        fontWeight: FontWeight.w700,
                        color: context.accentColor,
                        height: 1.8,
                      ),
                    ),
                  ),
                  const IslamicDivider(),
                  const SizedBox(height: 14),
                ],

                if (state.mushafMode)
                  _buildMushafContinuous(context, _surah!, state, audio)
                else
                  _buildVerseCards(context, _surah!, state, audio),

                const SizedBox(height: 24),
                const IslamicDivider(),
                const SizedBox(height: 14),

                // Prev / Next Surah navigation
                Row(
                  children: [
                    if (_surah!.number > 1)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _loadSurah(_surah!.number - 1),
                          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: const Text('السورة السابقة'),
                        ),
                      ),
                    if (_surah!.number > 1 && _surah!.number < 114)
                      const SizedBox(width: 12),
                    if (_surah!.number < 114)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _loadSurah(_surah!.number + 1),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: const Text('السورة التالية'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildMushafContinuous(
    BuildContext context,
    Surah surah,
    AppState state,
    QuranAudioService audio,
  ) {
    final spans = <InlineSpan>[];
    for (final a in surah.ayahs) {
      final isPlayingThis =
          audio.currentSurah == surah.number && audio.currentAyah == a.numberInSurah;
      final isBookmarked = state.isBookmarked(surah.number, a.numberInSurah);

      spans.add(
        TextSpan(
          text: '${a.text} ',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: state.quranFontSize,
            height: 2.05,
            color: context.textMain,
            backgroundColor: isPlayingThis
                ? AppColors.gold.withValues(alpha: 0.25)
                : (isBookmarked
                    ? AppColors.emerald.withValues(alpha: 0.12)
                    : null),
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _showAyahSheet(surah, a),
        ),
      );
      spans.add(
        TextSpan(
          text: '﴿${toArabicDigits(a.numberInSurah)}﴾ ',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: state.quranFontSize * 0.82,
            fontWeight: FontWeight.w700,
            color: isBookmarked ? AppColors.gold : context.accentColor,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _showAyahSheet(surah, a),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: context.isDark ? AppColors.darkSurface : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.40),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            text: TextSpan(children: spans),
          ),
          const SizedBox(height: 10),
          Text(
            'اضغط على أي آية لعرض التفسير الميسر أو الاستماع أو حفظ علامة مرجعية',
            style: TextStyle(fontSize: 11.5, color: context.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildVerseCards(
    BuildContext context,
    Surah surah,
    AppState state,
    QuranAudioService audio,
  ) {
    return Column(
      children: [
        for (final a in surah.ayahs)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: audio.currentSurah == surah.number &&
                      audio.currentAyah == a.numberInSurah
                  ? AppColors.gold.withValues(alpha: 0.14)
                  : context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: state.isBookmarked(surah.number, a.numberInSurah)
                    ? AppColors.gold
                    : context.borderColor,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    RubElHizbBadge(
                      label: toArabicDigits(a.numberInSurah),
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'جزء ${a.juz} • ص ${a.page}',
                      style: TextStyle(fontSize: 11.5, color: context.textMuted),
                    ),
                    if (a.sajda) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.goldSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'سجدة',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.goldDark,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    IconButton(
                      onPressed: () => audio.playAyah(
                        surahNumber: surah.number,
                        surahName: surah.name,
                        ayahNumber: a.numberInSurah,
                        totalAyahs: surah.ayahs.length,
                      ),
                      icon: Icon(Icons.play_arrow_rounded, color: context.accentColor),
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      onPressed: () => state.toggleBookmark(
                        QuranBookmark(
                          surahNumber: surah.number,
                          surahName: surah.name,
                          ayahNumber: a.numberInSurah,
                          ayahSnippet: a.text,
                          savedAtMs: DateTime.now().millisecondsSinceEpoch,
                        ),
                      ),
                      icon: Icon(
                        state.isBookmarked(surah.number, a.numberInSurah)
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: AppColors.gold,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => _showAyahSheet(surah, a),
                  child: Text(
                    a.text,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: state.quranFontSize,
                      height: 1.95,
                      color: context.textMain,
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

class _SurahHeaderBanner extends StatelessWidget {
  final Surah surah;
  const _SurahHeaderBanner({required this.surah});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF146340), Color(0xFF0A3A24)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: 1.4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              const Text('نوعها', style: TextStyle(color: Colors.white60, fontSize: 10.5)),
              Text(
                surah.revelationLabel,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Column(
            children: [
              Text(
                surah.name,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                surah.englishName,
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ],
          ),
          Column(
            children: [
              const Text('آياتها', style: TextStyle(color: Colors.white60, fontSize: 10.5)),
              Text(
                toArabicDigits(surah.ayahs.length),
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AyahDetailSheet extends StatefulWidget {
  final Surah surah;
  final Ayah ayah;
  final VoidCallback onPlay;

  const _AyahDetailSheet({
    required this.surah,
    required this.ayah,
    required this.onPlay,
  });

  @override
  State<_AyahDetailSheet> createState() => _AyahDetailSheetState();
}

class _AyahDetailSheetState extends State<_AyahDetailSheet> {
  String? _tafsir;
  bool _loadingTafsir = true;

  @override
  void initState() {
    super.initState();
    _loadTafsir();
  }

  Future<void> _loadTafsir() async {
    final t = await QuranRepository.instance
        .getAyahTafsir(widget.surah.number, widget.ayah.numberInSurah);
    if (mounted) {
      setState(() {
        _tafsir = t;
        _loadingTafsir = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bookmarked =
        state.isBookmarked(widget.surah.number, widget.ayah.numberInSurah);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.borderColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${widget.surah.name} — الآية ${toArabicDigits(widget.ayah.numberInSurah)}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.accentColor,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardAltBg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '﴿ ${widget.ayah.text} ﴾',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 23,
                height: 1.9,
                color: context.textMain,
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Action Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SheetAction(
                icon: Icons.play_arrow_rounded,
                label: 'استماع',
                onTap: widget.onPlay,
              ),
              _SheetAction(
                icon: bookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                label: bookmarked ? 'محفوظة' : 'علامة',
                onTap: () {
                  state.toggleBookmark(
                    QuranBookmark(
                      surahNumber: widget.surah.number,
                      surahName: widget.surah.name,
                      ayahNumber: widget.ayah.numberInSurah,
                      ayahSnippet: widget.ayah.text,
                      savedAtMs: DateTime.now().millisecondsSinceEpoch,
                    ),
                  );
                },
              ),
              _SheetAction(
                icon: Icons.copy_rounded,
                label: 'نسخ',
                onTap: () {
                  final txt =
                      '﴿${widget.ayah.text}﴾\n[${widget.surah.name} : ${widget.ayah.numberInSurah}]';
                  Clipboard.setData(ClipboardData(text: txt));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ الآية الكريمة')),
                  );
                },
              ),
              _SheetAction(
                icon: Icons.share_rounded,
                label: 'مشاركة',
                onTap: () {
                  final txt =
                      '﴿${widget.ayah.text}﴾\n[${widget.surah.name} : ${widget.ayah.numberInSurah}]\n${_tafsir != null ? '\nالتفسير الميسر:\n$_tafsir\n' : ''}\n— تطبيق نور المسلم';
                  SharePlus.instance.share(ShareParams(text: txt));
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          const IslamicDivider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.auto_stories_outlined, color: context.accentColor, size: 19),
              const SizedBox(width: 8),
              const Text(
                'التفسير الميسر (يعمل بدون إنترنت)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_loadingTafsir)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else
            Text(
              _tafsir ?? 'لا يوجد تفسير متاح.',
              style: TextStyle(
                fontSize: 15.5,
                height: 1.85,
                color: context.textMain,
              ),
            ),
        ],
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.cardAltBg,
                shape: BoxShape.circle,
                border: Border.all(color: context.borderColor),
              ),
              child: Icon(icon, color: context.accentColor),
            ),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
