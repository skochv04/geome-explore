import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import 'app_field_label.dart';

class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.value,
    this.itemEnabled,
    this.label,
    this.hint,
    this.bottomSpacing = 18,
  });

  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final bool Function(T)? itemEnabled;
  final String? label;
  final String? hint;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) AppFieldLabel(label!),
          DropdownButtonFormField<T>(
            key: ValueKey(value),
            initialValue: value,
            isExpanded: true,
            icon: const SizedBox.shrink(),
            style: AppTextStyles.body.copyWith(color: AppColors.dark),
            borderRadius: BorderRadius.circular(5),
            dropdownColor: AppColors.white,
            hint: hint == null
                ? null
                : Text(
                    hint!,
                    style: AppTextStyles.body.copyWith(color: AppColors.gray),
                  ),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.fromLTRB(0, 10, 18, 10),
              prefixIconConstraints: BoxConstraints(minWidth: 44),
              prefixIcon: Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.gray,
                size: 20,
              ),
            ),
            items: [
              for (final item in items)
                DropdownMenuItem<T>(
                  value: item,
                  enabled: itemEnabled?.call(item) ?? true,
                  child: Text(
                    itemLabel(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
