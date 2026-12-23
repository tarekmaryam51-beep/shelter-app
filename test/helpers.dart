import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shelter/app.dart';
import 'package:shelter/app_providers.dart';
import 'package:shelter/core/utils/password_hasher.dart';
import 'package:shelter/data/database/app_database.dart';
import 'package:shelter/data/database/seed_data.dart';
import 'package:shelter/data/models/app_user.dart';
import 'package:shelter/data/models/shelter_request.dart';
import 'package:shelter/data/repositories/local_shelter_repository.dart';
import 'package:shelter/data/services/photo_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const password = 'secret1';

/// Opens a real SQLite database. By default it lives in memory; pass a
/// [path] to test that the data is still there after closing it.
Future<Database> openTestDatabase({String path = inMemoryDatabasePath}) async {
  sqfliteFfiInit();
  final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: path);
  // The tests use their own staff password.
  await db.update(
    'users',
    {'password_hash': PasswordHasher.hash(password, 'salt'), 'password_salt': 'salt'},
    where: 'email = ?',
    whereArgs: [SeedData.staffEmail],
  );
  addTearDown(db.close);
  return db;
}

Future<LocalShelterRepository> createRepository() async => LocalShelterRepository(await openTestDatabase());

/// Starts the whole app on a test database, already logged in if [loginAs]
/// is given ('admin@shelter.com' or any email, which is signed up first).
/// Then it opens Home (or the dashboard), unless [openHome] is false.
Future<LocalShelterRepository> startApp(
  WidgetTester tester, {
  String? loginAs,
  bool openHome = true,
  Size? screen,
  PhotoService photos = const PhotoService(),
}) async {
  tester.view.physicalSize = screen ?? const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  late LocalShelterRepository repository;
  late List<SingleChildWidget> providers;
  await tester.runAsync(() async {
    repository = await createRepository();
    if (loginAs == SeedData.staffEmail) {
      await repository.login(loginAs!, password);
    } else if (loginAs != null) {
      await repository.signUp('Sara Ahmed', loginAs, password);
    }
    providers = await createProviders(repository, photos: photos);
  });
  await tester.pumpWidget(MultiProvider(providers: providers, child: const ShelterApp()));
  await settle(tester);
  if (loginAs != null && openHome) {
    final home = loginAs == SeedData.staffEmail ? '/admin-dashboard' : '/main';
    Navigator.of(tester.element(find.byType(Scaffold).last)).pushNamedAndRemoveUntil(home, (_) => false);
    await settle(tester);
  }
  return repository;
}

/// Lets the database finish its work, then waits for the animations.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await settle(tester);
}

/// Types [value] in the field under [label] (or the field with that hint).
Future<void> fillField(WidgetTester tester, String hint, String value) async {
  final field = find.ancestor(of: find.text(hint), matching: find.byType(TextFormField)).first;
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> openRoute(WidgetTester tester, String route, {Object? arguments}) async {
  Navigator.of(tester.element(find.byType(Scaffold).last)).pushNamed(route, arguments: arguments);
  await settle(tester);
}

/// A simple adoption request for the tests.
ShelterRequest adoptionOf(int petId, AppUser user) => ShelterRequest(
      userId: user.id,
      type: RequestType.adoption,
      title: 'Pet $petId – Adoption',
      date: DateTime(2026, 12, 20),
      imagePath: 'assets/images/max.jpg',
      petId: petId,
      contactName: user.name,
      contactPhone: '01012345678',
    );
