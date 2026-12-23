import 'package:flutter/material.dart';

import '../data/repositories/shelter_repository.dart';

/// Dark mode and notifications. Both are saved, so they stay after a restart.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repository);

  final ShelterRepository _repository;

  static const String _darkKey = 'dark_mode';
  static const String _notificationsKey = 'notifications';

  bool _isDark = false;
  bool _notificationsOn = true;

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  /// Whether the Requests tab shows a badge when the shelter updates a request.
  bool get notificationsOn => _notificationsOn;

  Future<void> load() async {
    _isDark = await _repository.getSetting(_darkKey) == 'true';
    _notificationsOn = await _repository.getSetting(_notificationsKey) != 'false';
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners();
    await _repository.saveSetting(_darkKey, '$value');
  }

  Future<void> setNotifications(bool value) async {
    _notificationsOn = value;
    notifyListeners();
    await _repository.saveSetting(_notificationsKey, '$value');
  }
}
