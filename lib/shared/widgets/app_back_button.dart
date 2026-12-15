import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  static Widget above(Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(25, 8, 25, 0),
        child: AppBackButton(),
      ),
      Expanded(child: child),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.translate(
        offset: const Offset(-12, 0),
        child: IconButton(
          tooltip: 'Back',
          color: AppColors.dark,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}
