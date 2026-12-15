import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/photo_overlay_button.dart';
import '../data/city.dart';

class CityHero extends StatelessWidget {
  const CityHero({
    super.key,
    required this.city,
    required this.onChangeCity,
    required this.search,
  });

  static const double photoHeight = 250;
  static const double _searchBelowPhoto = 28;
  static const Radius _searchRadius = Radius.circular(14);

  final City city;
  final VoidCallback onChangeCity;
  final Widget search;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final photo = photoHeight + topInset;

    return SizedBox(
      height: photo + _searchBelowPhoto,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: photo,
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkPhoto(urls: [city.imageUrl]),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.22, 0.4, 1],
                        colors: [
                          Color(0x59000000),
                          Color(0x00000000),
                          Color(0x00000000),
                          Color(0xB3000000),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 38,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          city.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headingXL.copyWith(
                            color: AppColors.white,
                            fontSize: 28,
                          ),
                        ),
                        Text(
                          city.country,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: topInset + 6,
            right: 12,
            child: PhotoOverlayButton(
              size: 34,
              tooltip: 'Change city',
              onPressed: onChangeCity,
              label: 'Change',
              icon: const Icon(
                Icons.swap_horiz,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(_searchRadius),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x29000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Theme(
                data: _roundedFields(Theme.of(context)),
                child: search,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static ThemeData _roundedFields(ThemeData theme) {
    final fields = theme.inputDecorationTheme;
    InputBorder? rounded(InputBorder? border) => border is OutlineInputBorder
        ? border.copyWith(borderRadius: const BorderRadius.all(_searchRadius))
        : border;
    return theme.copyWith(
      inputDecorationTheme: fields.copyWith(
        border: rounded(fields.border),
        enabledBorder: rounded(fields.enabledBorder),
        disabledBorder: rounded(fields.disabledBorder),
        focusedBorder: rounded(fields.focusedBorder),
        errorBorder: rounded(fields.errorBorder),
        focusedErrorBorder: rounded(fields.focusedErrorBorder),
      ),
    );
  }
}
