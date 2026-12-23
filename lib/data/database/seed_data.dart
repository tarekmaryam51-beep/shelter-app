import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_assets.dart';
import '../models/pet.dart';
import '../models/volunteer_opportunity.dart';

/// The rows a new installation starts with: the shelter's animals, the
/// volunteer activities and one staff account. Everything else is created
/// by the people who use the app.
abstract final class SeedData {
  static Future<void> insert(Database db) async {
    final batch = db.batch();
    for (final pet in pets) {
      batch.insert('pets', pet.toMap());
    }
    for (final opportunity in opportunities) {
      batch.insert('opportunities', opportunity.toMap());
    }
    batch.insert('users', _staffAccount);
    await batch.commit(noResult: true);
  }

  static const String staffEmail = 'admin@shelter.com';

  /// Only the salted hash is stored here, never the password itself.
  static const Map<String, Object> _staffAccount = {
    'name': 'Shelter Admin',
    'email': staffEmail,
    'password_hash': 'bb2cfa18173f8aa6cde3b6f5672a4ce099b854029bd3b56d0366fc9ea0916ad7',
    'password_salt': 'c2hlbHRlci1hZG1pbi1zZWVk',
    'role': 'admin',
  };

  // Order matches the Phase 1 Explore design; LoLo, Buddy and Max are featured on Home.
  static const List<Pet> pets = [
    Pet(
      name: 'Lamis',
      type: PetType.cat,
      ageYears: 4,
      gender: PetGender.female,
      health: 'Healthy',
      location: 'Cairo',
      description: 'A fluffy, relaxed cat looking for a quiet home.',
      size: PetSize.small,
      energy: PetEnergy.calm,
      imagePath: AppAssets.lamis,
    ),
    Pet(
      name: 'Simba',
      type: PetType.dog,
      ageYears: 5,
      gender: PetGender.male,
      health: 'Neutered',
      location: 'Mansoura',
      description: 'A small, curious dog who loves walks and treats.',
      size: PetSize.small,
      energy: PetEnergy.playful,
      imagePath: AppAssets.simba,
    ),
    Pet(
      name: 'Basbosa',
      type: PetType.cat,
      ageYears: 2,
      gender: PetGender.female,
      health: 'Vaccinated',
      location: 'Giza',
      description: 'A playful tabby who gets along with other cats.',
      size: PetSize.small,
      energy: PetEnergy.playful,
      imagePath: AppAssets.basbosa,
    ),
    Pet(
      name: 'Bold',
      type: PetType.dog,
      ageYears: 2,
      gender: PetGender.male,
      health: 'Healthy',
      location: 'Cairo',
      description: 'An energetic retriever who loves running in the garden.',
      size: PetSize.large,
      energy: PetEnergy.active,
      imagePath: AppAssets.bold,
    ),
    Pet(
      name: 'LoLo',
      type: PetType.cat,
      ageYears: 3,
      gender: PetGender.female,
      health: 'Vaccinated',
      location: 'Giza',
      description: 'A chatty cat who enjoys sunny windows and gentle cuddles.',
      isFeatured: true,
      size: PetSize.small,
      energy: PetEnergy.calm,
      imagePath: AppAssets.lolo,
    ),
    Pet(
      name: 'Buddy',
      type: PetType.dog,
      ageYears: 2,
      gender: PetGender.male,
      health: 'Healthy',
      location: 'Alexandria',
      description: 'A calm golden puppy who is great with children.',
      isFeatured: true,
      size: PetSize.large,
      energy: PetEnergy.calm,
      imagePath: AppAssets.buddy,
    ),
    Pet(
      name: 'Max',
      type: PetType.dog,
      ageYears: 2,
      gender: PetGender.male,
      health: 'Healthy',
      location: 'Cairo',
      description: 'A friendly and playful dog who loves to be around people.',
      isFeatured: true,
      size: PetSize.medium,
      energy: PetEnergy.playful,
      imagePath: AppAssets.max,
    ),
  ];

  static const List<VolunteerOpportunity> opportunities = [
    VolunteerOpportunity(
      title: 'Feeding Animals',
      date: 'Every Friday · 10 AM',
      place: 'Happy Tails Shelter',
      imagePath: AppAssets.feeding,
    ),
    VolunteerOpportunity(
      title: 'Cleaning Shelter',
      date: 'Saturdays · 9 AM',
      place: 'Happy Tails Shelter',
      imagePath: AppAssets.cleaning,
    ),
    VolunteerOpportunity(
      title: 'Helping at Adoption Events',
      date: 'Jan 16 · 12 PM',
      place: 'City Stars Mall, Cairo',
      imagePath: AppAssets.events,
    ),
  ];
}
