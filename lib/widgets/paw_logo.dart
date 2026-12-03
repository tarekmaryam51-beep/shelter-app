import 'package:flutter/material.dart';

/// The orange paw logo used on Splash, Login and forms.
class PawLogo extends StatelessWidget {
  const PawLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.pets, size: size, color: Theme.of(context).colorScheme.primary);
  }
}
