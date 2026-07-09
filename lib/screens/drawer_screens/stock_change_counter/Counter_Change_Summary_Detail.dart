import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../controller/Counter_Change_summary_Controller.dart';
import '../../../utils/theme.dart';

class CounterChangeSummaryDetailPage extends StatefulWidget {
  final String counterChangeNumber;
  const CounterChangeSummaryDetailPage(
      {super.key, required this.counterChangeNumber});

  @override
  State<CounterChangeSummaryDetailPage> createState() =>
      _CounterChangeSummaryDetailPageState();
}

class _CounterChangeSummaryDetailPageState
    extends State<CounterChangeSummaryDetailPage> {
  final CounterChangeSummaryController controller =
      CounterChangeSummaryController();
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
      setState(() {
        detailData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget tableHeaderCell(String label) => Container(
        color: themecolors().primaryColor,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        child: Text(
          label,
          style:
              const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          textAlign: TextAlign.center,
        ),
      );

  TableCell tableDataCell(String value, {TextAlign align = TextAlign.left}) =>
      TableCell(
        child: Container(
          color: Colors.white,
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: align == TextAlign.right
              ? Alignment.centerRight
              : align == TextAlign.center
                  ? Alignment.center
                  : Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(),
            textAlign: align,
          ),
        ),
      );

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
          icon: const Icon(CupertinoIcons.back, color: Colors.white, size: 30),
        ),
        title: Text(
          'Counter Change Details - ${widget.counterChangeNumber}',
          style: TextStyle(color: themecolors().accentColor),
        ),
        backgroundColor: themecolors().primaryColor,
      ),
      backgroundColor: themecolors().backgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: themecolors().primaryColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : detailData.isEmpty
                      ? Center(
                          child: Text(
                            "No data found",
                            style: TextStyle(color: themecolors().accentColor),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Details for Counter Change Number: ${widget.counterChangeNumber}",
                                style: TextStyle(
                                  color: themecolors().accentColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Table(
                                border: TableBorder.all(color: Colors.black),
                                columnWidths: const {
                                  0: FixedColumnWidth(60), // ID
                                  1: FixedColumnWidth(100), // Lot No
                                  2: FixedColumnWidth(150), // Tag Number
                                  3: FixedColumnWidth(100), // Pieces
                                  4: FixedColumnWidth(100), // Gross Weight
                                  5: FixedColumnWidth(100), // Net Weight
                                  6: FixedColumnWidth(150), // Stock Counter
                                  7: FixedColumnWidth(100), // Created At
                                },
                                children: [
                                  TableRow(children: [
                                    tableHeaderCell("ID"),
                                    tableHeaderCell("Lot No"),
                                    tableHeaderCell("Tag Number"),
                                    tableHeaderCell("Pieces"),
                                    tableHeaderCell("Gross Wt"),
                                    tableHeaderCell("Net Wt"),
                                    tableHeaderCell("Stock Counter"),
                                    tableHeaderCell("Created At"),
                                  ]),
                                  ...detailData.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final item = entry.value;
                                    final productTag = item['product_tag'] ?? {};
                                    final lotForm = productTag['lotform'] ?? {};
                                    final stockCounter =
                                        productTag['stock_counter'] ?? {};
                                    return TableRow(
                                      children: [
                                        tableDataCell((index + 1).toString(),
                                            align: TextAlign.center),
                                        tableDataCell(
                                            lotForm['lot_no']?.toString() ??
                                                'N/A',
                                            align: TextAlign.center),
                                        tableDataCell(
                                            productTag['tag_number']
                                                    ?.toString() ??
                                                'N/A',
                                            align: TextAlign.center),
                                        tableDataCell(
                                            productTag['pieces']?.toString() ??
                                                'N/A',
                                            align: TextAlign.right),
                                        tableDataCell(
                                            productTag['gross_weight']
                                                    ?.toStringAsFixed(3) ??
                                                'N/A',
                                            align: TextAlign.right),
                                        tableDataCell(
                                            productTag['net_weight']
                                                    ?.toStringAsFixed(3) ??
                                                'N/A',
                                            align: TextAlign.right),
                                        tableDataCell(
                                            stockCounter['title']?.toString() ??
                                                'N/A',
                                            align: TextAlign.center),
                                        tableDataCell(
                                            _formatUIDate(item['created_at']),
                                            align: TextAlign.center),
                                      ],
                                    );
                                  }),
                                ],
                              ),
                            ],
                          ),
                        ),
            ),
          ),
        ),
      ),
    );
  }
}
