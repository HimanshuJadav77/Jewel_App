import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_icons.dart';

import 'notifications_screen.dart';
import 'audit_trail_screen.dart';
import 'user_management_screen.dart';
import 'system_settings_screen.dart';
import 'help_support_screen.dart';
import 'maintenance_screen.dart';

/// Enterprise Desktop System Module with Navigation Rail + Right Content Area
class SystemModuleScreen extends StatefulWidget {
  final int initialTabIndex;

  const SystemModuleScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<SystemModuleScreen> createState() => _SystemModuleScreenState();
}

class _SystemModuleScreenState extends State<SystemModuleScreen> {
  late int _selectedIndex;

  final List<Map<String, dynamic>> _tabs = [
    {
      'title': 'Notifications',
      'icon': AppIcons.notifications,
      'widget': const NotificationsScreen(),
    },
    {
      'title': 'Audit Trail',
      'icon': AppIcons.auditTrail,
      'widget': const AuditTrailScreen(),
    },
    {
      'title': 'User Management',
      'icon': AppIcons.userManagement,
      'widget': const UserManagementScreen(),
    },
    {
      'title': 'System Settings',
      'icon': AppIcons.settings,
      'widget': const SystemSettingsScreen(),
    },
    {
      'title': 'Help & Support',
      'icon': AppIcons.support,
      'widget': const HelpSupportScreen(),
    },
    {
      'title': 'System Status',
      'icon': AppIcons.warning,
      'widget': const MaintenanceScreen(),
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, _tabs.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 1,
        title: Text(
          'System & Administration',
          style: AppTypography.title.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: isDesktop ? _buildDesktopLayout() : _buildMobileTabletLayout(),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Left Navigation Rail Container
        Container(
          width: 240,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(right: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: AppSpacing.p16,
                child: Text(
                  'SYSTEM TOOLS',
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  padding: AppSpacing.p8,
                  itemCount: _tabs.length,
                  itemBuilder: (context, index) {
                    final tab = _tabs[index];
                    final isSelected = _selectedIndex == index;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                      child: InkWell(
                        onTap: () => setState(() => _selectedIndex = index),
                        borderRadius: AppRadius.buttonRadius,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s12,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryLight : Colors.transparent,
                            borderRadius: AppRadius.buttonRadius,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                tab['icon'] as IconData,
                                size: 20,
                                color: isSelected ? AppColors.primary : AppColors.iconSecondary,
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Text(
                                tab['title'] as String,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Right Content Region
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: KeyedSubtree(
              key: ValueKey<int>(_selectedIndex),
              child: _tabs[_selectedIndex]['widget'] as Widget,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileTabletLayout() {
    return Column(
      children: [
        // Horizontal Tab Selector Bar for Mobile/Tablet
        Container(
          color: AppColors.surface,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.p8,
            child: Row(
              children: _tabs.asMap().entries.map((entry) {
                final index = entry.key;
                final tab = entry.value;
                final isSelected = _selectedIndex == index;

                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s8),
                  child: ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          tab['icon'] as IconData,
                          size: 16,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(tab['title'] as String),
                      ],
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.background,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    onSelected: (_) => setState(() => _selectedIndex = index),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Content Area
        Expanded(
          child: _tabs[_selectedIndex]['widget'] as Widget,
        ),
      ],
    );
  }
}
