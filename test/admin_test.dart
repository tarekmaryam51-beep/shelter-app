import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelter/data/models/pet.dart';

import 'helpers.dart';

void main() {
  testWidgets('Approve, then the pet is adopted and the numbers change', (tester) async {
    final repository = await startApp(tester);
    await tester.runAsync(() async {
      final sara = await repository.signUp('Sara Ahmed', 'sara@email.com', password);
      await repository.addRequest(adoptionOf(1, sara));
    });
    await tapText(tester, 'Get Started');
    await tester.enterText(find.byType(TextFormField).at(0), 'admin@shelter.com');
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tapText(tester, 'Login');

    await tapText(tester, 'Manage Requests');
    await tapText(tester, 'Pet 1 – Adoption');
    expect(find.text('Sara Ahmed'), findsOneWidget);
    await tapText(tester, 'Mark as Approved');
    expect(find.text('Approved'), findsOneWidget);

    final pet = (await tester.runAsync(repository.getPets))!.first;
    expect(pet.status, PetStatus.adopted);
    final stats = await tester.runAsync(repository.getDashboardStats);
    expect(stats!.pendingRequests, 0);
  });

  testWidgets('An animal can be edited, hidden and deleted', (tester) async {
    final repository = await startApp(tester, loginAs: 'admin@shelter.com');
    Future<Pet> lamis() async => (await tester.runAsync(repository.getPets))!.first;

    await tapText(tester, 'Manage Animals');
    await tester.tap(find.byTooltip('Options for Lamis'));
    await settle(tester);
    await tapText(tester, 'Edit');
    await tester.enterText(find.byType(TextFormField).first, 'Luna');
    await tapText(tester, 'Save Animal');
    expect((await lamis()).name, 'Luna');
    expect((await lamis()).ageYears, 4);

    await tester.tap(find.byTooltip('Options for Luna'));
    await settle(tester);
    await tapText(tester, 'Mark as Under treatment');
    expect((await lamis()).status, PetStatus.underTreatment);

    await tester.tap(find.byTooltip('Options for Luna'));
    await settle(tester);
    await tapText(tester, 'Delete');
    await tapText(tester, 'Delete');
    expect((await lamis()).name, isNot('Luna'));
  });
}
