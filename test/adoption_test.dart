import 'package:flutter_test/flutter_test.dart';
import 'package:shelter/data/models/shelter_request.dart';
import 'package:shelter/screens/pet_details/pet_details_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('An adoption application is saved with all of its answers', (tester) async {
    final repository = await startApp(tester, loginAs: 'sara@email.com');
    final max = (await tester.runAsync(repository.getPets))!.firstWhere((pet) => pet.name == 'Max');
    await openRoute(tester, '/pet-details', arguments: PetDetailsArgs(pet: max, heroTag: 'test'));
    await tapText(tester, 'Apply for Adoption');

    await tapText(tester, 'Submit Request');
    expect(find.text('Address is required'), findsOneWidget);
    expect(find.text('Please choose an answer'), findsNWidgets(2));

    await fillField(tester, 'Enter your phone number', '01012345678');
    await fillField(tester, 'Enter your address', '12 Nile St, Cairo');
    await fillField(tester, 'Tell us your reason', 'We have a big garden');
    await tester.ensureVisible(find.text('No').first);
    await tester.tap(find.text('No').first);
    await tester.ensureVisible(find.text('Yes').last);
    await tester.tap(find.text('Yes').last);
    await tapText(tester, 'Submit Request');
    expect(find.text('Request Submitted!'), findsOneWidget);

    final request = await tester.runAsync(() async {
      final user = await repository.getSavedUser();
      return (await repository.getRequests(user!)).single;
    });
    expect(request!.petId, max.id);
    expect(request.address, '12 Nile St, Cairo');
    expect(request.ownsPets, isFalse);
    expect(request.hasSpace, isTrue);
    expect(request.status, RequestStatus.pending);

    // The same pet cannot be requested twice.
    await openRoute(tester, '/pet-details', arguments: PetDetailsArgs(pet: max, heroTag: 'again'));
    expect(find.text('Application Sent'), findsOneWidget);
  });
}
