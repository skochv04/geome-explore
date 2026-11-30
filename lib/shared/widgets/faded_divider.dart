import 'package:flutter/material.dart';

class FadedDivider extends StatelessWidget {
  const FadedDivider({super.key, this.width = double.infinity});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/images/divider.png',
        width: width,
        height: 3,
        fit: BoxFit.fill,
        opacity: const AlwaysStoppedAnimation(0.25),
      ),
    );
  }
}
