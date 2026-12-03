import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';

/// Decorative leaves in the corners (Splash, Login, Sign Up, Profile).
class LeafBackground extends StatelessWidget {
  const LeafBackground({super.key, required this.child, this.mirrored = false, this.showBottom = true});

  final Widget child;

  /// Moves the top leaves to the right, e.g. to keep a back button clear.
  final bool mirrored;
  final bool showBottom;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Transform.flip(
            flipX: mirrored,
            child: Stack(
              children: [
                Positioned(
                  top: MediaQueryData.fromView(View.of(context)).viewPadding.top - 12, // below the status bar
                  left: -40,
                  child: Transform.rotate(
                    angle: 0.6,
                    child: Image.asset(AppAssets.leaves, width: 150, excludeFromSemantics: true),
                  ),
                ),
                if (showBottom)
                  Positioned(
                    bottom: -20,
                    right: -30,
                    child: Transform.rotate(
                      angle: -2.5,
                      child: Image.asset(AppAssets.leaves, width: 150, excludeFromSemantics: true),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
