import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shelter/data/models/shelter_request.dart';
import 'package:shelter/data/repositories/local_shelter_repository.dart';
import 'package:shelter/providers/requests_provider.dart';

import 'helpers.dart';

/// Opens My Requests with one adoption request, "Pet 1 – Adoption".
Future<LocalShelterRepository> openWithRequest(WidgetTester tester, {RequestStatus? changedTo}) async {
  final repository = await startApp(tester, loginAs: 'sara@email.com');
  await tester.runAsync(() async {
    final user = (await repository.getSavedUser())!;
    await repository.addRequest(adoptionOf(1, user));
    if (changedTo != null) {
      await repository.updateRequestStatus((await repository.getRequests(user)).single, changedTo);
    }
  });
  await tapText(tester, 'Requests');
  final provider = tester.element(find.text('My Requests')).read<RequestsProvider>();
  await tester.runAsync(provider.loadRequests);
  await settle(tester);
  return repository;
}

void main() {
  testWidgets('A pending request can be opened and cancelled', (tester) async {
    await openWithRequest(tester);
    await tapText(tester, 'Pet 1 – Adoption');
    expect(find.text('01012345678'), findsOneWidget);
    await tapText(tester, 'Cancel Request');
    await tapText(tester, 'Yes, cancel it');
    expect(find.text('Pet 1 – Adoption'), findsNothing);
    expect(find.text('No adoption requests yet'), findsOneWidget);
  });

  testWidgets('An answered request shows an update until it is opened', (tester) async {
    await openWithRequest(tester, changedTo: RequestStatus.approved);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('New update'), findsOneWidget);
    await tapText(tester, 'Pet 1 – Adoption');
    expect(find.text('Cancel Request'), findsNothing);
    await tester.tapAt(const Offset(10, 10)); // close the sheet
    await settle(tester);
    expect(find.text('New update'), findsNothing);
  });
}
