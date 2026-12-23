import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shelter/core/errors/shelter_exception.dart';
import 'package:shelter/data/database/seed_data.dart';
import 'package:shelter/data/models/pet.dart';
import 'package:shelter/data/models/shelter_request.dart';
import 'package:shelter/data/repositories/local_shelter_repository.dart';

import 'helpers.dart';

Matcher failsWith(String text) => throwsA(isA<ShelterException>().having((e) => e.message, 'message', contains(text)));

void main() {
  test('A new database starts with the pets, activities and staff account', () async {
    final repository = await createRepository();
    expect(await repository.getPets(), hasLength(SeedData.pets.length));
    expect(await repository.getOpportunities(), hasLength(3));
    expect((await repository.login('admin@shelter.com', password)).isAdmin, isTrue);
  });

  test('Sign up saves a hash, never the password itself', () async {
    final db = await openTestDatabase();
    final user = await LocalShelterRepository(db).signUp('Sara', 'sara@email.com', password);
    final row = (await db.query('users', where: 'id = ?', whereArgs: [user.id])).single;
    expect(row.values, isNot(contains(password)));
    expect((row['password_hash'] as String).length, 64);
    expect(user.isAdmin, isFalse);
  });

  test('Login refuses a wrong password, and sign up refuses a used email', () async {
    final repository = await createRepository();
    await repository.signUp('Sara', 'sara@email.com', password);
    await expectLater(repository.login('sara@email.com', 'wrong12'), failsWith('Wrong email or password'));
    await expectLater(repository.login('nobody@email.com', password), failsWith('Wrong email or password'));
    await expectLater(repository.signUp('Other', 'SARA@email.com', password), failsWith('already exists'));
    expect((await repository.login('SARA@email.com', password)).name, 'Sara');
  });

  test('Everything is still there after the app is closed and opened again', () async {
    final folder = await Directory.systemTemp.createTemp('shelter_test');
    addTearDown(() => folder.delete(recursive: true));
    final path = p.join(folder.path, 'shelter.db');

    final db = await openTestDatabase(path: path);
    final before = LocalShelterRepository(db);
    final user = await before.signUp('Sara', 'sara@email.com', password);
    await before.addRequest(adoptionOf(1, user));
    await before.setFavorite(user.id, 2, true);
    await before.saveSetting('dark_mode', 'true');
    await db.close();

    final after = LocalShelterRepository(await openTestDatabase(path: path));
    expect((await after.getSavedUser())?.email, 'sara@email.com');
    expect((await after.getRequests(user)).single.contactPhone, '01012345678');
    expect(await after.getFavoriteIds(user.id), {2});
    expect(await after.getSetting('dark_mode'), 'true');
    await after.logout();
    expect(await after.getSavedUser(), isNull);
  });

  test('Pets can be added, edited and deleted', () async {
    final repository = await createRepository();
    final added = await repository.addPet(SeedData.pets.first);
    await repository.updatePet(added.copyWith(status: PetStatus.underTreatment));
    expect((await repository.getPets()).last.status, PetStatus.underTreatment);
    await repository.deletePet(added.id);
    expect((await repository.getPets()).any((pet) => pet.id == added.id), isFalse);
  });

  test('A customer sees only their own requests, the staff see all', () async {
    final repository = await createRepository();
    final sara = await repository.signUp('Sara', 'sara@email.com', password);
    final omar = await repository.signUp('Omar', 'omar@email.com', password);
    final staff = await repository.login('admin@shelter.com', password);
    await repository.addRequest(adoptionOf(1, sara));
    await repository.addRequest(adoptionOf(1, omar));
    expect((await repository.getRequests(sara)).single.contactName, 'Sara');
    expect(await repository.getRequests(staff), hasLength(2));
    await expectLater(repository.addRequest(adoptionOf(1, sara)), failsWith('already applied'));
  });

  test('Approving an adoption hides the pet and rejects the other applications', () async {
    final repository = await createRepository();
    final sara = await repository.signUp('Sara', 'sara@email.com', password);
    final omar = await repository.signUp('Omar', 'omar@email.com', password);
    await repository.addRequest(adoptionOf(1, sara));
    await repository.addRequest(adoptionOf(1, omar));

    final request = (await repository.getRequests(sara)).single;
    await repository.updateRequestStatus(request, RequestStatus.approved);
    expect((await repository.getPets()).first.status, PetStatus.adopted);
    expect((await repository.getRequests(omar)).single.status, RequestStatus.rejected);

    // The customer is told about the change until they open the request.
    final approved = (await repository.getRequests(sara)).single;
    expect(approved.hasUpdate, isTrue);
    await repository.markRequestSeen(approved.id);
    expect((await repository.getRequests(sara)).single.hasUpdate, isFalse);

    // Taking the approval back makes the pet available again.
    await repository.updateRequestStatus(approved, RequestStatus.pending);
    expect((await repository.getPets()).first.isAvailable, isTrue);
  });

  test('The dashboard counts the real rows', () async {
    final repository = await createRepository();
    final sara = await repository.signUp('Sara', 'sara@email.com', password);
    await repository.addRequest(adoptionOf(1, sara));
    final stats = await repository.getDashboardStats();
    expect(stats.totalAnimals, SeedData.pets.length);
    expect(stats.pendingRequests, 1);
    expect(stats.newReports, 0);
  });

  test('A closed database gives a clear message instead of a crash', () async {
    final db = await openTestDatabase();
    await db.close();
    await expectLater(LocalShelterRepository(db).getPets(), failsWith('Please try again'));
  });
}
