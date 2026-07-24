import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:bhagwatiadmin/features/stock/controllers/counter_change_summary_controller.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';

class CounterChangeSummaryDetailPage extends StatefulWidget {
  final String counterChangeNumber;
  const CounterChangeSummaryDetailPage({super.key, required this.counterChangeNumber});

  @override
  State<CounterChangeSummaryDetailPage> createState() => _CounterChangeSummaryDetailPageState();
}

class _CounterChangeSummaryDetailPageState extends State<CounterChangeSummaryDetailPage> {
  final CounterChangeSummaryController controller = CounterChangeSummaryController();
  List<Map<String, dynamic>> detailData = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await controller.getCounterChangeDetails(
        context: context,
        counterChangeNumber: widget.counterChangeNumber,
      );
      if(mounted) {
        setState(() {
          detailData = data;
          isLoading = false;
        });
      }
    } catch (e) {
      if(mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  String _formatUIDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final parsedDate = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(parsedDate);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back, color: AppColors.textLight, size: 24),
        ),
        title: Text(
          'Counter Change Details - ${widget.counterChangeNumber}',
          style: AppTypography.h3.copyWith(color: AppColors.textLight),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: AppSpacing.p16,
        child: AppCard(
          padding: AppSpacing.p16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Details for Counter Change Number: ${widget.counterChangeNumber}",
                style: AppTypography.h3,
              ),
              const SizedBox(height: AppSpacing.s16),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : detailData.isEmpty
                        ? Center(
                            child: Text(
                              "No data found",
                              style: AppTypography.subtitle,
                            ),
                          )
                        : AppDataTable(
                            columns: const [
                              "ID",
                              "Lot No",
                              "Tag Number",
                              "Pieces",
                              "Gross Wt",
                              "Net Wt",
                              "Stock Counter",
                              "Created At",
                            ],
                            rows: detailData.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;
                              final productTag = item['product_tag'] ?? {};
                              final lotForm = productTag['lotform'] ?? {};
                              final stockCounter = productTag['stock_counter'] ?? {};
                              
                              return DataRow(
                                cells: [
                                  DataCell(Text((index + 1).toString())),
                                  DataCell(Text(lotForm['lot_no']?.toString() ?? 'N/A')),
                                  DataCell(Text(productTag['tag_number']?.toString() ?? 'N/A')),
                                  DataCell(Text(productTag['pieces']?.toString() ?? 'N/A')),
                                  DataCell(Text(productTag['gross_weight']?.toStringAsFixed(3) ?? 'N/A')),
                                  DataCell(Text(productTag['net_weight']?.toStringAsFixed(3) ?? 'N/A')),
                                  DataCell(Text(stockCounter['title']?.toString() ?? 'N/A')),
                                  DataCell(Text(_formatUIDate(item['created_at']))),
                                ],
                              );
                            }).toList(),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
