import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/network_photo.dart';
import '../data/post_draft.dart';

class DraftStepCard extends StatelessWidget {
  const DraftStepCard({
    super.key,
    required this.index,
    required this.step,
    required this.notes,
    required this.onRemove,
    this.onAddPhotos,
    this.onRemovePhoto,
    this.uploadingPhotos = false,
  });

  final int index;
  final DraftStep step;
  final TextEditingController notes;
  final VoidCallback onRemove;
  final VoidCallback? onAddPhotos;
  final ValueChanged<int>? onRemovePhoto;
  final bool uploadingPhotos;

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
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < step.photoUrls.length; i++)
                    _StepPhoto(
                      url: step.photoUrls[i],
                      onRemove: onRemovePhoto == null
                          ? null
                          : () => onRemovePhoto!(i),
                    ),
                  if (uploadingPhotos)
                    const _PhotoTile(
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (onAddPhotos != null)
                    _PhotoTile(
                      onTap: onAddPhotos,
                      child: const Icon(
                        Icons.add_a_photo_outlined,
                        color: AppColors.primary,
                        semanticLabel: 'Add photos',
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  static const double size = 64;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lightBlue,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _StepPhoto extends StatelessWidget {
  const _StepPhoto({required this.url, this.onRemove});

  final String url;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _PhotoTile.size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetworkPhoto(urls: [url]),
            if (onRemove != null)
              Positioned(
                top: 2,
                right: 2,
                child: Material(
                  color: AppColors.white.withValues(alpha: 0.9),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onRemove,
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.close,
                        size: 14,
                        color: AppColors.dark,
                        semanticLabel: 'Remove photo',
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
