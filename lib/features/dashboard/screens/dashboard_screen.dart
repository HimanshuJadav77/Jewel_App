import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/theme/app_radius.dart';
import 'package:bhagwatiadmin/core/theme/app_icons.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:bhagwatiadmin/core/widgets/home_drawer.dart';
import 'package:bhagwatiadmin/core/widgets/search/app_global_search.dart';

// Feature Screens
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository_impl.dart';
import 'package:bhagwatiadmin/features/dashboard/screens/dashboard_home.dart';

import 'package:go_router/go_router.dart';

/// Clean, Responsive Enterprise Dashboard Container
class Dash extends StatefulWidget {
  final Widget? initialSubPage;

  const Dash({
    super.key,
    this.initialSubPage,
  });

  @override
  State<Dash> createState() => _DashState();
}

class _DashState extends State<Dash> {
  late Widget _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialSubPage ?? const DashboardHome();
    _checkLoginStatus();
  }

  @override
  void didUpdateWidget(covariant Dash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSubPage != null && widget.initialSubPage != oldWidget.initialSubPage) {
      setState(() {
        _currentPage = widget.initialSubPage!;
      });
    }
  }

  Future<void> _checkLoginStatus() async {
    bool? login = await SharedPreferenceService().getBool("login");
    if (login == null || !login) {
      await SharedPreferenceService().setBool("login", false);
      if (mounted) {
        context.go('/login');
      }
    }
  }

  PopupMenuEntry<String> _buildHeaderMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return PopupMenuItem<String>(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderDropdown({
    required String title,
    required IconData icon,
    required List<PopupMenuEntry<String>> items,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: AppColors.surface,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.dialogRadius,
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
      child: PopupMenuButton<String>(
        tooltip: title,
        offset: const Offset(0, 44),
        itemBuilder: (context) => items,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: AppTypography.label.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(AppIcons.arrowDown, color: Colors.white70, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktopWeb = kIsWeb && screenWidth >= 1150;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 1,
        title: Text(
          "Kuber Jewellery",
          style: AppTypography.title.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // Global Search Trigger Icon
          IconButton(
            icon: const Icon(AppIcons.search, color: Colors.white),
            tooltip: 'Search (Ctrl+K)',
            onPressed: () => AppGlobalSearch.show(context),
          ),

          if (isDesktopWeb) ...[
            TextButton.icon(
              onPressed: () => context.go('/dashboard'),
              icon: const Icon(AppIcons.dashboard, color: Colors.white, size: 18),
              label: Text(
                'Dashboard',
                style: AppTypography.label.copyWith(color: Colors.white),
              ),
            ),

            // Master Data Menu
            _buildHeaderDropdown(
              title: 'Master Data',
              icon: AppIcons.master,
              items: [
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Product Name', onTap: () => context.go('/master/product-name')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Sub Product', onTap: () => context.go('/master/sub-product')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Product Type', onTap: () => context.go('/master/product-type')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Category', onTap: () => context.go('/master/category')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Stock Counter', onTap: () => context.go('/master/stock-counter')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Polish Color', onTap: () => context.go('/master/polish-color')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Stone Color', onTap: () => context.go('/master/stone-color')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'City Master', onTap: () => context.go('/master/city')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Size Master', onTap: () => context.go('/master/size')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Karat Master', onTap: () => context.go('/master/karat')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Design Master', onTap: () => context.go('/master/design')),
              ],
            ),

            // Customers Menu
            _buildHeaderDropdown(
              title: 'Customers',
              icon: AppIcons.clients,
              items: [
                _buildHeaderMenuItem(icon: AppIcons.add, label: 'New Customer Entry', onTap: () => context.go('/customers/new')),
                _buildHeaderMenuItem(icon: AppIcons.clients, label: 'Customer Directory', onTap: () => context.go('/customers')),
              ],
            ),

            // Lot & Tag Management
            _buildHeaderDropdown(
              title: 'Lot & Tag',
              icon: AppIcons.lot,
              items: [
                _buildHeaderMenuItem(icon: AppIcons.add, label: 'New Lot Entry', onTap: () => context.go('/lot/new')),
                _buildHeaderMenuItem(icon: AppIcons.lot, label: 'Lot Directory & Tags', onTap: () => context.go('/lot')),
                _buildHeaderMenuItem(icon: AppIcons.qrCode, label: 'Tag Modification', onTap: () => context.go('/lot/tag-modification')),
              ],
            ),

            // Inventory Stock
            _buildHeaderDropdown(
              title: 'Inventory',
              icon: AppIcons.stock,
              items: [
                _buildHeaderMenuItem(icon: AppIcons.stock, label: 'Stock Status', onTap: () => context.go('/stock/status')),
                _buildHeaderMenuItem(icon: AppIcons.refresh, label: 'Counter Stock Transfer', onTap: () => context.go('/stock/counter-change')),
              ],
            ),

            // Quality Control (Inspection)
            _buildHeaderDropdown(
              title: 'Quality Control',
              icon: AppIcons.inspection,
              items: [
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Inspection Issue', onTap: () => context.go('/inspection/issue')),
                _buildHeaderMenuItem(icon: AppIcons.arrowRight, label: 'Inspection Receive', onTap: () => context.go('/inspection/receive')),
              ],
            ),

            // System & Utilities Menu
            _buildHeaderDropdown(
              title: 'System',
              icon: AppIcons.settings,
              items: [
                _buildHeaderMenuItem(icon: AppIcons.notifications, label: 'System Notifications', onTap: () => context.go('/system')),
                _buildHeaderMenuItem(icon: AppIcons.auditTrail, label: 'Audit Log & History', onTap: () => context.go('/system')),
                _buildHeaderMenuItem(icon: AppIcons.userManagement, label: 'User Administration', onTap: () => context.go('/system')),
                _buildHeaderMenuItem(icon: AppIcons.settings, label: 'System Configuration', onTap: () => context.go('/system')),
                _buildHeaderMenuItem(icon: AppIcons.support, label: 'Help & Documentation', onTap: () => context.go('/system')),
              ],
            ),

            // Account & Settings
            _buildHeaderDropdown(
              title: 'Account',
              icon: AppIcons.profile,
              items: [
                _buildHeaderMenuItem(icon: AppIcons.security, label: 'Change Password', onTap: () => context.go('/change-password')),
                PopupMenuItem<String>(
                  onTap: () {
                    const CustomFields().showConfirmationDialog(
                      context,
                      "Logout",
                      "Are you sure you want to sign out?",
                      "Cancel",
                      () => Navigator.pop(context),
                      "Sign Out",
                      () async {
                        final authRepo = AuthRepositoryImpl();
                        await authRepo.logout();
                        if (context.mounted) {
                          context.go('/login');
                        }
                      },
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(AppIcons.logout, color: AppColors.danger, size: 18),
                      const SizedBox(width: 10),
                      Text('Sign Out', style: AppTypography.bodyMedium.copyWith(color: AppColors.danger)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.s12),
          ],
        ],
      ),
      // Drawer is automatically active whenever screen width < 1150 or on mobile/tablet
      drawer: isDesktopWeb ? null : const HomeDrawer(),
      body: SafeArea(
        child: _currentPage,
      ),
    );
  }
}
