import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/photo_overlay_button.dart';
import '../../saved/data/saved_posts_controller.dart';
import '../../saved/widgets/save_post_button.dart';

class SaveCollectionButton extends StatelessWidget {
  const SaveCollectionButton({
    super.key,
    required this.postId,
    this.size = 30,
    this.count = 0,
  });

  final int postId;
  final double size;
  final int count;

  @override
  Widget build(BuildContext context) {
    final iconHeight = size * 0.58;
    final controller = SavedPostsController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final saved = controller.isSaved(postId);
        return PhotoOverlayButton(
          size: size,
          label: count > 0 ? formatCount(count) : null,
          onPressed: () => toggleSavedPost(context, postId),
          icon: saved
              ? Icon(
                  Icons.bookmark,
                  size: iconHeight * 1.15,
                  color: AppColors.primary,
                  semanticLabel: 'Remove from saved',
                )
              : SvgPicture.asset(
                  'assets/images/icons/bookmark.svg',
                  width: iconHeight * 15 / 22,
                  height: iconHeight,
                  semanticsLabel: 'Save collection',
                  colorFilter: const ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
        );
      },
    );
  }
}
