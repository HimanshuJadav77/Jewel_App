import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_icons.dart';

/// Global Search Dialog Overlay for Enterprise Navigation & Fast Module Access
class AppGlobalSearch extends StatefulWidget {
  final Function(Widget page)? onNavigate;

  const AppGlobalSearch({
    super.key,
    this.onNavigate,
  });

  static Future<void> show(BuildContext context, {Function(Widget page)? onNavigate}) {
    return showDialog(
      context: context,
      barrierColor: AppColors.overlay,
      builder: (context) => AppGlobalSearch(onNavigate: onNavigate),
    );
  }

  @override
  State<AppGlobalSearch> createState() => _AppGlobalSearchState();
}

class _AppGlobalSearchState extends State<AppGlobalSearch> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  final List<Map<String, dynamic>> _allShortcuts = [
    {'title': 'Executive Dashboard', 'category': 'Analytics', 'icon': AppIcons.dashboard},
    {'title': 'Customers & Accounts', 'category': 'Operations', 'icon': AppIcons.clients},
    {'title': 'Lot & Tag Management', 'category': 'Operations', 'icon': AppIcons.lot},
    {'title': 'Inventory & Counter Stock', 'category': 'Operations', 'icon': AppIcons.stock},
    {'title': 'Quality Inspection (Receive/Issue)', 'category': 'Quality Control', 'icon': AppIcons.inspection},
    {'title': 'Master Data Configuration', 'category': 'Administration', 'icon': AppIcons.master},
    {'title': 'Business Reports', 'category': 'Analytics', 'icon': AppIcons.reports},
    {'title': 'System Settings & Audit Log', 'category': 'System', 'icon': AppIcons.settings},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _allShortcuts.where((item) {
      final q = _query.toLowerCase();
      return item['title'].toString().toLowerCase().contains(q) ||
          item['category'].toString().toLowerCase().contains(q);
    }).toList();

    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.only(top: 80, left: 16, right: 16),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.dialogRadius),
      backgroundColor: AppColors.surface,
      elevation: 8,
      child: Container(
        width: 600,
        padding: AppSpacing.p20,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input Row
            TextFormField(
              controller: _searchController,
              autofocus: true,
              style: AppTypography.bodyMedium,
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Search modules, customers, lot tags, or reports...',
                prefixIcon: const Icon(AppIcons.search, color: AppColors.primary),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(AppIcons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('ESC', style: AppTypography.caption),
                      ),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.textFieldRadius,
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Quick Navigation Results
            Text(
              _query.isEmpty ? 'Quick Shortcuts' : 'Matching Modules',
              style: AppTypography.label.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.s8),

            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: filtered.isEmpty
                  ? Padding(
                      padding: AppSpacing.p24,
                      child: Center(
                        child: Text(
                          'No modules match "$_query"',
                          style: AppTypography.bodySmall,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          leading: Container(
                            padding: AppSpacing.p8,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(item['icon'] as IconData, color: AppColors.primary, size: 20),
                          ),
                          title: Text(item['title'] as String, style: AppTypography.bodyMedium),
                          subtitle: Text(item['category'] as String, style: AppTypography.caption),
                          trailing: const Icon(AppIcons.arrowRight, size: 16, color: AppColors.iconSecondary),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
