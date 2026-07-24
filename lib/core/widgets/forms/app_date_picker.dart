import 'package:flutter/material.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_spacing.dart';

class AppDatePicker extends StatelessWidget {
  final String label;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final String? hintText;
  final String? Function(String?)? validator;
  // Optional external controller — when provided the caller manages text
  final TextEditingController? controller;

  const AppDatePicker({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.onDateSelected,
    this.hintText,
    this.validator,
    this.controller,
  });

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String displayText = selectedDate != null
        ? "${selectedDate!.day.toString().padLeft(2, '0')}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.year}"
        : "";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label,
        ),
        const SizedBox(height: AppSpacing.s8),
        TextFormField(
          readOnly: true,
          onTap: () => _selectDate(context),
          validator: validator,
          style: AppTypography.body,
          controller: controller ?? TextEditingController(text: displayText),
          decoration: InputDecoration(
            hintText: hintText ?? 'Select Date',
            suffixIcon: const Icon(Icons.calendar_today_rounded),
          ),
        ),
      ],
    );
  }
}
