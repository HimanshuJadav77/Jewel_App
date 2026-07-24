import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bhagwatiadmin/core/theme/app_colors.dart';
import 'package:bhagwatiadmin/core/theme/app_typography.dart';
import 'package:bhagwatiadmin/core/theme/app_spacing.dart';
import 'package:bhagwatiadmin/core/widgets/buttons/app_button.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_text_field.dart';
import 'package:bhagwatiadmin/core/widgets/forms/app_date_picker.dart';
import 'package:bhagwatiadmin/core/widgets/cards/app_card.dart';

class UpdateCounterChange extends StatefulWidget {
  const UpdateCounterChange({super.key});

  @override
  State<UpdateCounterChange> createState() => _CounterChangePageState();
}

class _CounterChangePageState extends State<UpdateCounterChange> {
  final TextEditingController counterChangeNoController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();

  DateTime? fromDate = DateTime.now();
  DateTime? toDate = DateTime.now();

  void _updateFromDate(DateTime pickedDate) {
    setState(() {
      fromDate = pickedDate;
      fromDateController.text = DateFormat('dd-MMM-yyyy').format(pickedDate);
    });
  }

  void _updateToDate(DateTime pickedDate) {
    setState(() {
      toDate = pickedDate;
      toDateController.text = DateFormat('dd-MMM-yyyy').format(pickedDate);
    });
  }

  @override
  void initState() {
    super.initState();
    fromDateController.text = DateFormat('dd-MMM-yyyy').format(fromDate!);
    toDateController.text = DateFormat('dd-MMM-yyyy').format(toDate!);
  }

  @override
  void dispose() {
    counterChangeNoController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: AppSpacing.p16,
        child: AppCard(
          padding: AppSpacing.p16,
          child: Column(
            children: [
              if (isWideScreen)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        label: "Counter Change No",
                        controller: counterChangeNoController,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      flex: 2,
                      child: AppDatePicker(
                        label: "From Date",
                        controller: fromDateController,
                        selectedDate: fromDate,
                        onDateSelected: _updateFromDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      flex: 2,
                      child: AppDatePicker(
                        label: "To Date",
                        controller: toDateController,
                        selectedDate: toDate,
                        onDateSelected: _updateToDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    AppButton.secondary(
                      label: "View",
                      icon: Icons.search,
                      onPressed: () {},
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    AppButton(
                      label: "Update",
                      icon: Icons.edit,
                      onPressed: () {},
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: "Counter Change No",
                      controller: counterChangeNoController,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: AppDatePicker(
                            label: "From Date",
                            controller: fromDateController,
                            selectedDate: fromDate,
                            onDateSelected: _updateFromDate,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s16),
                        Expanded(
                          child: AppDatePicker(
                            label: "To Date",
                            controller: toDateController,
                            selectedDate: toDate,
                            onDateSelected: _updateToDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AppButton.secondary(
                          label: "View",
                          icon: Icons.search,
                          onPressed: () {},
                        ),
                        const SizedBox(width: AppSpacing.s16),
                        AppButton(
                          label: "Update",
                          icon: Icons.edit,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.s24),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Center(
                    child: Text(
                      "Report Preview Area",
                      style: AppTypography.subtitle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
