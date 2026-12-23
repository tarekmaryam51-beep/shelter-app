import 'package:flutter_test/flutter_test.dart';
import 'package:shelter/data/advisor/pet_matcher.dart';
import 'package:shelter/data/database/seed_data.dart';
import 'package:shelter/data/models/pet.dart';
import 'package:shelter/data/models/pet_match.dart';
import 'package:shelter/providers/advisor_provider.dart';

import 'helpers.dart';

void main() {
  test('Shelter AI suggests a calm cat for a small city apartment', () {
    const prefs = PetPreferences(
      space: HomeSpace.smallApartment,
      neighbourhood: Neighbourhood.busyCity,
      time: TimeAtHome.rarely,
      energy: PetEnergy.calm,
      preference: PetPreference.cat,
    );
    final matches = PetMatcher.rank(prefs, SeedData.pets);
    expect(matches, hasLength(2));
    expect(matches.every((m) => m.pet.type == PetType.cat && m.pet.energy == PetEnergy.calm), isTrue);
    expect(matches.first.reasons, isNotEmpty);
  });

  test('Shelter AI understands typed answers in English and Arabic', () {
    final home = AdvisorProvider.questions.first;
    expect(AdvisorProvider.matchOption(home, 'I live in a villa with a garden'), 2);
    expect(AdvisorProvider.matchOption(home, 'شقة صغيرة'), 0);
    expect(AdvisorProvider.matchOption(home, 'hello'), isNull);
  });

  testWidgets('Shelter AI chat asks 5 questions and shows matches', (tester) async {
    await startApp(tester, loginAs: 'sara@email.com');
    await tapText(tester, 'Ask Shelter AI for a match');
    for (final answer in ['House with a garden', 'Quiet area', 'Most of the day', 'Very active', 'Dog']) {
      await tapText(tester, answer);
    }
    expect(find.text('Here are your best matches:'), findsOneWidget);
    expect(find.text('Bold'), findsOneWidget);
    expect(find.textContaining('% match'), findsNWidgets(2));
  });
}
