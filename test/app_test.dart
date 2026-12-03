import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shelter/app.dart';
import 'package:shelter/data/repositories/shelter_repository.dart';
import 'package:shelter/providers/auth_provider.dart';
import 'package:shelter/providers/navigation_provider.dart';
import 'package:shelter/providers/pets_provider.dart';
import 'package:shelter/providers/requests_provider.dart';
import 'package:shelter/providers/theme_provider.dart';

Widget buildApp() {
  const repository = MockShelterRepository(delay: Duration.zero);
  return MultiProvider(
    providers: [
      Provider<ShelterRepository>.value(value: repository),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider(repository)),
      ChangeNotifierProvider(create: (_) => PetsProvider(repository)..loadPets()),
      ChangeNotifierProvider(create: (_) => RequestsProvider(repository)..loadRequests()),
    ],
    child: const ShelterApp(),
  );
}

void main() {
  testWidgets('Splash → Login shows validation errors', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    expect(find.text('Shelter'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back!'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Login opens Home with pets from mock data', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'maryam@email.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Animal Lover!'), findsOneWidget);
    expect(find.text('Max'), findsWidgets);
  });

  test('Explore filters pets by type and search', () async {
    final provider = PetsProvider(const MockShelterRepository(delay: Duration.zero));
    await provider.loadPets();
    final total = provider.filteredPets.length;

    provider.filterByType(null);
    provider.search('max');
    expect(provider.filteredPets.single.name, 'Max');

    provider.clearFilters();
    expect(provider.filteredPets.length, total);
  });

  testWidgets('Main screens fit a small phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'maryam@email.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    final nav = Provider.of<NavigationProvider>(context, listen: false);
    for (final tab in [NavigationProvider.explore, NavigationProvider.requests, NavigationProvider.profile]) {
      nav.goTo(tab);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tab $tab');
    }
    nav.goTo(NavigationProvider.home);
    await tester.pumpAndSettle();

    for (final route in [
      '/report-stray',
      '/volunteer',
      '/settings',
      '/edit-profile',
      '/add-animal',
      '/admin-dashboard'
    ]) {
      Navigator.of(tester.element(find.byType(Scaffold).last)).pushNamed(route);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
    }
  });
}
