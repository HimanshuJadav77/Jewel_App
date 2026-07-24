import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/cards/app_stat_card.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/search/app_global_search.dart';
import 'package:go_router/go_router.dart';

/// Executive Business Dashboard Home Content
class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.p24,
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Enterprise Hero Banner with app_poster.png & app_logo.png
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 130),
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardRadius,
              boxShadow: [AppColors.subtleShadow],
            ),
            child: ClipRRect(
              borderRadius: AppRadius.cardRadius,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/app_poster1.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: AppColors.darkBackground),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.darkBackground.withOpacity(0.90),
                            AppColors.darkBackground.withOpacity(0.45),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: AppSpacing.p20,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isCompact = constraints.maxWidth < 650;
                        return Flex(
                          direction:
                              isCompact ? Axis.vertical : Axis.horizontal,
                          crossAxisAlignment: isCompact
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              flex: isCompact ? 0 : 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'KUBER JEWELLERY',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.primaryLight,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Executive Business Dashboard',
                                    style: AppTypography.headline.copyWith(
                                        color: Colors.white, fontSize: 20),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Real-time inventory metrics, pending quality inspections, and operations analytics.',
                                    style: AppTypography.caption.copyWith(
                                        color: AppColors.textDisabled),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (isCompact)
                              const SizedBox(height: AppSpacing.s12),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: AppRadius.buttonRadius),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s16,
                                    vertical: AppSpacing.s12),
                              ),
                              icon: const Icon(AppIcons.search,
                                  size: 18, color: Colors.white),
                              label: Text('Global Search (Ctrl+K)',
                                  style: AppTypography.label
                                      .copyWith(color: Colors.white)),
                              onPressed: () => AppGlobalSearch.show(context),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s24),

          // Business KPI Grid
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 1;
              if (constraints.maxWidth >= 600) crossAxisCount = 2;
              if (constraints.maxWidth >= 1000) crossAxisCount = 4;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.s16,
                mainAxisSpacing: AppSpacing.s16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.55,
                children: [
                  AppStatCard(
                    title: 'Total Stock Inventory',
                    value: '1,245 Pcs',
                    icon: AppIcons.stock,
                    iconColor: AppColors.primary,
                    iconBackgroundColor: AppColors.primaryLight,
                    subtitle: '+12.4% vs last month',
                  ),
                  AppStatCard(
                    title: 'Active Lot Tags',
                    value: '48 Lots',
                    icon: AppIcons.lot,
                    iconColor: AppColors.info,
                    iconBackgroundColor: AppColors.infoBackground,
                    subtitle: '5 lots in tagging phase',
                  ),
                  AppStatCard(
                    title: 'Registered Customers',
                    value: '312 Accounts',
                    icon: AppIcons.clients,
                    iconColor: AppColors.success,
                    iconBackgroundColor: AppColors.successBackground,
                    subtitle: '+3 new this week',
                  ),
                  AppStatCard(
                    title: 'Pending Quality Checks',
                    value: '12 Items',
                    icon: AppIcons.warning,
                    iconColor: AppColors.warning,
                    iconBackgroundColor: AppColors.warningBackground,
                    subtitle: 'Action required in QC',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.s24),

          // Quick Action Launchpad
          Text('Quick Operations Launchpad', style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s12,
            children: [
              AppButton(
                label: 'Create New Lot Tag',
                icon: AppIcons.add,
                onPressed: () => context.go('/lot/new'),
              ),
              AppButton.secondary(
                label: 'Counter Stock Transfer',
                icon: AppIcons.refresh,
                onPressed: () => context.go('/stock/counter-change'),
              ),
              AppButton.secondary(
                label: 'Receive Inspection Item',
                icon: AppIcons.inspection,
                onPressed: () => context.go('/inspection/receive'),
              ),
              AppButton.secondary(
                label: 'Add Customer Record',
                icon: AppIcons.clients,
                onPressed: () => context.go('/customers/new'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s32),

          // Grid with Recent Activity & Stock Distribution Summary
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recent Activity Timeline
                  Expanded(
                    flex: isWide ? 6 : 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Recent Operations Activity',
                            style: AppTypography.title),
                        const SizedBox(height: AppSpacing.s12),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 4,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final activities = [
                                {
                                  'title': 'Lot #LOT-2026-089 Tagged',
                                  'desc':
                                      '24 bangles tagged & assigned to Counter A',
                                  'time': '15 mins ago'
                                },
                                {
                                  'title': 'Counter Stock Transfer Approved',
                                  'desc':
                                      '5 rings transferred from Counter B to Counter A',
                                  'time': '1 hour ago'
                                },
                                {
                                  'title': 'Quality Receipt Generated',
                                  'desc':
                                      'Inspection receive slip #RC-304 generated',
                                  'time': '3 hours ago'
                                },
                                {
                                  'title': 'New Customer Account Registered',
                                  'desc': 'Client "Jewel Palace" onboarded',
                                  'time': 'Yesterday'
                                },
                              ];
                              final act = activities[index];

                              return ListTile(
                                contentPadding: AppSpacing.p16,
                                leading: Container(
                                  padding: AppSpacing.p8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.secondarySurface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(AppIcons.info,
                                      color: AppColors.primary, size: 20),
                                ),
                                title: Text(act['title']!,
                                    style: AppTypography.subtitle),
                                subtitle: Text(
                                    '${act['time']} • ${act['desc']}',
                                    style: AppTypography.caption),
                                trailing: const Icon(AppIcons.arrowRight,
                                    size: 16, color: AppColors.iconSecondary),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isWide) const SizedBox(width: AppSpacing.s24),
                  if (!isWide) const SizedBox(height: AppSpacing.s24),

                  // Stock Summary Card
                  Expanded(
                    flex: isWide ? 4 : 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Stock Distribution Overview',
                            style: AppTypography.title),
                        const SizedBox(height: AppSpacing.s12),
                        AppCard(
                          child: Column(
                            children: [
                              _buildStockDistributionRow('22K Gold Necklaces',
                                  '420 Pcs', AppColors.chartGold),
                              const Divider(height: 24),
                              _buildStockDistributionRow('18K Diamond Rings',
                                  '310 Pcs', AppColors.chartSapphire),
                              const Divider(height: 24),
                              _buildStockDistributionRow(
                                  '24K Gold Bars & Coins',
                                  '280 Pcs',
                                  AppColors.chartEmerald),
                              const Divider(height: 24),
                              _buildStockDistributionRow('Silver Ornaments',
                                  '235 Pcs', AppColors.chartSlate),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStockDistributionRow(String title, String count, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.s12),
            Text(title, style: AppTypography.bodyMedium),
          ],
        ),
        Text(count,
            style:
                AppTypography.subtitle.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
