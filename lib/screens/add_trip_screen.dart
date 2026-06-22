import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:travel_planner/providers/trip_provider.dart';

class AddTripScreen extends StatefulWidget {
  final Trip? trip;

  const AddTripScreen({super.key, this.trip});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _nameCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final List<String> _destinations = [];

  late DateTime _startDate;
  late DateTime _endDate;
  String _timeZone = 'Asia/Shanghai';
  String _budgetCurrency = 'CNY';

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
  static const _timeZones = [
    'Asia/Shanghai',
    'Asia/Tokyo',
    'Asia/Seoul',
    'Asia/Bangkok',
    'Asia/Singapore',
    'Europe/London',
    'Europe/Paris',
    'America/New_York',
    'America/Los_Angeles',
  ];

  bool get _isEditing => widget.trip != null;
  bool get _isValid =>
      _nameCtrl.text.trim().isNotEmpty &&
      _nameCtrl.text.trim().length <= 30 &&
      _destinations.isNotEmpty &&
      !_endDate.isBefore(_startDate);

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _startDate = trip?.startDate ?? DateTime.now();
    _endDate = trip?.endDate ?? DateTime.now().add(const Duration(days: 4));
    if (trip != null) {
      _nameCtrl.text = trip.name;
      _destinations.addAll(trip.destinations);
      _timeZone = trip.timeZoneIdentifier;
      _budgetCtrl.text =
          trip.totalBudget == 0 ? '' : trip.totalBudget.toStringAsFixed(0);
      _budgetCurrency = trip.budgetCurrency;
    }
    _nameCtrl.addListener(() => setState(() {}));
    _budgetCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _destinationCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EpicColors.bg,
      appBar: AppBar(title: Text(_isEditing ? '编辑行程' : '新建行程')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            maxLength: 30,
            style: const TextStyle(color: EpicColors.textPrimary),
            cursorColor: EpicColors.neonPurple,
            decoration: const InputDecoration(
              labelText: '旅行名称',
              hintText: '例如：东京 7 日自由行',
              hintStyle: TextStyle(color: EpicColors.textMuted),
              filled: true,
              fillColor: EpicColors.surface,
              counterStyle: TextStyle(color: EpicColors.textMuted),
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
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _destinationCtrl,
                  style: const TextStyle(color: EpicColors.textPrimary),
                  cursorColor: EpicColors.neonPurple,
                  decoration: const InputDecoration(
                    labelText: '目的地',
                    hintText: '城市或地区',
                    hintStyle: TextStyle(color: EpicColors.textMuted),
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
                      borderSide: BorderSide(
                        color: EpicColors.neonPurple,
                        width: 2,
                      ),
                    ),
                    labelStyle: TextStyle(color: EpicColors.textSecondary),
                  ),
                  onSubmitted: (_) => _addDestination(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: _addDestination,
                icon: const Icon(Icons.add),
                label: const Text('添加'),
                style: FilledButton.styleFrom(
                  backgroundColor: EpicColors.neonPurple.withAlpha(40),
                  foregroundColor: EpicColors.neonPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          if (_destinations.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  _destinations.map((destination) {
                    return InputChip(
                      label: Text(
                        destination,
                        style: const TextStyle(color: EpicColors.textPrimary),
                      ),
                      onDeleted:
                          () =>
                              setState(() => _destinations.remove(destination)),
                      backgroundColor: EpicColors.surfaceElevated,
                      deleteIconColor: EpicColors.neonPink,
                      side: BorderSide(
                        color: EpicColors.neonPurple.withAlpha(80),
                      ),
                    );
                  }).toList(),
            ),
          ],
          const SizedBox(height: 20),
          _DateField(
            label: '出发日期',
            date: _startDate,
            onChanged: (date) {
              setState(() {
                _startDate = date;
                if (_endDate.isBefore(_startDate)) _endDate = _startDate;
              });
            },
          ),
          const SizedBox(height: 12),
          _DateField(
            label: '返回日期',
            date: _endDate,
            firstDate: _startDate,
            onChanged: (date) => setState(() => _endDate = date),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value:
                _timeZones.contains(_timeZone) ? _timeZone : _timeZones.first,
            dropdownColor: EpicColors.surfaceElevated,
            style: const TextStyle(color: EpicColors.textPrimary),
            decoration: const InputDecoration(
              labelText: '目的地时区',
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
                _timeZones.map((zone) {
                  return DropdownMenuItem(value: zone, child: Text(zone));
                }).toList(),
            onChanged: (value) => setState(() => _timeZone = value!),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _budgetCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(color: EpicColors.textPrimary),
                  cursorColor: EpicColors.neonPurple,
                  decoration: const InputDecoration(
                    labelText: '总预算',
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
                      borderSide: BorderSide(
                        color: EpicColors.neonPurple,
                        width: 2,
                      ),
                    ),
                    labelStyle: TextStyle(color: EpicColors.textSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  value: _budgetCurrency,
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
                      borderSide: BorderSide(
                        color: EpicColors.neonPurple,
                        width: 2,
                      ),
                    ),
                    labelStyle: TextStyle(color: EpicColors.textSecondary),
                  ),
                  items:
                      _currencies.map((currency) {
                        return DropdownMenuItem(
                          value: currency,
                          child: Text(currency),
                        );
                      }).toList(),
                  onChanged:
                      (value) => setState(() => _budgetCurrency = value!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: _isValid
                  ? EpicColors.accentGradient
                  : const LinearGradient(
                      colors: [EpicColors.surfaceElevated, EpicColors.surfaceElevated],
                    ),
            ),
            child: FilledButton.icon(
              onPressed: _isValid ? _save : null,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? '保存修改' : '创建行程'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: EpicColors.textPrimary,
                disabledBackgroundColor: Colors.transparent,
                disabledForegroundColor: EpicColors.textMuted,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addDestination() {
    final value = _destinationCtrl.text.trim();
    if (value.isEmpty || _destinations.contains(value)) return;
    setState(() {
      _destinations.add(value);
      _destinationCtrl.clear();
    });
  }

  Future<void> _save() async {
    final provider = context.read<TripProvider>();
    final budget = double.tryParse(_budgetCtrl.text.trim()) ?? 0;
    final trip = widget.trip;

    if (trip == null) {
      await provider.addTrip(
        name: _nameCtrl.text,
        destinations: List.of(_destinations),
        startDate: _startDate,
        endDate: _endDate,
        timeZoneIdentifier: _timeZone,
        totalBudget: budget,
        budgetCurrency: _budgetCurrency,
      );
    } else {
      await provider.updateTrip(
        trip.copyWith(
          name: _nameCtrl.text.trim(),
          destinations: List.of(_destinations),
          startDate: _startDate,
          endDate: _endDate,
          timeZoneIdentifier: _timeZone,
          totalBudget: budget,
          budgetCurrency: _budgetCurrency,
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final DateTime? firstDate;
  final ValueChanged<DateTime> onChanged;

  const _DateField({
    required this.label,
    required this.date,
    required this.onChanged,
    this.firstDate,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate:
              firstDate ?? DateTime.now().subtract(const Duration(days: 365)),
          lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: EpicColors.textSecondary),
          suffixIcon: const Icon(Icons.calendar_today, color: EpicColors.textMuted),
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
            borderSide: const BorderSide(color: EpicColors.neonPurple, width: 2),
          ),
        ),
        child: Text(
          DateFormat('yyyy-MM-dd').format(date),
          style: const TextStyle(color: EpicColors.textPrimary),
        ),
      ),
    );
  }
}
