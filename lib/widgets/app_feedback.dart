import 'package:flutter/material.dart';

import '../core/errors/shelter_exception.dart';

/// Small helper so every screen shows feedback the same way.
abstract final class AppFeedback {
  static void snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs [action] (for example saving a form). If it fails, shows the reason
  /// in a snack bar and returns false, so the screen can stay where it is.
  static Future<bool> attempt(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (error) {
      if (context.mounted) {
        snack(context, error is ShelterException ? error.message : 'Something went wrong. Please try again.');
      }
      return false;
    }
  }

  /// Asks before something that cannot be undone. Returns true for "yes".
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String yes,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(yes)),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
