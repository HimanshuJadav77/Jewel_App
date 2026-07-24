import 'package:flutter/material.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_spacing.dart';

class AppDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final dynamic items;
  final void Function(T?)? onChanged;
  final String? hintText;
  final String? Function(T?)? validator;

  const AppDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.hintText,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    List<DropdownMenuItem<T>> dropdownItems = [];
    if (items is List<DropdownMenuItem<T>>) {
      dropdownItems = items as List<DropdownMenuItem<T>>;
    } else if (items is List) {
      dropdownItems = (items as List)
          .map((item) => DropdownMenuItem<T>(
                value: item as T,
                child: Text(item.toString(), style: AppTypography.body),
              ))
          .toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label,
        ),
        const SizedBox(height: AppSpacing.s8),
        DropdownButtonFormField<T>(
          value: value,
          items: dropdownItems,
          onChanged: onChanged,
          validator: validator,
          style: AppTypography.body,
          decoration: InputDecoration(
            hintText: hintText,
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
        ),
      ],
    );
  }
}
