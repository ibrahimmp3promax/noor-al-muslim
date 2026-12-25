import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AdhkarDetailScreen extends StatefulWidget {
  final DhikrCategory category;
  const AdhkarDetailScreen({super.key, required this.category});

  @override
  State<AdhkarDetailScreen> createState() => _AdhkarDetailScreenState();
}

class _AdhkarDetailScreenState extends State<AdhkarDetailScreen> {
  late List<int> _remaining;
  double _fontSize = 21;

  @override
  void initState() {
    super.initState();
    _remaining = widget.category.items.map((e) => e.count).toList();
  }

  void _tapItem(int index) {
    if (_remaining[index] <= 0) return;
    HapticFeedback.lightImpact();
    setState(() {
      _remaining[index]--;
    });
    if (_remaining[index] == 0) {
      HapticFeedback.mediumImpact();
    }
  }

  void _resetAll() {
    setState(() {
      _remaining = widget.category.items.map((e) => e.count).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isFav = state.favoriteAdhkarIds.contains(widget.category.id);
    final completed = _remaining.where((r) => r == 0).length;
    final total = widget.category.items.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category.category,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => state.toggleFavoriteAdhkar(widget.category.id),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.danger : null,
            ),
          ),
          IconButton(
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'إعادة العداد',
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'الإنجاز: $completed من $total',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: context.accentColor,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => setState(
                          () => _fontSize = (_fontSize - 2).clamp(16, 30)),
                      icon: const Icon(Icons.text_decrease_rounded, size: 19),
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      onPressed: () => setState(
                          () => _fontSize = (_fontSize + 2).clamp(16, 30)),
                      icon: const Icon(Icons.text_increase_rounded, size: 19),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: context.cardAltBg,
                    valueColor: AlwaysStoppedAnimation(
                      progress >= 1 ? AppColors.success : AppColors.emerald,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              itemCount: widget.category.items.length,
              itemBuilder: (_, i) {
                final item = widget.category.items[i];
                final rem = _remaining[i];
                final done = rem == 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _tapItem(i),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: done
                            ? (context.isDark
                                ? AppColors.darkCardAlt
                                : AppColors.emeraldSoft)
                            : context.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: done ? AppColors.success : context.borderColor,
                          width: done ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            item.text,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: _fontSize,
                              height: 1.9,
                              color: done
                                  ? context.textMuted
                                  : context.textMain,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: done
                                      ? AppColors.success
                                      : AppColors.emerald,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      done
                                          ? Icons.check_rounded
                                          : Icons.touch_app_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      done
                                          ? 'تم بحمد الله'
                                          : 'المتبقي: $rem / ${item.count}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: item.text));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('تم نسخ الذِّكر')),
                                  );
                                },
                                icon: const Icon(Icons.copy_rounded, size: 19),
                                visualDensity: VisualDensity.compact,
                              ),
                              IconButton(
                                onPressed: () {
                                  SharePlus.instance.share(
                                    ShareParams(
                                      text:
                                          '${item.text}\n\n[${widget.category.category}] — تطبيق نور المسلم',
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.share_rounded, size: 19),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
