import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final Color primaryColor;
  final Widget child;

  const GradientBackground({
    super.key,
    required this.primaryColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final lightVariant = Color.lerp(primaryColor, Colors.white, 0.8)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, lightVariant],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }
}