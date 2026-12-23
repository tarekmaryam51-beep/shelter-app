import 'package:flutter/foundation.dart';

import '../data/models/app_user.dart';
import '../data/repositories/shelter_repository.dart';

/// Who is logged in. Its methods throw a `ShelterException` (for example
/// "Wrong email or password.") that the screen shows to the user.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final ShelterRepository _repository;

  AppUser? _user;
  bool _isLoading = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;

  /// Logs the last user in again after the app was closed.
  Future<void> restoreSession() async {
    _user = await _repository.getSavedUser();
    notifyListeners();
  }

  Future<AppUser> login(String email, String password) => _run(() => _repository.login(email, password));

  Future<AppUser> signUp(String name, String email, String password) =>
      _run(() => _repository.signUp(name, email, password));

  Future<AppUser> updateProfile({required String name, required String email, required String phone}) =>
      _run(() => _repository.updateUser(_user!.copyWith(name: name, email: email, phone: phone)));

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }

  /// Shows the loading state while [action] runs, then keeps the new user.
  Future<AppUser> _run(Future<AppUser> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await action();
      _user = user;
      return user;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
