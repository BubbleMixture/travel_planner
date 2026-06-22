import 'package:flutter/material.dart';
import 'package:travel_planner/app.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final _amountCtrl = TextEditingController(text: '100');
  String _fromCurrency = 'CNY';
  String _toCurrency = 'USD';

  static const _currencies = [
    'CNY',
    'USD',
    'EUR',
    'JPY',
    'GBP',
    'HKD',
    'KRW',
    'THB',
    'SGD',
  ];
  static const _currencyNames = {
    'CNY': '人民币',
    'USD': '美元',
    'EUR': '欧元',
    'JPY': '日元',
    'GBP': '英镑',
    'HKD': '港币',
    'KRW': '韩元',
    'THB': '泰铢',
    'SGD': '新加坡元',
  };

  // Offline reference rates using USD as base.
  static const _rates = {
    'CNY': 7.25,
    'USD': 1.0,
    'EUR': 0.92,
    'JPY': 151.5,
    'GBP': 0.79,
    'HKD': 7.82,
    'KRW': 1350.0,
    'THB': 36.5,
    'SGD': 1.35,
  };

  double get _converted {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final fromRate = _rates[_fromCurrency] ?? 1;
    final toRate = _rates[_toCurrency] ?? 1;
    return amount / fromRate * toRate;
  }

  @override
  void initState() {
    super.initState();
    _amountCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EpicColors.bg,
      appBar: AppBar(title: const Text('汇率换算')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [EpicColors.surfaceCard, EpicColors.surface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: EpicColors.border.withAlpha(120),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: EpicColors.neonPurple.withAlpha(15),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _CurrencyInput(
                  label: '从',
                  currency: _fromCurrency,
                  amountCtrl: _amountCtrl,
                  onCurrencyChanged:
                      (value) => setState(() => _fromCurrency = value),
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: EpicColors.neonPurple.withAlpha(80),
                      width: 1,
                    ),
                  ),
                  child: IconButton.filledTonal(
                    tooltip: '互换',
                    onPressed:
                        () => setState(() {
                          final temp = _fromCurrency;
                          _fromCurrency = _toCurrency;
                          _toCurrency = temp;
                        }),
                    icon: const Icon(Icons.swap_vert),
                    style: IconButton.styleFrom(
                      backgroundColor: EpicColors.neonPurple.withAlpha(30),
                      foregroundColor: EpicColors.neonPurple,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _CurrencyResult(currency: _toCurrency, amount: _converted),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _toCurrency,
            dropdownColor: EpicColors.surfaceElevated,
            style: const TextStyle(color: EpicColors.textPrimary),
            decoration: const InputDecoration(
              labelText: '目标币种',
              filled: true,
              fillColor: EpicColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: EpicColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: EpicColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: EpicColors.neonPurple, width: 2),
              ),
              labelStyle: TextStyle(color: EpicColors.textSecondary),
            ),
            items:
                _currencies.map((currency) {
                  return DropdownMenuItem(
                    value: currency,
                    child: Text('$currency ${_currencyNames[currency]}'),
                  );
                }).toList(),
            onChanged: (value) => setState(() => _toCurrency = value!),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  EpicColors.neonBlue.withAlpha(30),
                  EpicColors.neonPurple.withAlpha(20),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: EpicColors.neonBlue.withAlpha(60),
                width: 0.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.offline_bolt_outlined,
                  color: EpicColors.neonBlue,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    '当前使用离线参考汇率。后续可接入免费公开汇率 API，并缓存最近一次结果供境外无网络时使用。',
                    style: TextStyle(color: EpicColors.textSecondary, fontSize: 13),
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

class _CurrencyInput extends StatelessWidget {
  final String label;
  final String currency;
  final TextEditingController amountCtrl;
  final ValueChanged<String> onCurrencyChanged;

  const _CurrencyInput({
    required this.label,
    required this.currency,
    required this.amountCtrl,
    required this.onCurrencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            controller: amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              color: EpicColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
            cursorColor: EpicColors.neonPurple,
            decoration: InputDecoration(
              labelText: label,
              filled: true,
              fillColor: EpicColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EpicColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EpicColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: EpicColors.neonPurple,
                  width: 2,
                ),
              ),
              labelStyle: const TextStyle(color: EpicColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<String>(
            value: currency,
            dropdownColor: EpicColors.surfaceElevated,
            style: const TextStyle(color: EpicColors.textPrimary),
            decoration: const InputDecoration(
              labelText: '币种',
              filled: true,
              fillColor: EpicColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: EpicColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: EpicColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: EpicColors.neonPurple, width: 2),
              ),
              labelStyle: TextStyle(color: EpicColors.textSecondary),
            ),
            items:
                _CurrencyScreenState._currencies.map((item) {
                  return DropdownMenuItem(value: item, child: Text(item));
                }).toList(),
            onChanged: (value) => onCurrencyChanged(value!),
          ),
        ),
      ],
    );
  }
}

class _CurrencyResult extends StatelessWidget {
  final String currency;
  final double amount;

  const _CurrencyResult({required this.currency, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [EpicColors.surfaceElevated, EpicColors.surfaceCard],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: EpicColors.neonCyan.withAlpha(80),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: EpicColors.neonCyan.withAlpha(20),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '换算结果',
            style: TextStyle(color: EpicColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            '$currency ${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: EpicColors.neonCyan,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            _CurrencyScreenState._currencyNames[currency] ?? currency,
            style: const TextStyle(
              color: EpicColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
