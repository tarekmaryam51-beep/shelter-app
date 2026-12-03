import 'package:flutter/foundation.dart';

/// The selected tab of the bottom navigation bar.
/// Lets any screen jump to a tab (e.g. Home "Adopt a Pet" → Explore).
class NavigationProvider extends ChangeNotifier {
  static const int home = 0;
  static const int explore = 1;
  static const int requests = 2;
  static const int profile = 3;

  int _index = home;
  int get index => _index;

  void goTo(int index) {
    if (index == _index) return;
    _index = index;
    notifyListeners();
  }
}
