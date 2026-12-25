import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../data/cities_data.dart';
import '../models/models.dart';

class QuranAudioService extends ChangeNotifier {
  static final QuranAudioService instance = QuranAudioService._();
  QuranAudioService._() {
    _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isBuffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      if (state.processingState == ProcessingState.completed) {
        _handleCompleted();
      }
      notifyListeners();
    });
    _adhanPlayer.playerStateStream.listen((state) {
      _isPlayingAdhan = state.playing &&
          state.processingState != ProcessingState.completed &&
          state.processingState != ProcessingState.idle;
      if (state.processingState == ProcessingState.completed) {
        _playingAdhanOption = null;
        _isPlayingAdhan = false;
      }
      notifyListeners();
    });
  }

  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _adhanPlayer = AudioPlayer();

  bool _isPlaying = false;
  bool _isBuffering = false;
  int? _currentSurah;
  String? _currentSurahName;
  int? _currentAyah;
  int? _totalAyahs;
  ReciterInfo _reciter = kReciters.first;
  String? _lastError;
  bool _autoAdvance = true;

  bool _isPlayingAdhan = false;
  AdhanSoundOption? _playingAdhanOption;

  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering;
  int? get currentSurah => _currentSurah;
  String? get currentSurahName => _currentSurahName;
  int? get currentAyah => _currentAyah;
  int? get totalAyahs => _totalAyahs;
  ReciterInfo get reciter => _reciter;
  String? get lastError => _lastError;
  bool get hasActiveTrack => _currentSurah != null && _currentAyah != null;
  bool get autoAdvance => _autoAdvance;
  bool get isPlayingAdhan => _isPlayingAdhan;
  AdhanSoundOption? get playingAdhanOption => _playingAdhanOption;

  Future<void> toggleAdhanPreview(AdhanSoundOption option) async {
    final resName = option.rawResName;
    if (resName == null) return;

    if (_isPlayingAdhan && _playingAdhanOption == option) {
      await stopAdhanPreview();
      return;
    }

    try {
      if (_isPlaying) await _player.pause();
      await _adhanPlayer.stop();
      _playingAdhanOption = option;
      _isPlayingAdhan = true;
      notifyListeners();
      final uri = Uri.parse('android.resource://com.nooralmuslim.app/raw/$resName');
      await _adhanPlayer.setAudioSource(AudioSource.uri(uri));
      await _adhanPlayer.play();
    } catch (e) {
      debugPrint('Adhan preview error: $e');
      _playingAdhanOption = null;
      _isPlayingAdhan = false;
      notifyListeners();
    }
  }

  Future<void> stopAdhanPreview() async {
    await _adhanPlayer.stop();
    _playingAdhanOption = null;
    _isPlayingAdhan = false;
    notifyListeners();
  }

  void setReciter(ReciterInfo reciter) {
    _reciter = reciter;
    notifyListeners();
    if (hasActiveTrack && _isPlaying) {
      playAyah(
        surahNumber: _currentSurah!,
        surahName: _currentSurahName ?? '',
        ayahNumber: _currentAyah!,
        totalAyahs: _totalAyahs ?? 7,
      );
    }
  }

  void setAutoAdvance(bool value) {
    _autoAdvance = value;
    notifyListeners();
  }

  Future<void> playAyah({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int totalAyahs,
  }) async {
    if (_isPlayingAdhan) await stopAdhanPreview();
    _lastError = null;
    _currentSurah = surahNumber;
    _currentSurahName = surahName;
    _currentAyah = ayahNumber;
    _totalAyahs = totalAyahs;
    notifyListeners();
    try {
      final url = _reciter.ayahAudioUrl(surahNumber, ayahNumber);
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      _lastError = 'تعذر تشغيل التلاوة — تحقق من الاتصال بالإنترنت';
      _isPlaying = false;
      _isBuffering = false;
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (!hasActiveTrack) return;
    if (_isPlaying) {
      await _player.pause();
    } else {
      if (_isPlayingAdhan) await stopAdhanPreview();
      await _player.play();
    }
  }

  Future<void> playNext() async {
    if (!hasActiveTrack || _totalAyahs == null) return;
    if (_currentAyah! < _totalAyahs!) {
      await playAyah(
        surahNumber: _currentSurah!,
        surahName: _currentSurahName ?? '',
        ayahNumber: _currentAyah! + 1,
        totalAyahs: _totalAyahs!,
      );
    }
  }

  Future<void> playPrevious() async {
    if (!hasActiveTrack || _totalAyahs == null) return;
    if (_currentAyah! > 1) {
      await playAyah(
        surahNumber: _currentSurah!,
        surahName: _currentSurahName ?? '',
        ayahNumber: _currentAyah! - 1,
        totalAyahs: _totalAyahs!,
      );
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _currentSurah = null;
    _currentAyah = null;
    _currentSurahName = null;
    _isPlaying = false;
    _isBuffering = false;
    _lastError = null;
    notifyListeners();
  }

  void _handleCompleted() {
    if (_autoAdvance &&
        _currentSurah != null &&
        _currentAyah != null &&
        _totalAyahs != null &&
        _currentAyah! < _totalAyahs!) {
      playNext();
    } else {
      _isPlaying = false;
      notifyListeners();
    }
  }
}
