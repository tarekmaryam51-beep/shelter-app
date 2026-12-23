import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('A volunteer application is saved once per activity', (tester) async {
    final repository = await startApp(tester, loginAs: 'sara@email.com');
    await openRoute(tester, '/volunteer');
    await tapText(tester, 'Join Us');
    expect(find.text('Please choose an opportunity first.'), findsOneWidget);

    await tapText(tester, 'Feeding Animals');
    await tapText(tester, 'Join Us');
    await tapText(tester, 'No');
    await fillField(tester, 'Enter your phone number', '01012345678');
    await fillField(tester, 'Tell us your reason', 'I love helping animals');
    await tapText(tester, 'Submit Application');
    expect(find.text('Request Submitted!'), findsOneWidget);

    final request = await tester.runAsync(() async {
      final user = await repository.getSavedUser();
      return (await repository.getRequests(user!)).single;
    });
    expect(request!.title, 'Feeding Animals');
    expect(request.hasExperience, isFalse);

    await openRoute(tester, '/volunteer');
    expect(find.text('Applied'), findsOneWidget);
    await tapText(tester, 'Feeding Animals');
    await tapText(tester, 'Join Us');
    expect(find.text('You already applied for this activity.'), findsOneWidget);
  });
}
