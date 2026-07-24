import 'package:flutter/material.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';

class AppDataTable extends StatelessWidget {
  final List<String> columns;
  final List<DataRow>? rows;
  final List<Map<String, dynamic>>? data;
  final bool isScrollable;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int, bool)? onSort;
  final void Function(int)? onRowTap;

  const AppDataTable({
    super.key,
    required this.columns,
    this.rows,
    this.data,
    this.isScrollable = true,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.onRowTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<DataRow> computedRows = rows ?? (data != null
        ? data!.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return DataRow(
              onSelectChanged: onRowTap != null ? (_) => onRowTap!(index) : null,
              cells: columns.map((col) {
                final cellValue = item[col]?.toString() ?? '';
                return DataCell(Text(cellValue, style: AppTypography.body));
              }).toList(),
            );
          }).toList()
        : <DataRow>[]);

    Widget table = Theme(
      data: Theme.of(context).copyWith(
        dividerColor: AppColors.border,
      ),
      child: DataTable(
        sortColumnIndex: sortColumnIndex,
        sortAscending: sortAscending,
        headingRowColor: WidgetStateProperty.all(AppColors.primary),
        dataRowColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.hovered)) {
            return AppColors.primaryLight;
          }
          return Colors.white;
        }),
        columns: columns.asMap().entries.map((entry) {
          final idx = entry.key;
          final col = entry.value;
          return DataColumn(
            label: Text(
              col,
              style: AppTypography.label.copyWith(color: AppColors.textInverse),
            ),
            onSort: onSort != null ? (colIdx, asc) => onSort!(idx, asc) : null,
          );
        }).toList(),
        rows: computedRows,
      ),
    );

    if (isScrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: table,
        ),
      );
    }
    return table;
  }
}
