import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shelter/app.dart';
import 'package:shelter/data/advisor/pet_matcher.dart';
import 'package:shelter/data/mock/mock_data.dart';
import 'package:shelter/data/models/pet.dart';
import 'package:shelter/data/models/pet_match.dart';
import 'package:shelter/data/models/shelter_request.dart';
import 'package:shelter/data/repositories/shelter_repository.dart';
import 'package:shelter/providers/advisor_provider.dart';
import 'package:shelter/providers/auth_provider.dart';
import 'package:shelter/providers/navigation_provider.dart';
import 'package:shelter/providers/pets_provider.dart';
import 'package:shelter/providers/requests_provider.dart';
import 'package:shelter/providers/theme_provider.dart';
import 'package:shelter/screens/pet_details/pet_details_screen.dart';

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

Future<void> login(WidgetTester tester, String email) async {
  await tester.tap(find.text('Get Started'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), '123456');
  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();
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

    // The clock and battery stay readable: dark on light, light in dark mode.
    Brightness? statusIcons() => SystemChrome.latestStyle?.statusBarIconBrightness;
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(statusIcons(), Brightness.dark);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'maryam@email.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Animal Lover!'), findsOneWidget);
    expect(find.text('Max'), findsWidgets);

    expect(statusIcons(), Brightness.dark);
    final context = tester.element(find.text('Hello, Animal Lover!'));
    Provider.of<ThemeProvider>(context, listen: false).toggle(true);
    await tester.pumpAndSettle();
    expect(statusIcons(), Brightness.light);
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
      '/admin-dashboard',
      '/manage-animals',
      '/manage-requests',
      '/manage-reports',
    ]) {
      Navigator.of(tester.element(find.byType(Scaffold).last)).pushNamed(route);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
    }

    for (final pet in MockData.pets) {
      Navigator.of(tester.element(find.byType(Scaffold).last))
          .pushNamed('/pet-details', arguments: PetDetailsArgs(pet: pet, heroTag: 'test-${pet.id}'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: pet.name);
    }
  });

  testWidgets('Volunteer form → Confirmation → My Requests shows the application', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await login(tester, 'maryam@email.com');
    await tester.tap(find.text('Volunteer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feeding Animals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join Us'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('No'));
    await tester.enterText(find.byType(TextFormField).last, 'I love helping animals');
    await tester.ensureVisible(find.text('Submit Application'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Application'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View My Requests'));
    await tester.pumpAndSettle();

    // The Volunteer tab is already open on the new application.
    expect(find.text('Feeding Animals'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
  });

  testWidgets('Admin opens Manage Requests and approves one', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await login(tester, 'admin@shelter.com');
    await tester.tap(find.text('Manage Requests'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Max – Adoption'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Approved'));
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);
  });

  testWidgets('Clear filters also empties the search box', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await login(tester, 'maryam@email.com');
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'zzz');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('zzz'), findsNothing);
    expect(find.text('Lamis'), findsWidgets);
  });

  test('Refreshing keeps submitted requests and status changes', () async {
    final provider = RequestsProvider(const MockShelterRepository(delay: Duration.zero));
    await provider.loadRequests();
    provider.addRequest(type: RequestType.rescue, title: 'New report', imagePath: 'x');
    provider.updateStatus('r1', RequestStatus.approved);
    await provider.loadRequests();
    expect(provider.byType(RequestType.rescue).first.title, 'New report');
    expect(provider.byType(RequestType.adoption).single.status, RequestStatus.approved);
  });

  test('Animals marked not available are hidden from customers', () async {
    final provider = PetsProvider(const MockShelterRepository(delay: Duration.zero));
    await provider.loadPets();
    final pet = MockData.pets.first;
    provider.setAvailable(pet.id, false);
    expect(provider.filteredPets.any((p) => p.name == pet.name), isFalse);
    expect(provider.allPets.any((p) => p.name == pet.name), isTrue);
  });

  testWidgets('Report form errors disappear once the fields are filled', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await login(tester, 'sara@email.com');
    await tester.tap(find.text('Report a Stray'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit Report'));
    await tester.tap(find.text('Submit Report'));
    await tester.pumpAndSettle();
    expect(find.text('Please add a photo'), findsOneWidget);
    expect(find.text('Location is required'), findsOneWidget);

    await tester.ensureVisible(find.text('Upload Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload Photo'));
    await tester.enterText(find.byType(TextFormField).first, 'Nasr City');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select type'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cat'));
    await tester.pumpAndSettle();
    expect(find.text('Please add a photo'), findsNothing);
    expect(find.text('Location is required'), findsNothing);
    expect(find.text('Animal type is required'), findsNothing);
    expect(find.text('Condition is required'), findsOneWidget);

    // The keyboard must not open again after the options sheet closes.
    expect(tester.testTextInput.isVisible, isFalse);
  });

  test('Shelter AI suggests a calm cat for a small city apartment', () {
    const prefs = PetPreferences(
      space: HomeSpace.smallApartment,
      neighbourhood: Neighbourhood.busyCity,
      time: TimeAtHome.rarely,
      energy: PetEnergy.calm,
      preference: PetPreference.cat,
    );
    final matches = PetMatcher.rank(prefs, MockData.pets);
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
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await login(tester, 'sara@email.com');

    await tester.tap(find.text('Ask Shelter AI for a match'));
    await tester.pumpAndSettle();
    for (final answer in ['House with a garden', 'Quiet area', 'Most of the day', 'Very active', 'Dog']) {
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
    }
    expect(find.text('Here are your best matches:'), findsOneWidget);
    expect(find.text('Bold'), findsOneWidget);
    expect(find.textContaining('% match'), findsNWidgets(2));
  });
}
