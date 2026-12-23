import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelter/data/models/pet.dart';
import 'package:shelter/providers/pets_provider.dart';

import 'helpers.dart';

void main() {
  test('Search and filters work together', () async {
    final repository = await createRepository();
    final user = await repository.signUp('Sara', 'sara@email.com', password);
    final provider = PetsProvider(repository);
    await provider.setUser(user);
    final total = provider.filteredPets.length;

    provider.search('max');
    expect(provider.filteredPets.single.name, 'Max');
    provider.filterByType(PetType.cat);
    expect(provider.filteredPets, isEmpty);
    provider.clearFilters();
    expect(provider.filteredPets.length, total);

    await provider.toggleFavorite(provider.allPets.first);
    provider.showFavoritesOnly(true);
    expect(provider.filteredPets, hasLength(1));
  });

  testWidgets('A saved pet appears under Saved, and is in the database', (tester) async {
    final repository = await startApp(tester, loginAs: 'sara@email.com');
    await tapText(tester, 'Explore');
    await tapText(tester, 'Saved');
    expect(find.text('No saved pets here'), findsOneWidget);
    await tapText(tester, 'Clear filters');

    await tester.tap(find.byTooltip('Add to favourites').first);
    await settle(tester);
    final user = await tester.runAsync(repository.getSavedUser);
    expect(await tester.runAsync(() => repository.getFavoriteIds(user!.id)), hasLength(1));
  });

  testWidgets('Clear filters also empties the search box', (tester) async {
    await startApp(tester, loginAs: 'sara@email.com');
    await tapText(tester, 'Explore');
    await tester.enterText(find.byType(TextField).last, 'zzz');
    await settle(tester);
    await tapText(tester, 'Clear filters');
    expect(find.text('zzz'), findsNothing);
    expect(find.text('Lamis'), findsWidgets);
  });
}
