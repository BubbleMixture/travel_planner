import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/providers/trip_provider.dart';
import 'package:travel_planner/test_data.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EpicColors.bg,
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _GlassCard(
            children: [
              SwitchListTile(
                value: true,
                onChanged: (_) {},
                secondary: const Icon(
                  Icons.notifications_outlined,
                  color: EpicColors.neonPurple,
                ),
                title: const Text(
                  '本地提醒',
                  style: TextStyle(
                    color: EpicColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  '为行程活动保留提醒入口，后续接入本地通知',
                  style: TextStyle(color: EpicColors.textMuted, fontSize: 12),
                ),
                activeColor: EpicColors.neonPurple,
                inactiveThumbColor: EpicColors.textMuted,
                inactiveTrackColor: EpicColors.border,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: EpicColors.border),
              ),
              SwitchListTile(
                value: true,
                onChanged: (_) {},
                secondary: const Icon(
                  Icons.offline_bolt_outlined,
                  color: EpicColors.neonCyan,
                ),
                title: const Text(
                  '离线优先',
                  style: TextStyle(
                    color: EpicColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  '行程、预算、清单和文档索引均保存在本机',
                  style: TextStyle(color: EpicColors.textMuted, fontSize: 12),
                ),
                activeColor: EpicColors.neonPurple,
                inactiveThumbColor: EpicColors.textMuted,
                inactiveTrackColor: EpicColors.border,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _GlassCard(
            children: [
              const ListTile(
                leading: Icon(
                  Icons.info_outline,
                  color: EpicColors.textSecondary,
                ),
                title: Text(
                  '版本',
                  style: TextStyle(color: EpicColors.textPrimary, fontSize: 15),
                ),
                trailing: Text(
                  '1.0.0',
                  style: TextStyle(color: EpicColors.textMuted, fontSize: 14),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: EpicColors.border),
              ),
              Consumer<TripProvider>(
                builder: (_, provider, __) {
                  return ListTile(
                    leading: const Icon(
                      Icons.luggage_outlined,
                      color: EpicColors.textSecondary,
                    ),
                    title: const Text(
                      '行程数量',
                      style: TextStyle(
                        color: EpicColors.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    trailing: Text(
                      '${provider.trips.length}',
                      style: const TextStyle(
                        color: EpicColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  );
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: EpicColors.border),
              ),
              ListTile(
                leading: const Icon(
                  Icons.science_outlined,
                  color: EpicColors.neonCyan,
                ),
                title: const Text(
                  '加载测试数据',
                  style: TextStyle(
                    color: EpicColors.neonCyan,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  '东京7日深度游 — 覆盖全部功能的数据集',
                  style: TextStyle(color: EpicColors.textMuted, fontSize: 12),
                ),
                onTap: () => _loadTestData(context),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: EpicColors.border),
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: EpicColors.neonPink,
                ),
                title: const Text(
                  '清除所有数据',
                  style: TextStyle(
                    color: EpicColors.neonPink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _showClearDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _GlassCard(
            children: [
              const ListTile(
                leading: Icon(
                  Icons.privacy_tip_outlined,
                  color: EpicColors.neonPurple,
                ),
                title: Text(
                  '数据安全',
                  style: TextStyle(
                    color: EpicColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '证照扫描件等敏感资料建议后续接入系统级加密存储。',
                  style: TextStyle(color: EpicColors.textMuted, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _loadTestData(BuildContext context) async {
    final provider = context.read<TripProvider>();
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(color: EpicColors.neonCyan),
          ),
        ),
      );

      final result = await TestDataLoader.loadTokyoTrip();
      await provider.loadTrips();

      if (context.mounted) {
        Navigator.pop(context); // dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '已加载「${result['tripName']}」\n${result['counts']}',
              style: const TextStyle(color: EpicColors.textPrimary),
            ),
            backgroundColor: EpicColors.surfaceCard,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载失败: $e',
              style: const TextStyle(color: EpicColors.neonPink)),
            backgroundColor: EpicColors.surfaceCard,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _showClearDialog(BuildContext context) async {
    final provider = context.read<TripProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: EpicColors.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: EpicColors.border),
          ),
          title: const Text(
            '确认清除',
            style: TextStyle(
              color: EpicColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            '此操作会删除所有行程，以及关联的日程、预算、清单和文档索引。',
            style: TextStyle(color: EpicColors.textSecondary, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                '取消',
                style: TextStyle(color: EpicColors.textMuted),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: EpicColors.neonPink,
                foregroundColor: EpicColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('清除'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    for (final trip in provider.trips.toList()) {
      await provider.deleteTrip(trip.id);
    }
  }
}

class _GlassCard extends StatelessWidget {
  final List<Widget> children;

  const _GlassCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [EpicColors.surfaceCard, EpicColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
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
      child: Column(children: children),
    );
  }
}
