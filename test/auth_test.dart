import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('Login shows an error for empty fields and for a wrong password', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Get Started');
    await tapText(tester, 'Login');
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'admin@shelter.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong12');
    await tapText(tester, 'Login');
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  testWidgets('Sign up opens Home, and the same email cannot be used again', (tester) async {
    Future<void> signUp() async {
      await tapText(tester, 'Sign Up');
      await tester.enterText(find.byType(TextFormField).at(0), 'Sara Ahmed');
      await tester.enterText(find.byType(TextFormField).at(1), 'sara@email.com');
      await tester.enterText(find.byType(TextFormField).at(2), password);
      await tester.enterText(find.byType(TextFormField).at(3), password);
      await tapText(tester, 'Sign Up');
    }

    await startApp(tester);
    await tapText(tester, 'Get Started');
    await signUp();
    expect(find.text('Hello, Animal Lover!'), findsOneWidget);

    await openRoute(tester, '/login');
    await signUp();
    expect(find.text('An account with this email already exists.'), findsOneWidget);
  });

  testWidgets('A saved session skips the login screen', (tester) async {
    await startApp(tester, loginAs: 'sara@email.com', openHome: false);
    expect(find.text('Hello, Animal Lover!'), findsOneWidget);
  });

  testWidgets('The staff account opens the dashboard', (tester) async {
    await startApp(tester, loginAs: 'admin@shelter.com', openHome: false);
    expect(find.text('Shelter Dashboard'), findsOneWidget);
  });
}
