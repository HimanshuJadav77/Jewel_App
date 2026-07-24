import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

class AppTableColumn {
  final String label;
  final bool numeric;
  final String? tooltip;

  const AppTableColumn({
    required this.label,
    this.numeric = false,
    this.tooltip,
  });
}

class AppTableRow {
  final List<Widget> cells;
  final VoidCallback? onTap;

  const AppTableRow({
    required this.cells,
    this.onTap,
  });
}

class AppTable extends StatelessWidget {
  final List<AppTableColumn> columns;
  final List<AppTableRow> rows;
  final bool isLoading;

  const AppTable({
    super.key,
    required this.columns,
    required this.rows,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.tables),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.tables),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppColors.secondarySurface),
            dataRowMinHeight: 56,
            dataRowMaxHeight: 56,
            headingTextStyle: AppTypography.label,
            dataTextStyle: AppTypography.body,
            dividerThickness: 1,
            horizontalMargin: AppSpacing.s24,
            columnSpacing: AppSpacing.s32,
            border: TableBorder(
              horizontalInside: BorderSide(color: AppColors.divider),
            ),
            columns: columns.map((col) {
              return DataColumn(
                label: Text(col.label),
                numeric: col.numeric,
                tooltip: col.tooltip,
              );
            }).toList(),
            rows: rows.map((row) {
              return DataRow(
                color: WidgetStateProperty.resolveWith<Color?>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.hovered)) {
                      return AppColors.primaryLight.withValues(alpha: 0.3);
                    }
                    return null;
                  },
                ),
                onSelectChanged: row.onTap != null ? (_) => row.onTap!() : null,
                cells: row.cells.map((cell) => DataCell(cell)).toList(),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
