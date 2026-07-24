// ignore_for_file: avoid_print, unintended_html_in_doc_comment, unused_local_variable, use_build_context_synchronously
import 'dart:io';

import 'package:bhagwatiadmin/core/widgets/forms/custom_fields.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;

/// Function to export counter change data to Excel
/// * fun: exportCounterChangeToExcel
/// * description: Exports counter change data to Excel file and downloads it.
/// * args/parameter: reportData, context
/// * return type: Future<void>
Future<void> exportCounterChangeToExcel(
    List<Map<String, dynamic>> reportData, BuildContext context) async {
  if (reportData.isEmpty) {
    const SnackBar(
      content: Text("No data to Export."),
    );
    return;
  }

  final Excel excel = Excel.createExcel();
  final Sheet sheet = excel['Counter Change Report'];

  // Header
  sheet.appendRow([
    TextCellValue('Sr.'),
    TextCellValue('Date'),
    TextCellValue('Counter Change No'),
    TextCellValue('Gross Weight'),
    TextCellValue('Less Weight'),
    TextCellValue('Net Weight'),
  ]);

  // Data
  for (int i = 0; i < reportData.length; i++) {
    final row = reportData[i];
    sheet.appendRow([
      TextCellValue('${i + 1}'),
      TextCellValue(_formatDate(row["date"])),
      TextCellValue(row["bluck_number"] ?? ""),
      TextCellValue('${row["product_tag"]["gross_weight"] ?? ""}'),
      TextCellValue('${row["product_tag"]["less_weight"] ?? ""}'),
      TextCellValue('${row["product_tag"]["net_weight"] ?? ""}'),
    ]);
  }

  final Uint8List fileBytes = Uint8List.fromList(excel.encode()!);

  if (kIsWeb) {
    final blob = html.Blob([fileBytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", "Counter_Change_Report.xlsx")
      ..click();
    html.Url.revokeObjectUrl(url);
  } else {
    // Request permission only for Android
    if (!kIsWeb) {
      try {
        Directory downloadPath = Directory("/storage/emulated/0/Download");
        final file =
            await File("${downloadPath.path}/Counter_Change_Report.xlsx")
                .writeAsBytes(fileBytes);
        print(file.path);
        const CustomFields()
            .showSnackbar(context, "Excel Saved successfully In Downloads");
      } catch (e) {
        print(e);
      }
    }
  }
}

/// Function to format date
/// * fun: _formatDate
/// * description: Formats the date to 'dd/MM/yyyy'.
/// * args/parameter: dateString
/// * return type: String
String _formatDate(String? dateString) {
  if (dateString == null || dateString.isEmpty) return '';
  try {
    final parsedDate = DateTime.parse(dateString);
    return DateFormat('dd/MM/yyyy').format(parsedDate);
  } catch (e) {
    return dateString;
  }
}


