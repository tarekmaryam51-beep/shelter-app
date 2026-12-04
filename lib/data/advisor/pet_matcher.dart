import '../models/pet.dart';
import '../models/pet_match.dart';

/// The "brain" of Shelter AI in Phase 2: simple, explainable rules.
///
/// Every answer adds or removes points for each pet, and every rule that
/// helps a pet also gives a short reason. In a later phase this class can be
/// replaced by a real AI service behind [ShelterRepository.recommendPets].
abstract final class PetMatcher {
  /// Returns the best [count] pets for [prefs], best first.
  static List<PetMatch> rank(PetPreferences prefs, List<Pet> pets, {int count = 2}) {
    final matches = pets.map((pet) => _score(prefs, pet)).toList()..sort((a, b) => b.percent.compareTo(a.percent));
    return matches.take(count).toList();
  }

  static PetMatch _score(PetPreferences prefs, Pet pet) {
    var score = 0;
    final reasons = <String>[];
    final isCat = pet.type == PetType.cat;

    void add(int points, [String? reason]) {
      score += points;
      if (points > 0 && reason != null) reasons.add(reason);
    }

    // 1. Space at home
    switch (prefs.space) {
      case HomeSpace.smallApartment:
        add(switch (pet.size) { PetSize.small => 3, PetSize.medium => 1, PetSize.large => -4 },
            'Small enough to be happy in an apartment');
      case HomeSpace.largeApartment:
        add(switch (pet.size) { PetSize.small => 2, PetSize.medium => 3, PetSize.large => -1 },
            'Fits well in a bigger apartment');
      case HomeSpace.houseWithGarden:
        add(switch (pet.size) { PetSize.small => 1, PetSize.medium => 2, PetSize.large => 3 },
            isCat ? 'Will enjoy exploring your garden' : 'Will love running in your garden');
    }

    // 2. Neighbourhood
    switch (prefs.neighbourhood) {
      case Neighbourhood.busyCity:
        if (isCat) add(2, 'Cats cope well with city life');
        if (pet.energy == PetEnergy.calm) add(1, 'Calm, so city noise will not stress it');
        if (pet.energy == PetEnergy.active) add(-1);
      case Neighbourhood.quiet:
        if (!isCat) add(1, 'A quiet area is great for daily walks');
        if (pet.energy == PetEnergy.active) add(1);
    }

    // 3. Time at home
    switch (prefs.time) {
      case TimeAtHome.mostOfTheDay:
        if (!isCat) add(2, 'You are home enough to give a dog company');
        if (pet.energy == PetEnergy.active) add(1);
      case TimeAtHome.halfTheDay:
        if (pet.energy == PetEnergy.playful) add(1, 'Playful but fine alone for a few hours');
      case TimeAtHome.rarely:
        if (isCat) add(3, 'Independent enough to stay home alone');
        if (!isCat) add(-3);
        if (pet.energy == PetEnergy.active) add(-2);
    }

    // 4. Energy level
    final gap = (pet.energy.index - prefs.energy.index).abs();
    add(switch (gap) { 0 => 3, 1 => 1, _ => -2 }, 'Has the ${prefs.energy.name} energy you asked for');

    // 5. Cat or dog
    if (prefs.preference != PetPreference.any) {
      final wanted = prefs.preference == PetPreference.cat;
      add(wanted == isCat ? 4 : -8, 'The ${prefs.preference.name} you prefer');
    }

    // Scores range from about -18 to +15; turn them into a friendly percentage.
    final percent = ((score + 18) * 100 / 33).round().clamp(5, 99);
    return PetMatch(pet: pet, percent: percent, reasons: reasons.take(3).toList());
  }
}
