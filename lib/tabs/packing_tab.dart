import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/models/packing_item.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:travel_planner/providers/trip_detail_provider.dart';

class PackingTab extends StatelessWidget {
  final Trip trip;

  const PackingTab({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Consumer<TripDetailProvider>(
      builder: (context, provider, _) {
        final items = provider.packingItems;
        final completed = items.where((item) => item.isCompleted).length;
        final progress = items.isEmpty ? 0.0 : completed / items.length;
        final grouped = _groupItems(items);

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                if (items.isNotEmpty)
                  _PackingProgress(
                    completed: completed,
                    total: items.length,
                    progress: progress,
                    onGenerate:
                        () => provider.generateDefaultPackingList(
                          trip.durationDays,
                        ),
                  ),
                if (items.isEmpty)
                  _EmptyPacking(
                    onGenerate:
                        () => provider.generateDefaultPackingList(
                          trip.durationDays,
                        ),
                  )
                else
                  ...grouped.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _CategorySection(
                        category: entry.key,
                        items: entry.value,
                      ),
                    );
                  }),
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
                  onPressed: () => _showAddPackingSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('物品'),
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

  Map<PackingCategory, List<PackingItem>> _groupItems(List<PackingItem> items) {
    final result = <PackingCategory, List<PackingItem>>{};
    for (final item in items) {
      result.putIfAbsent(item.category, () => []).add(item);
    }
    for (final list in result.values) {
      list.sort((a, b) {
        if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
        return a.sortOrder.compareTo(b.sortOrder);
      });
    }
    return result;
  }
}

class _PackingProgress extends StatelessWidget {
  final int completed;
  final int total;
  final double progress;
  final VoidCallback onGenerate;

  const _PackingProgress({
    required this.completed,
    required this.total,
    required this.progress,
    required this.onGenerate,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '打包进度',
                style: TextStyle(
                  color: EpicColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$completed/$total',
                style: const TextStyle(
                  color: EpicColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 12,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: EpicColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: progress == 1
                            ? const LinearGradient(
                                colors: [
                                  Color(0xFF00E676),
                                  EpicColors.neonCyan,
                                ],
                              )
                            : EpicColors.accentHorizontal,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onGenerate,
              icon: const Icon(
                Icons.auto_awesome,
                color: EpicColors.neonPurple,
                size: 18,
              ),
              label: const Text(
                '补充推荐',
                style: TextStyle(
                  color: EpicColors.neonPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final PackingCategory category;
  final List<PackingItem> items;

  const _CategorySection({required this.category, required this.items});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TripDetailProvider>();
    final completed = items.where((item) => item.isCompleted).length;
    final accentColor = _categoryAccent(category);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [EpicColors.surfaceCard, EpicColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: EpicColors.border.withAlpha(100),
          width: 0.5,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentColor, accentColor.withAlpha(0)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(14),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(category.icon, size: 20, color: accentColor),
                        const SizedBox(width: 8),
                        Text(
                          category.label,
                          style: const TextStyle(
                            color: EpicColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$completed/${items.length}',
                          style: const TextStyle(
                            color: EpicColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...items.map((item) {
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: EpicColors.neonPink.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: EpicColors.neonPink,
                          ),
                        ),
                        onDismissed: (_) => provider.deletePackingItem(item.id),
                        child: CheckboxListTile(
                          value: item.isCompleted,
                          onChanged: (_) => provider.togglePackingItem(item.id),
                          contentPadding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: EpicColors.neonPurple,
                          checkColor: EpicColors.textPrimary,
                          side: const BorderSide(
                            color: EpicColors.textMuted,
                            width: 1.5,
                          ),
                          title: Text(
                            item.name,
                            style: TextStyle(
                              decoration:
                                  item.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                              color:
                                  item.isCompleted
                                      ? EpicColors.textMuted
                                      : EpicColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: item.isRecommended
                              ? const Text(
                                  '推荐',
                                  style: TextStyle(
                                    color: EpicColors.neonPurple,
                                    fontSize: 11,
                                  ),
                                )
                              : null,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryAccent(PackingCategory category) {
    switch (category) {
      case PackingCategory.documents:
        return EpicColors.neonBlue;
      case PackingCategory.finance:
        return const Color(0xFFFF9100);
      case PackingCategory.clothing:
        return EpicColors.neonPurple;
      case PackingCategory.electronics:
        return EpicColors.neonCyan;
      case PackingCategory.daily:
        return const Color(0xFF00E676);
      case PackingCategory.medical:
        return EpicColors.neonPink;
      case PackingCategory.other:
        return EpicColors.textMuted;
    }
  }
}

class _EmptyPacking extends StatelessWidget {
  final VoidCallback onGenerate;

  const _EmptyPacking({required this.onGenerate});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(
        children: [
          const Icon(Icons.checklist, size: 52, color: EpicColors.textMuted),
          const SizedBox(height: 10),
          const Text(
            '还没有打包清单',
            style: TextStyle(
              color: EpicColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '可根据旅行天数生成证件、财务、衣物、电子和日用品推荐。',
            textAlign: TextAlign.center,
            style: TextStyle(color: EpicColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onGenerate,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('生成推荐清单'),
            style: FilledButton.styleFrom(
              backgroundColor: EpicColors.neonPurple,
              foregroundColor: EpicColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showAddPackingSheet(BuildContext context) {
  final provider = context.read<TripDetailProvider>();
  final nameCtrl = TextEditingController();
  var category = PackingCategory.other;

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '添加物品',
                  style: TextStyle(
                    color: EpicColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: EpicColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: '物品名称',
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
                DropdownButtonFormField<PackingCategory>(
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
                      PackingCategory.values.map((item) {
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
                const SizedBox(height: 20),
                FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('保存物品'),
                  style: FilledButton.styleFrom(
                    backgroundColor: EpicColors.neonPurple,
                    foregroundColor: EpicColors.textPrimary,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    provider.addPackingItem(name: name, category: category);
                    Navigator.pop(sheetContext);
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
