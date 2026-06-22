import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/models/budget_item.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:travel_planner/providers/trip_detail_provider.dart';

class BudgetTab extends StatelessWidget {
  final Trip trip;

  const BudgetTab({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Consumer<TripDetailProvider>(
      builder: (context, provider, _) {
        final spent = provider.totalSpent;
        final remaining = trip.totalBudget - spent;
        final progress =
            trip.totalBudget <= 0
                ? 0.0
                : (spent / trip.totalBudget).clamp(0.0, 1.0);

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _BudgetOverview(
                  trip: trip,
                  spent: spent,
                  remaining: remaining,
                  progress: progress,
                ),
                const SizedBox(height: 16),
                if (provider.budgetByCategory.isNotEmpty) ...[
                  _CategoryStats(
                    stats: provider.budgetByCategory,
                    totalSpent: spent,
                    currency: trip.budgetCurrency,
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    const Text(
                      '支出明细',
                      style: TextStyle(
                        color: EpicColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${provider.budgetItems.length} 笔',
                      style: const TextStyle(
                        color: EpicColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (provider.budgetItems.isEmpty)
                  const _EmptyBudget()
                else
                  ...provider.budgetItems.map((item) => _BudgetRow(item: item)),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: EpicColors.neonPurple.withAlpha(80),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: FloatingActionButton.extended(
                  onPressed: () => _showAddBudgetSheet(context, trip),
                  icon: const Icon(Icons.add),
                  label: const Text('记账'),
                  backgroundColor: EpicColors.neonPurple,
                  foregroundColor: EpicColors.textPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BudgetOverview extends StatelessWidget {
  final Trip trip;
  final double spent;
  final double remaining;
  final double progress;

  const _BudgetOverview({
    required this.trip,
    required this.spent,
    required this.remaining,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Row(
            children: [
              _BudgetNumber(
                label: '总预算',
                value:
                    '${trip.budgetCurrency} ${trip.totalBudget.toStringAsFixed(0)}',
              ),
              const Spacer(),
              _BudgetNumber(
                label: remaining < 0 ? '已超支' : '剩余',
                value:
                    '${trip.budgetCurrency} ${remaining.abs().toStringAsFixed(0)}',
                alignEnd: true,
                color:
                    remaining < 0 ? EpicColors.neonPink : EpicColors.neonCyan,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 14,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: EpicColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: remaining < 0
                            ? const LinearGradient(
                                colors: [
                                  EpicColors.neonPink,
                                  EpicColors.neonPurple,
                                ],
                              )
                            : EpicColors.accentHorizontal,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '已花 ${trip.budgetCurrency} ${spent.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: EpicColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: EpicColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetNumber extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;
  final Color? color;

  const _BudgetNumber({
    required this.label,
    required this.value,
    this.alignEnd = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: EpicColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color ?? EpicColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CategoryStats extends StatelessWidget {
  final Map<BudgetCategory, double> stats;
  final double totalSpent;
  final String currency;

  const _CategoryStats({
    required this.stats,
    required this.totalSpent,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final entries =
        stats.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Container(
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '分类统计',
            style: TextStyle(
              color: EpicColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          ...entries.map((entry) {
            final percent = totalSpent == 0 ? 0 : entry.value / totalSpent;
            final catColor = _categoryColor(entry.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: catColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(entry.key.icon, size: 18, color: catColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key.label,
                          style: const TextStyle(
                            color: EpicColors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: SizedBox(
                            height: 4,
                            child: Stack(
                              children: [
                                Container(color: EpicColors.surfaceElevated),
                                FractionallySizedBox(
                                  widthFactor: percent.toDouble(),
                                  child: Container(color: catColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$currency ${entry.value.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: EpicColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${(percent * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: EpicColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _categoryColor(BudgetCategory category) {
    switch (category) {
      case BudgetCategory.transportation:
        return EpicColors.neonBlue;
      case BudgetCategory.accommodation:
        return EpicColors.neonPurple;
      case BudgetCategory.dining:
        return const Color(0xFFFF9100);
      case BudgetCategory.tickets:
        return const Color(0xFF00E676);
      case BudgetCategory.shopping:
        return EpicColors.neonPink;
      case BudgetCategory.other:
        return EpicColors.textMuted;
    }
  }
}

class _BudgetRow extends StatelessWidget {
  final BudgetItem item;

  const _BudgetRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TripDetailProvider>();
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: EpicColors.neonPink.withAlpha(30),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: EpicColors.neonPink),
      ),
      onDismissed: (_) => provider.deleteBudgetItem(item.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [EpicColors.surfaceCard, EpicColors.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: EpicColors.border.withAlpha(100),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _categoryColor(item.category).withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                item.category.icon,
                size: 18,
                color: _categoryColor(item.category),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      color: EpicColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.category.label} \u00b7 ${DateFormat('MM/dd').format(item.date)}'
                    '${item.notes == null ? '' : ' \u00b7 ${item.notes}'}',
                    style: const TextStyle(
                      color: EpicColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${item.currency} ${item.amount.toStringAsFixed(0)}',
              style: const TextStyle(
                color: EpicColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(BudgetCategory category) {
    switch (category) {
      case BudgetCategory.transportation:
        return EpicColors.neonBlue;
      case BudgetCategory.accommodation:
        return EpicColors.neonPurple;
      case BudgetCategory.dining:
        return const Color(0xFFFF9100);
      case BudgetCategory.tickets:
        return const Color(0xFF00E676);
      case BudgetCategory.shopping:
        return EpicColors.neonPink;
      case BudgetCategory.other:
        return EpicColors.textMuted;
    }
  }
}

class _EmptyBudget extends StatelessWidget {
  const _EmptyBudget();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: EpicColors.textMuted,
          ),
          const SizedBox(height: 8),
          const Text(
            '还没有支出记录',
            style: TextStyle(color: EpicColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

void _showAddBudgetSheet(BuildContext context, Trip trip) {
  final provider = context.read<TripDetailProvider>();
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  var category = BudgetCategory.dining;
  var currency = trip.budgetCurrency;
  var date = DateTime.now();
  const currencies = [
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

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: EpicColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '记录支出',
                    style: TextStyle(
                      color: EpicColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: '名称',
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(color: EpicColors.textPrimary),
                          decoration: const InputDecoration(
                            labelText: '金额',
                            filled: true,
                            fillColor: EpicColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                              borderSide: BorderSide(color: EpicColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                              borderSide: BorderSide(color: EpicColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                              borderSide: BorderSide(
                                color: EpicColors.neonPurple,
                                width: 2,
                              ),
                            ),
                            labelStyle: TextStyle(
                              color: EpicColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          value: currency,
                          dropdownColor: EpicColors.surfaceElevated,
                          style: const TextStyle(
                            color: EpicColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            labelText: '币种',
                            filled: true,
                            fillColor: EpicColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                              borderSide: BorderSide(color: EpicColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                              borderSide: BorderSide(color: EpicColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                              borderSide: BorderSide(
                                color: EpicColors.neonPurple,
                                width: 2,
                              ),
                            ),
                            labelStyle: TextStyle(
                              color: EpicColors.textSecondary,
                            ),
                          ),
                          items:
                              currencies
                                  .map(
                                    (item) => DropdownMenuItem(
                                      value: item,
                                      child: Text(item),
                                    ),
                                  )
                                  .toList(),
                          onChanged:
                              (value) => setState(() => currency = value!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<BudgetCategory>(
                    value: category,
                    dropdownColor: EpicColors.surfaceElevated,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: '分类',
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
                        BudgetCategory.values.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Row(
                              children: [
                                Icon(item.icon, size: 18),
                                const SizedBox(width: 8),
                                Text(item.label),
                              ],
                            ),
                          );
                        }).toList(),
                    onChanged: (value) => setState(() => category = value!),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: trip.startDate.subtract(
                          const Duration(days: 30),
                        ),
                        lastDate: trip.endDate.add(const Duration(days: 30)),
                      );
                      if (picked != null) setState(() => date = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '日期',
                        labelStyle: TextStyle(color: EpicColors.textSecondary),
                        suffixIcon: Icon(
                          Icons.calendar_today,
                          color: EpicColors.textMuted,
                        ),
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
                      ),
                      child: Text(
                        DateFormat('yyyy-MM-dd').format(date),
                        style: const TextStyle(color: EpicColors.textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: '备注',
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
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('保存支出'),
                    style: FilledButton.styleFrom(
                      backgroundColor: EpicColors.neonPurple,
                      foregroundColor: EpicColors.textPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      final amount = double.tryParse(amountCtrl.text.trim());
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty || amount == null) return;
                      provider.addBudgetItem(
                        title: title,
                        amount: amount,
                        currency: currency,
                        category: category,
                        date: date,
                        notes: notesCtrl.text,
                      );
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
