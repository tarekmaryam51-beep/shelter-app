import 'package:flutter/foundation.dart';

import '../data/models/app_user.dart';
import '../data/repositories/shelter_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final ShelterRepository _repository;

  AppUser? _user;
  bool _isLoading = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;

  Future<AppUser> login(String email, String password) => _run(() => _repository.login(email, password));

  Future<AppUser> signUp(String name, String email, String password) =>
      _run(() => _repository.signUp(name, email, password));

  void updateProfile({required String name, required String email, required String phone}) {
    _user = _user?.copyWith(name: name, email: email, phone: phone);
    notifyListeners();
  }

  void logout() {
    _user = null;
    notifyListeners();
  }

  Future<AppUser> _run(Future<AppUser> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await action();
      return _user!;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
