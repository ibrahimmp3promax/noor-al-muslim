import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  String _currency = 'د.م (MAD)';
  bool _goldStandard = true; // true: 85g gold nisab, false: 595g silver nisab

  final _cashCtrl = TextEditingController();
  final _gold24Ctrl = TextEditingController();
  final _gold21Ctrl = TextEditingController();
  final _gold18Ctrl = TextEditingController();
  final _silverCtrl = TextEditingController();
  final _tradeCtrl = TextEditingController();
  final _stocksCtrl = TextEditingController();
  final _debtsCtrl = TextEditingController();
  final _goldPriceCtrl = TextEditingController(text: '900'); // approx MAD/g editable
  final _silverPriceCtrl = TextEditingController(text: '12');

  static const _currencies = [
    ('د.م (MAD)', '900', '12'),
    ('ر.س (SAR)', '340', '4.2'),
    ('ج.م (EGP)', '4300', '55'),
    ('د.ج (DZD)', '12000', '150'),
    ('د.ت (TND)', '280', '3.6'),
    ('€ (EUR)', '85', '1.05'),
    ('\$ (USD)', '92', '1.15'),
  ];

  double _val(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;

  @override
  void dispose() {
    _cashCtrl.dispose();
    _gold24Ctrl.dispose();
    _gold21Ctrl.dispose();
    _gold18Ctrl.dispose();
    _silverCtrl.dispose();
    _tradeCtrl.dispose();
    _stocksCtrl.dispose();
    _debtsCtrl.dispose();
    _goldPriceCtrl.dispose();
    _silverPriceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goldPrice24 = _val(_goldPriceCtrl);
    final silverPrice = _val(_silverPriceCtrl);

    final cash = _val(_cashCtrl);
    final goldValue = _val(_gold24Ctrl) * goldPrice24 +
        _val(_gold21Ctrl) * goldPrice24 * (21 / 24) +
        _val(_gold18Ctrl) * goldPrice24 * (18 / 24);
    final silverValue = _val(_silverCtrl) * silverPrice;
    final trade = _val(_tradeCtrl);
    final stocks = _val(_stocksCtrl);
    final debts = _val(_debtsCtrl);

    final totalAssets = cash + goldValue + silverValue + trade + stocks;
    final netWealth = (totalAssets - debts).clamp(0.0, double.infinity);

    final nisab = _goldStandard ? (85 * goldPrice24) : (595 * silverPrice);
    final dueZakat = netWealth >= nisab && nisab > 0 ? netWealth * 0.025 : 0.0;
    final currencyShort = _currency.split(' ').first;

    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة الزكاة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        children: [
          // Live Result Card
          EmeraldHeroCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                GoldPill(
                  text: netWealth >= nisab && nisab > 0
                      ? 'بلغ المال النصاب — تجب الزكاة'
                      : 'لم يبلغ المال النصاب بعد',
                  icon: netWealth >= nisab && nisab > 0
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
                ),
                const SizedBox(height: 14),
                const Text(
                  'مقدار الزكاة الواجبة (2.5%)',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  '${dueZakat.toStringAsFixed(2)} $currencyShort',
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MiniMetric('صافي الثروة', '${netWealth.toStringAsFixed(0)} $currencyShort'),
                    _MiniMetric(
                      _goldStandard ? 'نصاب الذهب (85غ)' : 'نصاب الفضة (595غ)',
                      '${nisab.toStringAsFixed(0)} $currencyShort',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Currency & Nisab Standard
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: _currency,
                  decoration: const InputDecoration(labelText: 'العملة'),
                  items: [
                    for (final c in _currencies)
                      DropdownMenuItem(value: c.$1, child: Text(c.$1)),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    final found = _currencies.firstWhere((c) => c.$1 == val);
                    setState(() {
                      _currency = val;
                      _goldPriceCtrl.text = found.$2;
                      _silverPriceCtrl.text = found.$3;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _inputField(_goldPriceCtrl, 'سعر غرام الذهب (24)'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _inputField(_silverPriceCtrl, 'سعر غرام الفضة'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('معيار الذهب (85غ)')),
                    ButtonSegment(value: false, label: Text('معيار الفضة (595غ)')),
                  ],
                  selected: {_goldStandard},
                  onSelectionChanged: (s) => setState(() => _goldStandard = s.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Assets Input Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'الأموال والأصول الخاضعة للزكاة',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _inputField(_cashCtrl, 'النقد والمدخرات البنكية ($currencyShort)'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _inputField(_gold24Ctrl, 'ذهب عيار 24 (غ)')),
                    const SizedBox(width: 8),
                    Expanded(child: _inputField(_gold21Ctrl, 'ذهب عيار 21 (غ)')),
                    const SizedBox(width: 8),
                    Expanded(child: _inputField(_gold18Ctrl, 'ذهب عيار 18 (غ)')),
                  ],
                ),
                const SizedBox(height: 10),
                _inputField(_silverCtrl, 'الفضة (بالغرام)'),
                const SizedBox(height: 10),
                _inputField(_tradeCtrl, 'عروض التجارة والبضائع ($currencyShort)'),
                const SizedBox(height: 10),
                _inputField(_stocksCtrl, 'الأسهم والاستثمارات ($currencyShort)'),
                const SizedBox(height: 10),
                _inputField(_debtsCtrl, 'الديون المستحقة عليك (تُخصم)'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'ملاحظة: هذه الحاسبة تقديرية استرشادية. يُرجى تحديث سعر غرام الذهب والفضة وفق السعر اليومي في بلدك، ومراجعة أهل العلم في المسائل الخاصة (كما يجب مرور حول هجري كامل على بلوغ النصاب).',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: context.textMuted, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _inputField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        hintText: '0',
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  const _MiniMetric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
