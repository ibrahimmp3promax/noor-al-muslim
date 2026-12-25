import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import 'adhkar_screen.dart';
import 'home_screen.dart';
import 'more_screen.dart';
import 'prayer_screen.dart';
import 'quran_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _navigateTo(int tabIndex) {
    setState(() => _index = tabIndex.clamp(0, 4));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onSelectTab: _navigateTo),
      const QuranScreen(),
      const PrayerScreen(),
      const AdhkarScreen(),
      const MoreScreen(),
    ];

    final audio = context.watch<QuranAudioService>();

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: screens,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (audio.hasActiveTrack) _MiniAudioBar(audio: audio),
          Container(
            decoration: BoxDecoration(
              color: context.cardBg,
              border: Border(
                top: BorderSide(color: context.borderColor, width: 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _navigateTo,
              height: 68,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'الرئيسية',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'القرآن',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mosque_outlined),
                  selectedIcon: Icon(Icons.mosque_rounded),
                  label: 'الصلاة',
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome_rounded),
                  label: 'الأذكار',
                ),
                NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: 'المزيد',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniAudioBar extends StatelessWidget {
  final QuranAudioService audio;
  const _MiniAudioBar({required this.audio});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.emeraldDark,
        border: Border(
          top: BorderSide(color: AppColors.gold.withValues(alpha: 0.4), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.graphic_eq_rounded,
              color: AppColors.goldLight,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${audio.currentSurahName ?? ''} — آية ${audio.currentAyah ?? 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  audio.lastError ?? audio.reciter.nameAr,
                  style: TextStyle(
                    color: audio.lastError != null
                        ? Colors.amber.shade200
                        : Colors.white70,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: audio.playPrevious,
            icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 22),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: audio.togglePlayPause,
            icon: audio.isBuffering
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.goldLight,
                    ),
                  )
                : Icon(
                    audio.isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_filled_rounded,
                    color: AppColors.goldLight,
                    size: 30,
                  ),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: audio.playNext,
            icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 22),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: audio.stop,
            icon: const Icon(Icons.close_rounded, color: Colors.white60, size: 20),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
