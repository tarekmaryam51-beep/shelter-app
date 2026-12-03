import 'package:flutter/foundation.dart';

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

  List<Pet> _pets = [];
  bool _isLoading = false;
  String? _error;
  final Set<String> _favoriteIds = {};

  String _query = '';
  PetType? _type; // null = All
  AgeFilter _age = AgeFilter.any;
  String? _location; // null = any location

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get query => _query;
  PetType? get type => _type;
  AgeFilter get age => _age;
  String? get location => _location;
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
        return matchesQuery && matchesType && matchesAge && matchesLocation;
      }).toList();

  Future<void> loadPets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _pets = await _repository.getPets();
    } catch (_) {
      _error = 'Could not load pets. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(Pet pet) => _favoriteIds.contains(pet.id);

  void toggleFavorite(Pet pet) {
    if (!_favoriteIds.remove(pet.id)) _favoriteIds.add(pet.id);
    notifyListeners();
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

  void clearFilters() {
    _query = '';
    _type = null;
    _age = AgeFilter.any;
    _location = null;
    notifyListeners();
  }

  /// Used by the admin "Add New Animal" screen (kept in memory only).
  void addPet(Pet pet) {
    _pets = [pet, ..._pets];
    notifyListeners();
  }

  /// Used by the admin "Manage Animals" screen.
  void setAvailable(String id, bool isAvailable) {
    _pets = [for (final p in _pets) p.id == id ? p.copyWith(isAvailable: isAvailable) : p];
    notifyListeners();
  }
}
