import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('Edit Profile saves the new phone number', (tester) async {
    final repository = await startApp(tester, loginAs: 'sara@email.com');
    await openRoute(tester, '/edit-profile');
    await tapText(tester, 'Save Changes');
    expect(find.text('Phone number is required'), findsOneWidget);

    await fillField(tester, 'Enter your phone number', '01012345678');
    await tapText(tester, 'Save Changes');
    final saved = await tester.runAsync(repository.getSavedUser);
    expect(saved?.phone, '01012345678');
  });

  testWidgets('Dark mode is saved in the database', (tester) async {
    final repository = await startApp(tester, loginAs: 'sara@email.com');
    await openRoute(tester, '/settings');
    await tapText(tester, 'Dark mode');
    expect(await tester.runAsync(() => repository.getSetting('dark_mode')), 'true');
  });

  testWidgets('Log out asks first, then returns to Login', (tester) async {
    final repository = await startApp(tester, loginAs: 'sara@email.com');
    await tapText(tester, 'Profile');
    await tapText(tester, 'Log Out');
    await tapText(tester, 'Log Out');
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(await tester.runAsync(repository.getSavedUser), isNull);
  });
}
