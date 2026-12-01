import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/post_draft.dart';

class DraftStepCard extends StatelessWidget {
  const DraftStepCard({
    super.key,
    required this.index,
    required this.step,
    required this.notes,
    required this.onRemove,
  });

  final int index;
  final DraftStep step;
  final TextEditingController notes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final address = step.place.address?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.lightGray),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.only(top: 2),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.place.name,
                          style: AppTextStyles.bodySemiBold.copyWith(
                            color: AppColors.dark,
                          ),
                        ),
                        if (address.isNotEmpty || step.isNewPlace)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              [
                                if (address.isNotEmpty) address,
                                if (step.isNewPlace) 'new place',
                              ].join(' · '),
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.gray,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove ${step.place.name}',
                    visualDensity: VisualDensity.compact,
                    color: AppColors.gray,
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: onRemove,
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.drag_indicator,
                        color: AppColors.gray,
                        semanticLabel: 'Drag to reorder',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: AppTextField(
                  controller: notes,
                  hint: 'Your tips for this place (optional)',
                  minLines: 2,
                  maxLines: 5,
                  bottomSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
