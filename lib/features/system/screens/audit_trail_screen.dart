import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/tables/app_data_table.dart';
import '../../../core/widgets/home_drawer.dart';

class AuditTrailScreen extends StatelessWidget {
  const AuditTrailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> auditLogs = [
      {
        'Timestamp': '2026-07-24 09:42:15',
        'User': 'Admin User',
        'Module': 'Lot Management',
        'Action': 'CREATE_LOT',
        'Details': 'Created Lot #LOT-2026-089 (Gross Wt: 120.500g)',
      },
      {
        'Timestamp': '2026-07-24 09:15:30',
        'User': 'QC Inspector',
        'Module': 'Quality Control',
        'Action': 'INSPECTION_RECEIVE',
        'Details': 'Received 18 items for Lot #LOT-2026-088',
      },
      {
        'Timestamp': '2026-07-23 16:50:00',
        'User': 'Admin User',
        'Module': 'Inventory',
        'Action': 'TRANSFER_COUNTER',
        'Details': 'Transferred 5 items from Counter A to Counter B',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Audit Log & History', style: AppTypography.title),
        centerTitle: false,
      ),
      drawer: const HomeDrawer(),
      body: SingleChildScrollView(
        padding: AppSpacing.p24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Security Audit Trail', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.s4),
            Text('Comprehensive log of user actions, data modifications, and system events.', style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s24),

            AppDataTable(
              columns: const ['Timestamp', 'User', 'Module', 'Action', 'Details'],
              data: auditLogs,
            ),
          ],
        ),
      ),
    );
  }
}
