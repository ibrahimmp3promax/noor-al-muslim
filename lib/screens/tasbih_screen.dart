import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_patterns.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  static const List<TasbihPreset> _defaultPresets = [
    TasbihPreset(id: 'subhan', text: 'سُبْحَانَ اللَّهِ', target: 33),
    TasbihPreset(id: 'hamd', text: 'الْحَمْدُ لِلَّهِ', target: 33),
    TasbihPreset(id: 'akbar', text: 'اللَّهُ أَكْبَرُ', target: 33),
    TasbihPreset(id: 'tahlil', text: 'لَا إِلَهَ إِلَّا اللَّهُ', target: 100),
    TasbihPreset(id: 'istighfar', text: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ', target: 100),
    TasbihPreset(id: 'salawat', text: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', target: 100),
    TasbihPreset(id: 'hawqala', text: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', target: 33),
    TasbihPreset(id: 'subhan_bihamdih', text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', target: 100),
  ];

  late TasbihPreset _active;
  int _count = 0;
  int _round = 1;
  bool _vibrate = true;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _active = _defaultPresets.first;
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      lowerBound: 0.94,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _increment() {
    final state = context.read<AppState>();
    state.incrementTasbihStats();
    _pulseCtrl.reverse().then((_) => _pulseCtrl.forward());

    setState(() {
      _count++;
      if (_active.target > 0 && _count >= _active.target) {
        if (_vibrate) HapticFeedback.heavyImpact();
        _count = 0;
        _round++;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('تقبّل الله! أتممت ${_active.target} من ${_active.text}'),
              duration: const Duration(seconds: 2),
              backgroundColor: AppColors.emerald,
            ),
          );
      } else {
        if (_vibrate) HapticFeedback.lightImpact();
      }
    });
  }

  void _showAddCustomDialog() {
    final textCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة ذِكر مخصص'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textCtrl,
              decoration: const InputDecoration(labelText: 'نص الذِّكر'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الهدف (0 لمفتوح)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              final t = textCtrl.text.trim();
              if (t.isEmpty) return;
              final tgt = int.tryParse(targetCtrl.text.trim()) ?? 33;
              final preset = TasbihPreset(
                id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                text: t,
                target: tgt.clamp(0, 100000),
                isCustom: true,
              );
              context.read<AppState>().addCustomTasbih(preset);
              setState(() {
                _active = preset;
                _count = 0;
                _round = 1;
              });
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.emerald),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final presets = [..._defaultPresets, ...state.customTasbih];
    final progress = _active.target > 0
        ? (_count / _active.target).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('المسبحة الإلكترونية'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _vibrate = !_vibrate),
            icon: Icon(_vibrate ? Icons.vibration_rounded : Icons.phone_android_rounded),
            tooltip: 'الاهتزاز',
          ),
          IconButton(
            onPressed: _showAddCustomDialog,
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'إضافة ذِكر',
          ),
          IconButton(
            onPressed: () => setState(() {
              _count = 0;
              _round = 1;
            }),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تصفير',
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: _TasbihStat('اليوم', '${state.tasbihToday}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TasbihStat('الجولة', '$_round'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TasbihStat('الإجمالي', '${state.tasbihTotalAllTime}'),
                ),
              ],
            ),
          ),

          // Preset chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: presets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final p = presets[i];
                final selected = p.id == _active.id;
                return ChoiceChip(
                  label: Text(
                    p.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : context.textMain,
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppColors.emerald,
                  backgroundColor: context.cardBg,
                  side: BorderSide(
                    color: selected ? AppColors.gold : context.borderColor,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _active = p;
                      _count = 0;
                      _round = 1;
                    });
                  },
                );
              },
            ),
          ),

          const Spacer(),

          // Active Dhikr Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _active.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1.6,
                color: context.accentColor,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _active.target > 0
                ? 'الهدف: ${_active.target} تسبيحة'
                : 'تسبيح مفتوح',
            style: TextStyle(fontSize: 13, color: context.textMuted),
          ),
          const SizedBox(height: 24),

          // Giant Interactive Counter Button
          GestureDetector(
            onTap: _increment,
            child: ScaleTransition(
              scale: _pulseCtrl,
              child: SizedBox(
                width: 246,
                height: 246,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Progress ring
                    CustomPaint(
                      size: const Size(246, 246),
                      painter: _TasbihRingPainter(
                        progress: progress,
                        trackColor: context.borderColor,
                        fillColor: AppColors.gold,
                      ),
                    ),
                    // Inner Emerald medallion
                    Container(
                      width: 204,
                      height: 204,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            Color(0xFF177049),
                            Color(0xFF0C4129),
                            Color(0xFF07291A),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.65),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.emeraldDark.withValues(alpha: 0.35),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipOval(
                            child: CustomPaint(
                              size: const Size(204, 204),
                              painter: IslamicLatticePainter(
                                color: AppColors.goldLight.withValues(alpha: 0.08),
                                cellSize: 42,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$_count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 64,
                                  fontWeight: FontWeight.w800,
                                  height: 1.0,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'اضغط للتسبيح',
                                style: TextStyle(
                                  color: AppColors.goldLight,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Spacer(),

          // Target selector pills
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final t in const [33, 99, 100, 1000, 0])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(t == 0 ? 'مفتوح' : '$t'),
                      selected: _active.target == t,
                      onSelected: (_) {
                        setState(() {
                          _active = TasbihPreset(
                            id: _active.id,
                            text: _active.text,
                            target: t,
                            isCustom: _active.isCustom,
                          );
                          _count = 0;
                        });
                      },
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

class _TasbihStat extends StatelessWidget {
  final String label;
  final String value;
  const _TasbihStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: context.textMuted)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.accentColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _TasbihRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  const _TasbihRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 8;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    canvas.drawCircle(c, r, trackPaint);

    if (progress > 0) {
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.trackColor != trackColor;
}
