import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({
    super.key,
    required this.urls,
    this.fit = BoxFit.cover,
    this.placeholderColor,
  });

  final List<String?> urls;
  final BoxFit fit;
  final Color? placeholderColor;

  @override
  Widget build(BuildContext context) {
    final placeholder = placeholderColor ?? AppColors.lightBlue;
    final candidates = [
      for (final url in urls)
        if (url != null && url.trim().isNotEmpty) url,
    ];
    if (candidates.isEmpty) {
      return ColoredBox(
        color: placeholder,
        child: const Center(
          child: Icon(Icons.photo_outlined, color: AppColors.primary, size: 32),
        ),
      );
    }
    return Image.network(
      candidates.first,
      fit: fit,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : ColoredBox(color: placeholder),
      errorBuilder: (context, error, stackTrace) => NetworkPhoto(
        urls: candidates.sublist(1),
        fit: fit,
        placeholderColor: placeholderColor,
      ),
    );
  }
}
