import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:travel_planner/providers/trip_detail_provider.dart';
import 'package:travel_planner/providers/trip_provider.dart';
import 'package:travel_planner/screens/add_trip_screen.dart';
import 'package:travel_planner/tabs/budget_tab.dart';
import 'package:travel_planner/tabs/documents_tab.dart';
import 'package:travel_planner/tabs/itinerary_tab.dart';
import 'package:travel_planner/tabs/packing_tab.dart';

class TripDetailScreen extends StatefulWidget {
  final Trip trip;

  const TripDetailScreen({super.key, required this.trip});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(
      builder: (context, tripProvider, _) {
        final trip = tripProvider.getTrip(widget.trip.id) ?? widget.trip;
        return ChangeNotifierProvider(
          key: ValueKey(trip.id),
          create: (_) => TripDetailProvider(trip.id)..loadAll(),
          child: Builder(
            builder: (context) {
              final detail = context.watch<TripDetailProvider>();
              return Scaffold(
                backgroundColor: EpicColors.bg,
                appBar: AppBar(
                  title: Text(trip.name),
                  actions: [
                    IconButton(
                      tooltip: '编辑行程',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTripScreen(trip: trip),
                        ),
                      ),
                    ),
                  ],
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(48),
                    child: Column(
                      children: [
                        _NeonTabBar(controller: _tabController),
                      ],
                    ),
                  ),
                ),
                body: Column(
                  children: [
                    _TripSummary(trip: trip, totalSpent: detail.totalSpent),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          ItineraryTab(trip: trip),
                          BudgetTab(trip: trip),
                          PackingTab(trip: trip),
                          DocumentsTab(trip: trip),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _NeonTabBar extends StatelessWidget {
  final TabController controller;

  const _NeonTabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: EpicColors.border, width: 0.5),
        ),
      ),
      child: TabBar(
        controller: controller,
        labelColor: EpicColors.neonPurple,
        unselectedLabelColor: EpicColors.textMuted,
        indicatorColor: EpicColors.neonPurple,
        dividerColor: Colors.transparent,
        indicatorWeight: 3,
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        tabs: const [
          Tab(icon: Icon(Icons.schedule, size: 20), text: '日程'),
          Tab(icon: Icon(Icons.account_balance_wallet, size: 20), text: '预算'),
          Tab(icon: Icon(Icons.checklist, size: 20), text: '清单'),
          Tab(icon: Icon(Icons.folder, size: 20), text: '文档'),
        ],
      ),
    );
  }
}

class _TripSummary extends StatelessWidget {
  final Trip trip;
  final double totalSpent;

  const _TripSummary({required this.trip, required this.totalSpent});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy/MM/dd');
    final remaining = trip.totalBudget - totalSpent;
    final progress = trip.totalBudget <= 0
        ? 0.0
        : (totalSpent / trip.totalBudget).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
          Text(
            trip.destinations.join(' \u2022 '),
            style: const TextStyle(
              color: EpicColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _SummaryItem(
                icon: Icons.calendar_month,
                label:
                    '${dateFormat.format(trip.startDate)} - ${dateFormat.format(trip.endDate)}',
              ),
              _SummaryItem(
                icon: Icons.timelapse,
                label: '${trip.durationDays} 天',
              ),
              _SummaryItem(icon: Icons.public, label: trip.timeZoneIdentifier),
            ],
          ),
          if (trip.totalBudget > 0) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: SizedBox(
                height: 10,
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
                          gradient: remaining < 0
                              ? const LinearGradient(
                                  colors: [
                                    EpicColors.neonPink,
                                    EpicColors.neonPurple,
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
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  '已花 ',
                  style: TextStyle(
                    color: EpicColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${trip.budgetCurrency} ${totalSpent.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: EpicColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  remaining < 0
                      ? '超支 ${trip.budgetCurrency} ${remaining.abs().toStringAsFixed(0)}'
                      : '剩余 ${trip.budgetCurrency} ${remaining.toStringAsFixed(0)}',
                  style: TextStyle(
                    color:
                        remaining < 0
                            ? EpicColors.neonPink
                            : EpicColors.neonCyan,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.circle, size: 4, color: EpicColors.neonPurple),
        const SizedBox(width: 6),
        Icon(icon, size: 14, color: EpicColors.textMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: EpicColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
