import 'pet.dart';

/// Where the user lives.
enum HomeSpace { smallApartment, largeApartment, houseWithGarden }

/// What the area around the home is like.
enum Neighbourhood { quiet, busyCity }

/// How long the user is at home on a normal day.
enum TimeAtHome { mostOfTheDay, halfTheDay, rarely }

/// Which kind of pet the user would like.
enum PetPreference { cat, dog, any }

/// The answers the user gave to Shelter AI.
class PetPreferences {
  const PetPreferences({
    required this.space,
    required this.neighbourhood,
    required this.time,
    required this.energy,
    required this.preference,
  });

  final HomeSpace space;
  final Neighbourhood neighbourhood;
  final TimeAtHome time;
  final PetEnergy energy;
  final PetPreference preference;
}

/// One recommended pet with its match score and the reasons for it.
class PetMatch {
  const PetMatch({required this.pet, required this.percent, required this.reasons});

  final Pet pet;

  /// 0–100, shown as "92% match".
  final int percent;
  final List<String> reasons;
}
