import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/models/itinerary_item.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:travel_planner/providers/trip_detail_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ItineraryTab extends StatelessWidget {
  final Trip trip;

  const ItineraryTab({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Consumer<TripDetailProvider>(
      builder: (context, provider, _) {
        return Stack(
          children: [
            ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: trip.durationDays,
              itemBuilder: (context, index) {
                final date = trip.startDate.add(Duration(days: index));
                final items = provider.getItemsForDay(date);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DaySection(
                    dayIndex: index,
                    date: date,
                    items: items,
                    tripStart: trip.startDate,
                  ),
                );
              },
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
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: FloatingActionButton.extended(
                  onPressed: () => _showItineraryForm(context, trip),
                  icon: const Icon(Icons.add),
                  label: const Text('活动'),
                  backgroundColor: EpicColors.neonPurple,
                  foregroundColor: EpicColors.textPrimary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ────────────────────────────────────────────
// Day Section (with past-day auto-collapse)
// ────────────────────────────────────────────
class _DaySection extends StatefulWidget {
  final int dayIndex;
  final DateTime date;
  final List<ItineraryItem> items;
  final DateTime tripStart;

  const _DaySection({
    required this.dayIndex,
    required this.date,
    required this.items,
    required this.tripStart,
  });

  @override
  State<_DaySection> createState() => _DaySectionState();
}

class _DaySectionState extends State<_DaySection> {
  late bool _expanded;

  bool get _isToday {
    final now = DateTime.now();
    final d = widget.date;
    return now.year == d.year && now.month == d.month && now.day == d.day;
  }

  bool get _isPast {
    final now = DateTime.now();
    final d = DateTime(widget.date.year, widget.date.month, widget.date.day, 23, 59, 59);
    return d.isBefore(now) && !_isToday;
  }

  @override
  void initState() {
    super.initState();
    // Past days with no items: collapsed; today or future: expanded
    _expanded = !_isPast || widget.items.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('M月d日 EEEE', 'zh_CN');
    final opacity = _isPast ? 0.5 : 1.0;

    return Opacity(
      opacity: opacity,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [EpicColors.surfaceCard, EpicColors.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isToday
                ? EpicColors.neonPurple.withAlpha(100)
                : _isPast
                    ? EpicColors.border
                    : EpicColors.border,
            width: _isToday ? 1.0 : 0.5,
          ),
          boxShadow: _isToday
              ? [
                  BoxShadow(
                    color: EpicColors.neonPurple.withAlpha(20),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _isToday
                            ? EpicColors.accentGradient
                            : _isPast
                                ? const LinearGradient(colors: [
                                    EpicColors.surfaceElevated,
                                    EpicColors.surfaceElevated,
                                  ])
                                : const LinearGradient(colors: [
                                    EpicColors.surfaceElevated,
                                    EpicColors.surfaceElevated,
                                  ]),
                        border: _isToday
                            ? Border.all(color: EpicColors.neonPurple.withAlpha(120), width: 2)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '${widget.dayIndex + 1}',
                          style: TextStyle(
                            color: _isToday ? EpicColors.textPrimary : EpicColors.textSecondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Day ${widget.dayIndex + 1}',
                                style: const TextStyle(
                                  color: EpicColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (_isPast) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: EpicColors.textMuted.withAlpha(40),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '已过',
                                    style: TextStyle(color: EpicColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dateFormat.format(widget.date),
                            style: const TextStyle(color: EpicColors.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (_isToday) const _TodayChip(),
                    if (_isPast && widget.items.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        '${widget.items.length} 项',
                        style: const TextStyle(color: EpicColors.textMuted, fontSize: 12),
                      ),
                    ],
                    if (!_isPast) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${widget.items.length} 项',
                        style: const TextStyle(color: EpicColors.textSecondary, fontSize: 12),
                      ),
                    ],
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: EpicColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            if (_expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: widget.items.isEmpty
                    ? const _EmptyDay()
                    : Column(
                        children: widget.items
                            .map((item) => _TimelineItem(item: item, tripStart: widget.tripStart))
                            .toList(),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────
// Timeline Item — click to view detail, edit, past-gray
// ────────────────────────────────────────────
class _TimelineItem extends StatelessWidget {
  final ItineraryItem item;
  final DateTime tripStart;

  const _TimelineItem({required this.item, required this.tripStart});

  bool get _isPast {
    final end = item.endTime ?? item.startTime;
    return end.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TripDetailProvider>();
    final color = item.isCurrent ? EpicColors.neonCyan : _categoryColor(item.category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline dot + line
            SizedBox(
              width: 13,
              child: Column(
                children: [
                  Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: item.isCurrent ? EpicColors.neonCyan : _isPast ? EpicColors.textMuted : color,
                      shape: BoxShape.circle,
                      boxShadow: item.isCurrent
                          ? [BoxShadow(color: EpicColors.neonCyan.withAlpha(100), blurRadius: 8, spreadRadius: 1)]
                          : null,
                    ),
                  ),
                  Expanded(child: Container(width: 2, color: EpicColors.border)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Dismissible(
                key: ValueKey(item.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async {
                  await provider.deleteItineraryItem(item.id);
                  return true;
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: EpicColors.neonPink.withAlpha(40),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete_outline, color: EpicColors.neonPink),
                ),
                child: GestureDetector(
                  onTap: () => _showDetailSheet(context, item),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: item.isCurrent
                          ? EpicColors.neonCyan.withAlpha(15)
                          : _isPast
                              ? EpicColors.surfaceElevated.withAlpha(80)
                              : EpicColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: item.isCurrent
                            ? EpicColors.neonCyan.withAlpha(100)
                            : _isPast
                                ? EpicColors.border
                                : EpicColors.border,
                        width: item.isCurrent ? 1.0 : 0.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Header row: icon + time + chips ──
                        Row(
                          children: [
                            Icon(item.category.icon, size: 15, color: _isPast ? EpicColors.textMuted : color),
                            const SizedBox(width: 6),
                            Text(
                              item.timeString,
                              style: TextStyle(
                                color: _isPast ? EpicColors.textMuted : EpicColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            if (item.isCurrent) const _CurrentChip(),
                            if (!item.isCurrent && _isPast)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: EpicColors.textMuted.withAlpha(30),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('已结束', style: TextStyle(color: EpicColors.textMuted, fontSize: 9)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        // ── Title ──
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: item.isCurrent
                                ? EpicColors.neonCyan
                                : _isPast
                                    ? EpicColors.textMuted
                                    : EpicColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        // ── Compact summary preview ──
                        if (item.location != null || item.notes != null) ...[
                          const SizedBox(height: 4),
                          if (item.location != null)
                            _CompactRow(
                              icon: Icons.location_on_outlined,
                              text: item.location!,
                              isPast: _isPast,
                              onTap: () => _openAmap(item.location!),
                            ),
                          if (item.notes != null) ...[
                            const SizedBox(height: 2),
                            _CompactRow(
                              icon: Icons.notes,
                              text: _truncate(item.notes!, 40),
                              isPast: _isPast,
                            ),
                          ],
                          if (item.urlString != null) ...[
                            const SizedBox(height: 2),
                            _CompactRow(
                              icon: Icons.link,
                              text: '查看攻略',
                              isPast: _isPast,
                              onTap: () => _openUrl(item.urlString!),
                              isLink: true,
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(ItineraryCategory c) {
    switch (c) {
      case ItineraryCategory.transportation:
        return EpicColors.neonBlue;
      case ItineraryCategory.attraction:
        return const Color(0xFF00E676);
      case ItineraryCategory.dining:
        return const Color(0xFFFF9100);
      case ItineraryCategory.accommodation:
        return EpicColors.neonPurple;
      case ItineraryCategory.shopping:
        return EpicColors.neonPink;
      case ItineraryCategory.other:
        return EpicColors.textMuted;
    }
  }

  String _truncate(String text, int max) =>
      text.length > max ? '${text.substring(0, max)}\u2026' : text;

  void _openAmap(String location) async {
    final uri = Uri.parse('https://uri.amap.com/search?keyword=${Uri.encodeComponent(location)}&src=travel_planner');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openUrl(String url) async {
    final u = Uri.tryParse(url);
    if (u == null) return;
    await launchUrl(u, mode: LaunchMode.externalApplication);
  }
}

// ────────────────────────────────────────────
// Compact row for summary display
// ────────────────────────────────────────────
class _CompactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isPast;
  final VoidCallback? onTap;
  final bool isLink;

  const _CompactRow({
    required this.icon,
    required this.text,
    this.isPast = false,
    this.onTap,
    this.isLink = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isPast ? EpicColors.textMuted : (isLink ? EpicColors.neonBlue : EpicColors.textMuted);
    final row = Row(
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              decoration: isLink ? TextDecoration.underline : null,
            ),
          ),
        ),
      ],
    );
    if (onTap != null) {
      return InkWell(onTap: onTap, child: row);
    }
    return row;
  }
}

// ────────────────────────────────────────────
// Detail Bottom Sheet (tap to view full detail)
// ────────────────────────────────────────────
void _showDetailSheet(BuildContext context, ItineraryItem item) {
  final color = _categoryColorStatic(item.category);
  final isPast = (item.endTime ?? item.startTime).isBefore(DateTime.now());

  showModalBottomSheet(
    context: context,
    backgroundColor: EpicColors.surfaceCard,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollCtrl) {
          return SingleChildScrollView(
            controller: scrollCtrl,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: EpicColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Category + time
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: color.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: color.withAlpha(80)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(item.category.icon, size: 16, color: color),
                            const SizedBox(width: 5),
                            Text(item.category.label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
                          ],
                        ),
                      ),
                      if (isPast) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: EpicColors.textMuted.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('已结束', style: TextStyle(color: EpicColors.textMuted, fontSize: 12)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Title
                  Text(
                    item.title,
                    style: const TextStyle(color: EpicColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.timeString,
                    style: const TextStyle(color: EpicColors.textSecondary, fontSize: 15),
                  ),
                  if (item.location != null) ...[
                    const SizedBox(height: 16),
                    _DetailField(icon: Icons.location_on_outlined, label: '地点', onTap: () {
                      _openAmapStatic(item.location!);
                    }, child: InkWell(
                      onTap: () => _openAmapStatic(item.location!),
                      child: Text(
                        item.location!,
                        style: const TextStyle(color: EpicColors.neonBlue, fontSize: 15, decoration: TextDecoration.underline),
                      ),
                    )),
                  ],
                  if (item.notes != null) ...[
                    const SizedBox(height: 16),
                    _DetailField(icon: Icons.notes, label: '备注', child: Text(
                      item.notes!,
                      style: const TextStyle(color: EpicColors.textSecondary, fontSize: 14, height: 1.6),
                    )),
                  ],
                  if (item.urlString != null) ...[
                    const SizedBox(height: 16),
                    _DetailField(icon: Icons.link, label: '攻略', onTap: () => _openUrlStatic(item.urlString!), child: InkWell(
                      onTap: () => _openUrlStatic(item.urlString!),
                      child: Text(
                        item.urlString!,
                        style: const TextStyle(color: EpicColors.neonBlue, fontSize: 13, decoration: TextDecoration.underline),
                      ),
                    )),
                  ],
                  if (item.reminderMinutesBefore != null) ...[
                    const SizedBox(height: 16),
                    _DetailField(icon: Icons.notifications_outlined, label: '提醒', child: Text(
                      '提前 ${item.reminderMinutesBefore} 分钟',
                      style: const TextStyle(color: EpicColors.textSecondary, fontSize: 14),
                    )),
                  ],
                  const SizedBox(height: 24),
                  // Edit button
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            final tripProvider = context.read<TripDetailProvider>();
                            // Need trip to show form — we pass via the provider's tripId
                            // But the edit sheet needs the trip object... let's use Navigator to get it indirectly
                            _showItineraryFormForEdit(context, item);
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('编辑'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: EpicColors.neonPurple,
                            side: const BorderSide(color: EpicColors.neonPurple),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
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

class _DetailField extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;
  final VoidCallback? onTap;

  const _DetailField({required this.icon, required this.label, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: EpicColors.textMuted),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: EpicColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        Padding(padding: const EdgeInsets.only(left: 22), child: child),
      ],
    );
  }
}

// ────────────────────────────────────────────
// Shared form sheet (add + edit)
// ────────────────────────────────────────────
void _showItineraryForm(BuildContext context, Trip trip, {ItineraryItem? existing}) {
  _showItineraryFormInternal(context, trip, existing: existing);
}

void _showItineraryFormForEdit(BuildContext context, ItineraryItem item) {
  // We need the trip — let's use a simple approach: find the trip via the provider's tripId
  // For simplicity, we'll reconstruct the form data from the item itself
  final provider = context.read<TripDetailProvider>();
  final tripId = provider.tripId;
  // We can't easily get the full Trip object here, so we'll use the item data
  _showItineraryFormInternal(context, null, existing: item, tripId: tripId);
}

void _showItineraryFormInternal(BuildContext context, Trip? trip, {ItineraryItem? existing, String? tripId}) {
  final provider = context.read<TripDetailProvider>();
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final locationCtrl = TextEditingController(text: existing?.location ?? '');
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
  final linkCtrl = TextEditingController(text: existing?.urlString ?? '');
  var category = existing?.category ?? ItineraryCategory.attraction;
  var selectedDay = existing != null && trip != null
      ? existing.startTime.difference(trip.startDate).inDays.clamp(0, 99)
      : 0;
  var startTime = existing != null ? TimeOfDay.fromDateTime(existing.startTime) : TimeOfDay.now();
  TimeOfDay? endTime = existing?.endTime != null ? TimeOfDay.fromDateTime(existing!.endTime!) : null;
  int? reminderMinutes = existing?.reminderMinutesBefore;
  final isEdit = existing != null;

  // For edit mode without trip, use the item's own start/end dates
  DateTime _itemDate = existing?.startTime ?? DateTime.now();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: EpicColors.surfaceCard,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> pickTime(bool isStart) async {
            final picked = await showTimePicker(
              context: context,
              initialTime: isStart ? startTime : (endTime ?? startTime),
            );
            if (picked == null) return;
            setState(() {
              if (isStart) { startTime = picked; } else { endTime = picked; }
            });
          }

          return Padding(
            padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(isEdit ? '编辑活动' : '添加活动', style: const TextStyle(color: EpicColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  _formField(TextFormField(
                    controller: titleCtrl,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: _inputDeco('活动名称'),
                  )),
                  const SizedBox(height: 12),
                  _formField(DropdownButtonFormField<ItineraryCategory>(
                    value: category,
                    dropdownColor: EpicColors.surfaceElevated,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: _inputDeco('分类'),
                    items: ItineraryCategory.values.map((item) => DropdownMenuItem(
                      value: item,
                      child: Row(children: [Icon(item.icon, size: 18), const SizedBox(width: 8), Text(item.label)]),
                    )).toList(),
                    onChanged: (v) => setState(() => category = v!),
                  )),
                  if (trip != null) ...[
                    const SizedBox(height: 12),
                    _formField(DropdownButtonFormField<int>(
                      value: selectedDay,
                      dropdownColor: EpicColors.surfaceElevated,
                      style: const TextStyle(color: EpicColors.textPrimary),
                      decoration: _inputDeco('日期'),
                      items: List.generate(trip.durationDays, (i) {
                        final d = trip.startDate.add(Duration(days: i));
                        return DropdownMenuItem(value: i, child: Text('Day ${i + 1} \u00b7 ${DateFormat('MM/dd').format(d)}'));
                      }),
                      onChanged: (v) => setState(() => selectedDay = v!),
                    )),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _TimeButton(label: '开始', value: startTime.format(context), onTap: () => pickTime(true))),
                      const SizedBox(width: 8),
                      Expanded(child: _TimeButton(label: '结束', value: endTime?.format(context) ?? '可选', onTap: () => pickTime(false))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _formField(TextFormField(
                    controller: locationCtrl,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: _inputDeco('地点/地址'),
                  )),
                  const SizedBox(height: 12),
                  _formField(TextFormField(
                    controller: linkCtrl,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: _inputDeco('攻略链接'),
                  )),
                  const SizedBox(height: 12),
                  _formField(TextFormField(
                    controller: notesCtrl,
                    maxLines: 3,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: _inputDeco('备注'),
                  )),
                  const SizedBox(height: 12),
                  _formField(DropdownButtonFormField<int?>(
                    value: reminderMinutes,
                    dropdownColor: EpicColors.surfaceElevated,
                    style: const TextStyle(color: EpicColors.textPrimary),
                    decoration: _inputDeco('提前提醒'),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('不提醒')),
                      DropdownMenuItem(value: 5, child: Text('5 分钟前')),
                      DropdownMenuItem(value: 15, child: Text('15 分钟前')),
                      DropdownMenuItem(value: 30, child: Text('30 分钟前')),
                      DropdownMenuItem(value: 60, child: Text('1 小时前')),
                    ],
                    onChanged: (v) => setState(() => reminderMinutes = v),
                  )),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    icon: Icon(isEdit ? Icons.check : Icons.add),
                    label: Text(isEdit ? '保存修改' : '保存活动'),
                    style: FilledButton.styleFrom(
                      backgroundColor: EpicColors.neonPurple,
                      foregroundColor: EpicColors.textPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;

                      DateTime start;
                      if (trip != null) {
                        final date = trip.startDate.add(Duration(days: selectedDay));
                        start = DateTime(date.year, date.month, date.day, startTime.hour, startTime.minute);
                      } else {
                        start = DateTime(_itemDate.year, _itemDate.month, _itemDate.day, startTime.hour, startTime.minute);
                      }
                      final end = endTime == null ? null
                          : DateTime(start.year, start.month, start.day, endTime!.hour, endTime!.minute);

                      if (isEdit) {
                        provider.updateItineraryItem(
                          id: existing!.id,
                          title: title,
                          category: category,
                          startTime: start,
                          endTime: end,
                          location: locationCtrl.text,
                          notes: notesCtrl.text,
                          urlString: linkCtrl.text,
                          reminderMinutesBefore: reminderMinutes,
                        );
                      } else {
                        provider.addItineraryItem(
                          title: title,
                          category: category,
                          startTime: start,
                          endTime: end,
                          location: locationCtrl.text,
                          notes: notesCtrl.text,
                          urlString: linkCtrl.text,
                          reminderMinutesBefore: reminderMinutes,
                        );
                      }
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

InputDecoration _inputDeco(String label) => InputDecoration(
  labelText: label,
  filled: true,
  fillColor: EpicColors.surface,
  border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: EpicColors.border)),
  enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: EpicColors.border)),
  focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: EpicColors.neonPurple, width: 2)),
  labelStyle: const TextStyle(color: EpicColors.textSecondary),
);

Widget _formField(Widget child) => child;

Color _categoryColorStatic(ItineraryCategory c) {
  switch (c) {
    case ItineraryCategory.transportation: return EpicColors.neonBlue;
    case ItineraryCategory.attraction: return const Color(0xFF00E676);
    case ItineraryCategory.dining: return const Color(0xFFFF9100);
    case ItineraryCategory.accommodation: return EpicColors.neonPurple;
    case ItineraryCategory.shopping: return EpicColors.neonPink;
    case ItineraryCategory.other: return EpicColors.textMuted;
  }
}

void _openAmapStatic(String location) async {
  final uri = Uri.parse('https://uri.amap.com/search?keyword=${Uri.encodeComponent(location)}&src=travel_planner');
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

void _openUrlStatic(String url) async {
  final u = Uri.tryParse(url);
  if (u == null) return;
  await launchUrl(u, mode: LaunchMode.externalApplication);
}

// ────────────────────────────────────────────
// Small Widgets
// ────────────────────────────────────────────
class _EmptyDay extends StatelessWidget {
  const _EmptyDay();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: EpicColors.border),
        borderRadius: BorderRadius.circular(10),
        color: EpicColors.surface.withAlpha(80),
      ),
      child: const Text('暂无安排', textAlign: TextAlign.center, style: TextStyle(color: EpicColors.textMuted, fontSize: 13)),
    );
  }
}

class _TodayChip extends StatelessWidget {
  const _TodayChip();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(gradient: EpicColors.accentGradient, borderRadius: BorderRadius.circular(6)),
      child: const Text('今天', style: TextStyle(color: EpicColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _CurrentChip extends StatelessWidget {
  const _CurrentChip();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: EpicColors.neonCyan.withAlpha(30),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: EpicColors.neonCyan.withAlpha(120), width: 0.5),
      ),
      child: const Text('进行中', style: TextStyle(color: EpicColors.neonCyan, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}

class _TimeButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _TimeButton({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: EpicColors.textSecondary),
          suffixIcon: const Icon(Icons.access_time, color: EpicColors.textMuted),
          filled: true,
          fillColor: EpicColors.surface,
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: EpicColors.border)),
          enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: EpicColors.border)),
          focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: EpicColors.neonPurple, width: 2)),
        ),
        child: Text(value, style: const TextStyle(color: EpicColors.textPrimary)),
      ),
    );
  }
}
