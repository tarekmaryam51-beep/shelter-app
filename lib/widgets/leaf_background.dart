import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';

/// Decorative leaves in the corners (Splash, Login, Sign Up).
class LeafBackground extends StatelessWidget {
  const LeafBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -20,
          left: -30,
          child: Transform.rotate(
            angle: 0.6,
            child: Image.asset(AppAssets.leaves, width: 170, excludeFromSemantics: true),
          ),
        ),
        Positioned(
          bottom: -20,
          right: -30,
          child: Transform.rotate(
            angle: -2.5,
            child: Image.asset(AppAssets.leaves, width: 150, excludeFromSemantics: true),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
