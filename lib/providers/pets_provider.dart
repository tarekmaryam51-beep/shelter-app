import 'package:flutter/foundation.dart';

import '../data/models/app_user.dart';
import '../data/models/pet.dart';
import '../data/repositories/shelter_repository.dart';

enum AgeFilter { any, young, adult }

extension AgeFilterLabel on AgeFilter {
  String get label => switch (this) {
        AgeFilter.any => 'Any age',
        AgeFilter.young => '0–2 years',
        AgeFilter.adult => '3+ years',
      };
}

class PetsProvider extends ChangeNotifier {
  PetsProvider(this._repository);

  final ShelterRepository _repository;

  AppUser? _user;
  List<Pet> _pets = [];
  bool _isLoading = false;
  String? _error;
  Set<int> _favoriteIds = {};

  String _query = '';
  PetType? _type; // null = All
  AgeFilter _age = AgeFilter.any;
  String? _location; // null = any location
  bool _favoritesOnly = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get query => _query;
  PetType? get type => _type;
  AgeFilter get age => _age;
  String? get location => _location;
  bool get favoritesOnly => _favoritesOnly;
  List<Pet> get allPets => List.unmodifiable(_pets);

  /// Pets that can be adopted now (the only ones customers see).
  List<Pet> get availablePets => _pets.where((p) => p.isAvailable).toList();

  List<String> get locations => (availablePets.map((p) => p.location).toSet().toList()..sort());

  /// The pets shown on Explore after search and filters.
  List<Pet> get filteredPets => availablePets.where((pet) {
        final matchesQuery = _query.isEmpty || pet.name.toLowerCase().contains(_query.toLowerCase());
        final matchesType = _type == null || pet.type == _type;
        final matchesAge = switch (_age) {
          AgeFilter.any => true,
          AgeFilter.young => pet.ageYears <= 2,
          AgeFilter.adult => pet.ageYears >= 3,
        };
        final matchesLocation = _location == null || pet.location == _location;
        final matchesFavorite = !_favoritesOnly || isFavorite(pet);
        return matchesQuery && matchesType && matchesAge && matchesLocation && matchesFavorite;
      }).toList();

  /// Called when someone logs in or out: each user has their own favourites.
  Future<void> setUser(AppUser? user) async {
    if (user?.id == _user?.id) return;
    _user = user;
    _favoriteIds = {};
    clearFilters();
    await loadPets();
  }

  Future<void> loadPets() async {
    _isLoading = _pets.isEmpty; // no spinner over a list that is already shown
    _error = null;
    notifyListeners();
    try {
      _pets = await _repository.getPets();
      final user = _user;
      if (user != null) _favoriteIds = await _repository.getFavoriteIds(user.id);
    } catch (_) {
      _error = 'Could not load pets. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// The newest version of a pet, or null if the shelter deleted it.
  Pet? petById(int id) => _pets.where((p) => p.id == id).firstOrNull;

  bool isFavorite(Pet pet) => _favoriteIds.contains(pet.id);

  Future<void> toggleFavorite(Pet pet) async {
    final user = _user;
    if (user == null) return;
    final isFavorite = !_favoriteIds.contains(pet.id);
    // The heart changes at once, then the change is saved.
    isFavorite ? _favoriteIds.add(pet.id) : _favoriteIds.remove(pet.id);
    notifyListeners();
    await _repository.setFavorite(user.id, pet.id, isFavorite);
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void filterByType(PetType? type) {
    _type = type;
    notifyListeners();
  }

  void filterByAge(AgeFilter age) {
    _age = age;
    notifyListeners();
  }

  void filterByLocation(String? location) {
    _location = location;
    notifyListeners();
  }

  void showFavoritesOnly(bool value) {
    _favoritesOnly = value;
    notifyListeners();
  }

  void clearFilters() {
    _favoritesOnly = false;
    _query = '';
    _type = null;
    _age = AgeFilter.any;
    _location = null;
    notifyListeners();
  }

  // The methods below are used only by the admin screens.

  Future<void> addPet(Pet pet) async {
    await _repository.addPet(pet);
    await loadPets();
  }

  Future<void> updatePet(Pet pet) async {
    await _repository.updatePet(pet);
    await loadPets();
  }

  Future<void> deletePet(Pet pet) async {
    await _repository.deletePet(pet.id);
    await loadPets();
  }
}
