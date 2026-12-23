import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shelter/providers/navigation_provider.dart';
import 'package:shelter/screens/pet_details/pet_details_screen.dart';

import 'helpers.dart';

/// An overflow is reported as an exception, so opening a screen is the test.
void main() {
  for (final (name, size) in [
    ('small phone', const Size(320, 568)),
    ('phone', const Size(390, 844)),
    ('tablet', const Size(800, 1280)),
  ]) {
    testWidgets('Every screen fits a $name', (tester) async {
      final repository = await startApp(tester, loginAs: 'sara@email.com', screen: size);
      final nav = tester.element(find.byType(NavigationBar)).read<NavigationProvider>();
      for (var tab = 0; tab < 4; tab++) {
        nav.goTo(tab);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'tab $tab');
      }

      final pet = (await tester.runAsync(repository.getPets))!.first;
      final activity = (await tester.runAsync(repository.getOpportunities))!.last;
      for (final (route, arguments) in <(String, Object?)>[
        ('/pet-details', PetDetailsArgs(pet: pet, heroTag: 'test')),
        ('/adoption-form', pet),
        ('/confirmation', null),
        ('/report-stray', null),
        ('/volunteer', null),
        ('/volunteer-form', activity),
        ('/edit-profile', null),
        ('/settings', null),
        ('/admin-dashboard', null),
        ('/manage-animals', null),
        ('/add-animal', pet),
        ('/manage-requests', null),
        ('/manage-reports', null),
        ('/pet-advisor', null),
        ('/sign-up', null),
        ('/login', null),
      ]) {
        await openRoute(tester, route, arguments: arguments);
        expect(tester.takeException(), isNull, reason: route);
      }
    });
  }
}
