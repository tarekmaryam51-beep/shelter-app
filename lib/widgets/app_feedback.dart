import 'package:flutter/material.dart';

/// Small helper so every screen shows feedback the same way.
abstract final class AppFeedback {
  static void snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
