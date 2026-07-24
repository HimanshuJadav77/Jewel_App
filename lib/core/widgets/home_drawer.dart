import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:go_router/go_router.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/theme/app_radius.dart';
import 'package:bhagwatiadmin/core/theme/app_icons.dart';

// Feature Repositories
import 'package:bhagwatiadmin/features/authentication/repositories/auth_repository_impl.dart';

/// Professional Navigation Drawer for Kuber Jewellery Management ERP
class HomeDrawer extends StatefulWidget {
  final String? activeRoute;

  const HomeDrawer({
    super.key,
    this.activeRoute,
  });

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  String _version = "1.0.0";
  final _sp = SharedPreferenceService();
  String _username = "Admin";

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final name = await _sp.getString("username");
      if (name != null && name.isNotEmpty) {
        setState(() {
          _username = "${name[0].toUpperCase()}${name.substring(1).toLowerCase()}";
        });
      }
      final info = await PackageInfo.fromPlatform();
      setState(() {
        _version = info.version;
      });
    } catch (_) {}
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s8, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
      child: ListTile(
        dense: true,
        horizontalTitleGap: 12,
        leading: Icon(
          icon,
          size: 20,
          color: isActive ? AppColors.primary : AppColors.iconPrimary,
        ),
        title: Text(
          title,
          style: AppTypography.bodyMedium.copyWith(
            color: isActive ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          AppIcons.arrowRight,
          size: 14,
          color: AppColors.iconSecondary,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.s16, top: AppSpacing.s16, bottom: AppSpacing.s4),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.label.copyWith(
          fontSize: 10,
          color: AppColors.textSecondary,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Drawer(
      width: isDesktop ? 300 : 280,
      backgroundColor: AppColors.surface,
      elevation: 0,
      child: Column(
        children: [
          // Branding & User Profile Header with app_poster.png accent
          Container(
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
            decoration: BoxDecoration(
              color: AppColors.darkBackground,
              image: DecorationImage(
                image: const AssetImage('assets/images/app_poster.png'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  AppColors.darkBackground.withValues(alpha: 0.85),
                  BlendMode.darken,
                ),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: const Icon(AppIcons.profile, color: Colors.white, size: 20),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _username,
                        style: AppTypography.subtitle.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Kuber Jewellery Management',
                        style: AppTypography.caption.copyWith(color: AppColors.primaryLight),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Navigation Links
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Executive'),
                  _buildNavItem(
                    icon: AppIcons.dashboard,
                    title: 'Dashboard',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/dashboard');
                    },
                  ),

                  _buildSectionHeader('Operations'),
                  _buildNavItem(
                    icon: AppIcons.clients,
                    title: 'Customer Directory',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/customers');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.add,
                    title: 'New Customer Entry',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/customers/new');
                    },
                  ),
                  if (kIsWeb)
                    _buildNavItem(
                      icon: AppIcons.lot,
                      title: 'New Lot Entry',
                      onTap: () {
                        Navigator.pop(context);
                        context.go('/lot/new');
                      },
                    ),
                  _buildNavItem(
                    icon: AppIcons.lot,
                    title: 'Lot Management & Tags',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/lot');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.qrCode,
                    title: 'Tag Modification',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/lot/tag-modification');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.stock,
                    title: 'Inventory Stock Status',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/stock/status');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.refresh,
                    title: 'Stock Counter Transfer',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/stock/counter-change');
                    },
                  ),

                  // Inspection Module Group
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      leading: const Icon(AppIcons.inspection, size: 20, color: AppColors.iconPrimary),
                      title: Text('Quality Control', style: AppTypography.bodyMedium),
                      childrenPadding: const EdgeInsets.only(left: AppSpacing.s12),
                      children: [
                        _buildNavItem(
                          icon: AppIcons.arrowRight,
                          title: 'Inspection Issue',
                          onTap: () {
                            Navigator.pop(context);
                            context.go('/inspection/issue');
                          },
                        ),
                        _buildNavItem(
                          icon: AppIcons.arrowRight,
                          title: 'Inspection Receive',
                          onTap: () {
                            Navigator.pop(context);
                            context.go('/inspection/receive');
                          },
                        ),
                      ],
                    ),
                  ),

                  // Master Data Group
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      leading: const Icon(AppIcons.master, size: 20, color: AppColors.iconPrimary),
                      title: Text('Master Data', style: AppTypography.bodyMedium),
                      childrenPadding: const EdgeInsets.only(left: AppSpacing.s12),
                      children: [
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Product Names', onTap: () { Navigator.pop(context); context.go('/master/product-name'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Sub Products', onTap: () { Navigator.pop(context); context.go('/master/sub-product'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Product Types', onTap: () { Navigator.pop(context); context.go('/master/product-type'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Categories', onTap: () { Navigator.pop(context); context.go('/master/category'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Karat Master', onTap: () { Navigator.pop(context); context.go('/master/karat'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Size Master', onTap: () { Navigator.pop(context); context.go('/master/size'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Polish Colors', onTap: () { Navigator.pop(context); context.go('/master/polish-color'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Stone Colors', onTap: () { Navigator.pop(context); context.go('/master/stone-color'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Stock Counters', onTap: () { Navigator.pop(context); context.go('/master/stock-counter'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'City Master', onTap: () { Navigator.pop(context); context.go('/master/city'); }),
                        _buildNavItem(icon: AppIcons.arrowRight, title: 'Design Master', onTap: () { Navigator.pop(context); context.go('/master/design'); }),
                      ],
                    ),
                  ),

                  _buildSectionHeader('System Tools'),
                  _buildNavItem(
                    icon: AppIcons.notifications,
                    title: 'System Notifications',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/system');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.auditTrail,
                    title: 'Audit Log & History',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/system');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.userManagement,
                    title: 'User Administration',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/system');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.settings,
                    title: 'System Settings',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/system');
                    },
                  ),

                  _buildSectionHeader('Support'),
                  _buildNavItem(
                    icon: AppIcons.support,
                    title: 'Help & Documentation',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/system');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.security,
                    title: 'Change Password',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/change-password');
                    },
                  ),
                  _buildNavItem(
                    icon: AppIcons.logout,
                    title: 'Sign Out',
                    onTap: () async {
                      final authRepo = AuthRepositoryImpl();
                      await authRepo.logout();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                ],
              ),
            ),
          ),

          // Footer Version Badge
          Container(
            padding: AppSpacing.p12,
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kuber Jewellery v$_version',
                  style: AppTypography.caption,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.successBackground,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'ONLINE',
                    style: AppTypography.label.copyWith(fontSize: 9, color: AppColors.successText),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
