import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/widgets/tables/app_data_table.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class StockStatus extends StatelessWidget {
  StockStatus({super.key});

  final List<Map<String, dynamic>> stockData = [
    {"description": "OPENING +", "pcs": 16990, "grosswt": 429191.920},
    {"description": "APPROVAL REC_PENDING", "pcs": 36501, "grosswt": 838649.727},
    {"description": "CLOSING", "pcs": 16990, "grosswt": 429191.920},
    {"description": "COUNTER - 1", "pcs": 1, "grosswt": 5.620},
    {"description": "COUNTER - 2", "pcs": 6707, "grosswt": 194933.447},
    {"description": "SHOWROOM", "pcs": 9467, "grosswt": 198726.152},
    {"description": "unscanned", "pcs": 815, "grosswt": 35526.701},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: !kIsWeb ?  IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(CupertinoIcons.back),
        ) : null,
        title: const Text('Stock Status'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.p24,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: AppCard(
              padding: AppSpacing.p24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Stock Summary", style: AppTypography.title),
                  const SizedBox(height: AppSpacing.s16),
                  AppDataTable(
                    columns: const ['DESCRIPTION', 'PCS', 'GROSS WT'],
                    data: stockData.map((item) => {
                      'DESCRIPTION': item['description'].toString(),
                      'PCS': item['pcs'].toString(),
                      'GROSS WT': (item['grosswt'] as double).toStringAsFixed(3),
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
