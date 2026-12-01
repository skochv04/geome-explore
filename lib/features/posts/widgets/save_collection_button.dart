import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/photo_overlay_button.dart';

class SaveCollectionButton extends StatelessWidget {
  const SaveCollectionButton({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    final iconHeight = size * 0.58;
    return PhotoOverlayButton(
      size: size,
      onPressed: () => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Saving collections is not available yet.'),
          ),
        ),
      icon: SvgPicture.asset(
        'assets/images/icons/bookmark.svg',
        width: iconHeight * 15 / 22,
        height: iconHeight,
        semanticsLabel: 'Save collection',
        colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
      ),
    );
  }
}
