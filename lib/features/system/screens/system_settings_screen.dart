import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/home_drawer.dart';
import '../../../core/widgets/snackbar/app_snackbar.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  bool _enableNotifications = true;
  bool _enableAutoPrint = false;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('System Configuration', style: AppTypography.title),
        centerTitle: false,
      ),
      drawer: const HomeDrawer(),
      body: SingleChildScrollView(
        padding: AppSpacing.p24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('System Settings & Preferences', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.s4),
            Text('Configure global application defaults, printing rules, and display preferences.', style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s24),

            AppCard(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text('Real-time Desktop Notifications', style: AppTypography.subtitle),
                    subtitle: Text('Receive alerts for pending inspections and inventory transfers.', style: AppTypography.caption),
                    value: _enableNotifications,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) => setState(() => _enableNotifications = val),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text('Automatic QR Tag Printing', style: AppTypography.subtitle),
                    subtitle: Text('Automatically trigger label printer upon lot creation.', style: AppTypography.caption),
                    value: _enableAutoPrint,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) => setState(() => _enableAutoPrint = val),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text('Dark Mode Display Interface', style: AppTypography.subtitle),
                    subtitle: Text('Switch between high-contrast dark theme and enterprise light theme.', style: AppTypography.caption),
                    value: _darkMode,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) => setState(() => _darkMode = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.s24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Save Configuration',
                  onPressed: () {
                    AppSnackbar.showSuccess(context, 'System settings updated successfully.');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
