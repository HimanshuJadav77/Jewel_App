import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/home_drawer.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> notifications = [
      {
        'title': 'New Lot Tagging Completed',
        'desc': 'Lot #LOT-2026-089 has been successfully tagged with 24 items by Quality Control.',
        'time': '10 mins ago',
        'icon': AppIcons.check,
        'color': AppColors.success,
      },
      {
        'title': 'Stock Counter Transfer Request',
        'desc': 'Counter transfer #TR-402 pending approval from Stock Counter B to Counter A.',
        'time': '45 mins ago',
        'icon': AppIcons.warning,
        'color': AppColors.warning,
      },
      {
        'title': 'Low Inventory Alert: 22K Gold Bangles',
        'desc': 'Stock count for 22K Gold Bangles has dropped below threshold (5 items remaining).',
        'time': '2 hours ago',
        'icon': AppIcons.info,
        'color': AppColors.info,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('System Notifications', style: AppTypography.title),
        centerTitle: false,
      ),
      drawer: const HomeDrawer(),
      body: SingleChildScrollView(
        padding: AppSpacing.p24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Activity & System Alerts', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.s4),
            Text('Real-time updates across inventory, lot processing, and user activities.', style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s24),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: AppSpacing.p8,
                        decoration: BoxDecoration(
                          color: (item['color'] as Color).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.s16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item['title'] as String, style: AppTypography.subtitle),
                                Text(item['time'] as String, style: AppTypography.caption),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(item['desc'] as String, style: AppTypography.body),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
