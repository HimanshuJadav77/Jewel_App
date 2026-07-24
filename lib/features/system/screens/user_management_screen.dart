import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/tables/app_data_table.dart';
import '../../../core/widgets/home_drawer.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> users = [
      {
        'Username': 'admin',
        'Full Name': 'System Administrator',
        'Role': 'Super Admin',
        'Status': 'ACTIVE',
        'Last Active': 'Just now',
      },
      {
        'Username': 'inspector_01',
        'Full Name': 'Quality Inspector',
        'Role': 'QC Staff',
        'Status': 'ACTIVE',
        'Last Active': '2 hours ago',
      },
      {
        'Username': 'counter_mgr',
        'Full Name': 'Stock Counter Manager',
        'Role': 'Inventory Manager',
        'Status': 'ACTIVE',
        'Last Active': 'Yesterday',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('User Administration', style: AppTypography.title),
        centerTitle: false,
      ),
      drawer: const HomeDrawer(),
      body: SingleChildScrollView(
        padding: AppSpacing.p24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('User Administration & Roles', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.s4),
            Text('Manage system users, role-based access controls, and active sessions.', style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s24),

            AppDataTable(
              columns: const ['Username', 'Full Name', 'Role', 'Status', 'Last Active'],
              data: users,
            ),
          ],
        ),
      ),
    );
  }
}
