import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:travel_planner/providers/trip_provider.dart';
import 'package:travel_planner/screens/add_trip_screen.dart';
import 'package:travel_planner/screens/trip_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的行程'),
        actions: [
          IconButton(
            tooltip: '新建行程',
            icon: const Icon(Icons.add_circle_outline),
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddTripScreen()),
                ),
          ),
        ],
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.trips.isEmpty) {
            return const Center(
              child:
                  CircularProgressIndicator(color: EpicColors.neonPurple),
            );
          }

          if (provider.trips.isEmpty) {
            return const _EmptyTrips();
          }

          return RefreshIndicator(
            color: EpicColors.neonPurple,
            backgroundColor: EpicColors.surfaceCard,
            onRefresh: provider.loadTrips,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: provider.trips.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final trip = provider.trips[index];
                return _TripCard(
                  trip: trip,
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TripDetailScreen(trip: trip),
                        ),
                      ),
                  onDelete: () => _confirmDelete(context, provider, trip),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: EpicColors.neonPurple.withAlpha(100),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTripScreen()),
              ),
          icon: const Icon(Icons.add),
          label: const Text('新建行程'),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TripProvider provider,
    Trip trip,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('删除行程'),
            content: Text('确定删除「${trip.name}」吗？\n相关日程、预算、清单和文档都会一起删除。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: EpicColors.neonPink,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('删除'),
              ),
            ],
          ),
    );
    if (confirmed == true) await provider.deleteTrip(trip.id);
  }
}

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: EpicColors.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: EpicColors.neonPurple.withAlpha(60),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.travel_explore,
                size: 48,
                color: EpicColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '开始规划下一次出国旅行',
              style: TextStyle(
                color: EpicColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '把行程、预算、证件、攻略和打包清单都放在一个离线可用的地方。',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: EpicColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _TripCard({
    required this.trip,
    required this.onTap,
    required this.onDelete,
  });

  Color _tripColor(int index, String id) {
    final colors = [
      EpicColors.neonPurple,
      EpicColors.neonBlue,
      EpicColors.neonCyan,
      const Color(0xFFFF6B35),
      const Color(0xFF00D474),
    ];
    return colors[id.hashCode.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = _tripColor(0, trip.id);
    final dateFormat = DateFormat('MM/dd');

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.95 + 0.05 * value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Material(
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  EpicColors.surfaceCard,
                  EpicColors.surfaceElevated,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: accentColor.withAlpha(60),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withAlpha(20),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Column(
                children: [
                  // Top accent bar
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          accentColor,
                          accentColor.withAlpha(0),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left icon
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [
                                    accentColor.withAlpha(80),
                                    accentColor.withAlpha(20),
                                  ],
                                ),
                                border: Border.all(
                                  color: accentColor.withAlpha(80),
                                ),
                              ),
                              child: Icon(
                                Icons.flight_takeoff,
                                color: accentColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          trip.name,
                                          style: const TextStyle(
                                            color: EpicColors.textPrimary,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ),
                                      if (trip.isActive) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            gradient: const LinearGradient(
                                              colors: [
                                                EpicColors.neonPurple,
                                                EpicColors.neonBlue,
                                              ],
                                            ),
                                          ),
                                          child: const Text(
                                            '进行中',
                                            style: TextStyle(
                                              color: EpicColors.textPrimary,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    trip.destinations.join(' · '),
                                    style: const TextStyle(
                                      color: EpicColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: '删除',
                              onPressed: onDelete,
                              icon: Icon(
                                Icons.delete_outline,
                                color: EpicColors.textMuted,
                                size: 20,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Stats row
                        Row(
                          children: [
                            _StatPill(
                              icon: Icons.calendar_today,
                              label:
                                  '${dateFormat.format(trip.startDate)} - ${dateFormat.format(trip.endDate)}',
                              accent: accentColor,
                            ),
                            const SizedBox(width: 8),
                            _StatPill(
                              icon: Icons.timelapse,
                              label: '${trip.durationDays} 天',
                              accent: accentColor,
                            ),
                            const SizedBox(width: 8),
                            _StatPill(
                              icon: Icons.public,
                              label: trip.timeZoneIdentifier,
                              accent: accentColor,
                            ),
                          ],
                        ),
                        if (trip.totalBudget > 0) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accentColor.withAlpha(40),
                              ),
                              color: accentColor.withAlpha(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet,
                                  size: 16,
                                  color: accentColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '预算 ${trip.budgetCurrency} ${trip.totalBudget.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: EpicColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _StatPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withAlpha(30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: accent.withAlpha(200)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: EpicColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
