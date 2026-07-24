import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty/app_empty_state.dart';
import '../../../core/widgets/home_drawer.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('System Status', style: AppTypography.title),
        centerTitle: false,
      ),
      drawer: const HomeDrawer(),
      body: Padding(
        padding: AppSpacing.p24,
        child: AppEmptyState(
          title: 'System Under Scheduled Maintenance',
          description: 'This feature module is currently undergoing routine database synchronization and optimization. Please check back shortly.',
          icon: Icons.build_circle_rounded,
          actionLabel: 'Back to Dashboard',
          onAction: () => Navigator.pop(context),
        ),
      ),
    );
  }
}
