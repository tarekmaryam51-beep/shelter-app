import 'package:sqflite/sqflite.dart';

import '../../core/errors/shelter_exception.dart';
import '../../core/utils/password_hasher.dart';
import '../advisor/pet_matcher.dart';
import '../models/app_user.dart';
import '../models/dashboard_stats.dart';
import '../models/pet.dart';
import '../models/pet_match.dart';
import '../models/shelter_request.dart';
import '../models/volunteer_opportunity.dart';
import 'shelter_repository.dart';

/// Saves and loads everything from the SQLite database on the phone.
class LocalShelterRepository implements ShelterRepository {
  const LocalShelterRepository(this._db);

  final Database _db;

  static const String _sessionKey = 'session_user_id';

  /// Runs [action] and turns a database error into a message for the user.
  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DatabaseException {
      throw const ShelterException('Something went wrong with the saved data. Please try again.');
    }
  }

  // ---------------------------------------------------------------- Accounts

  @override
  Future<AppUser> login(String email, String password) => _run(() async {
        final rows = await _db.query('users', where: 'email = ?', whereArgs: [email]);
        // The same message for both cases, so nobody can guess which emails exist.
        const wrong = ShelterException('Wrong email or password.');
        if (rows.isEmpty) throw wrong;
        final hash = PasswordHasher.hash(password, rows.first['password_salt'] as String);
        if (hash != rows.first['password_hash']) throw wrong;

        final user = AppUser.fromMap(rows.first);
        await saveSetting(_sessionKey, '${user.id}');
        return user;
      });

  @override
  Future<AppUser> signUp(String name, String email, String password) => _run(() async {
        await _checkEmailIsFree(email);
        final salt = PasswordHasher.newSalt();
        final id = await _db.insert('users', {
          'name': name,
          'email': email,
          'password_hash': PasswordHasher.hash(password, salt),
          'password_salt': salt,
        });
        await saveSetting(_sessionKey, '$id');
        return AppUser(id: id, name: name, email: email);
      });

  @override
  Future<AppUser> updateUser(AppUser user) => _run(() async {
        await _checkEmailIsFree(user.email, exceptId: user.id);
        await _db.update(
          'users',
          {'name': user.name, 'email': user.email, 'phone': user.phone},
          where: 'id = ?',
          whereArgs: [user.id],
        );
        return user;
      });

  Future<void> _checkEmailIsFree(String email, {int exceptId = 0}) async {
    final rows = await _db.query('users', where: 'email = ? AND id != ?', whereArgs: [email, exceptId]);
    if (rows.isNotEmpty) throw const ShelterException('An account with this email already exists.');
  }

  @override
  Future<void> logout() => _run(() => _db.delete('settings', where: 'key = ?', whereArgs: [_sessionKey]));

  @override
  Future<AppUser?> getSavedUser() => _run(() async {
        final id = await getSetting(_sessionKey);
        if (id == null) return null;
        final rows = await _db.query('users', where: 'id = ?', whereArgs: [int.parse(id)]);
        return rows.isEmpty ? null : AppUser.fromMap(rows.first);
      });

  // -------------------------------------------------------------------- Pets

  @override
  Future<List<Pet>> getPets() => _run(() async {
        final rows = await _db.query('pets', orderBy: 'id');
        return rows.map(Pet.fromMap).toList();
      });

  @override
  Future<Pet> addPet(Pet pet) => _run(() async {
        final id = await _db.insert('pets', pet.toMap());
        return pet.copyWith(id: id);
      });

  @override
  Future<void> updatePet(Pet pet) => _run(() => _db.update('pets', pet.toMap(), where: 'id = ?', whereArgs: [pet.id]));

  @override
  Future<void> deletePet(int petId) => _run(() => _db.delete('pets', where: 'id = ?', whereArgs: [petId]));

  @override
  Future<Set<int>> getFavoriteIds(int userId) => _run(() async {
        final rows = await _db.query('favorites', where: 'user_id = ?', whereArgs: [userId]);
        return rows.map((row) => row['pet_id'] as int).toSet();
      });

  @override
  Future<void> setFavorite(int userId, int petId, bool isFavorite) => _run(() async {
        if (isFavorite) {
          await _db.insert(
            'favorites',
            {'user_id': userId, 'pet_id': petId},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        } else {
          await _db.delete('favorites', where: 'user_id = ? AND pet_id = ?', whereArgs: [userId, petId]);
        }
      });

  // ----------------------------------------------------------- Opportunities

  @override
  Future<List<VolunteerOpportunity>> getOpportunities() => _run(() async {
        final rows = await _db.query('opportunities', orderBy: 'id');
        return rows.map(VolunteerOpportunity.fromMap).toList();
      });

  // ---------------------------------------------------------------- Requests

  @override
  Future<List<ShelterRequest>> getRequests(AppUser user) => _run(() async {
        final rows = await _db.query(
          'requests',
          where: user.isAdmin ? null : 'user_id = ?',
          whereArgs: user.isAdmin ? null : [user.id],
          orderBy: 'id DESC', // newest first
        );
        return rows.map(ShelterRequest.fromMap).toList();
      });

  @override
  Future<void> addRequest(ShelterRequest request) => _run(() async {
        await _checkNotSentBefore(request);
        await _db.insert('requests', request.toMap());
      });

  /// One open application per pet or activity is enough.
  Future<void> _checkNotSentBefore(ShelterRequest request) async {
    if (request.petId == null && request.opportunityId == null) return;
    final column = request.petId != null ? 'pet_id' : 'opportunity_id';
    final rows = await _db.query(
      'requests',
      where: "user_id = ? AND $column = ? AND status != 'rejected'",
      whereArgs: [request.userId, request.petId ?? request.opportunityId],
    );
    if (rows.isNotEmpty) {
      throw const ShelterException('You already applied. Follow your request in My Requests.');
    }
  }

  @override
  Future<void> updateRequestStatus(ShelterRequest request, RequestStatus status) => _run(
        // A transaction: either all of these changes are saved, or none.
        () => _db.transaction((txn) async {
          await txn.update(
            'requests',
            {'status': status.name, 'has_update': 1},
            where: 'id = ?',
            whereArgs: [request.id],
          );
          if (request.petId == null) return;

          if (status == RequestStatus.approved) {
            // The pet found a home: hide it, and reject the other applications for it.
            await _setPetStatus(txn, request.petId!, PetStatus.adopted);
            await txn.update(
              'requests',
              {'status': RequestStatus.rejected.name, 'has_update': 1},
              where: "pet_id = ? AND id != ? AND status != 'rejected'",
              whereArgs: [request.petId, request.id],
            );
          } else if (request.status == RequestStatus.approved) {
            // The approval was taken back, so the pet needs a home again.
            await _setPetStatus(txn, request.petId!, PetStatus.available);
          }
        }),
      );

  Future<void> _setPetStatus(Transaction txn, int petId, PetStatus status) =>
      txn.update('pets', {'status': status.name}, where: 'id = ?', whereArgs: [petId]);

  @override
  Future<void> markRequestSeen(int requestId) =>
      _run(() => _db.update('requests', {'has_update': 0}, where: 'id = ?', whereArgs: [requestId]));

  @override
  Future<void> deleteRequest(int requestId) =>
      _run(() => _db.delete('requests', where: 'id = ?', whereArgs: [requestId]));

  // --------------------------------------------------------------- Dashboard

  @override
  Future<DashboardStats> getDashboardStats() => _run(() async {
        Future<int> count(String from) async =>
            Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM $from')) ?? 0;

        return DashboardStats(
          totalAnimals: await count('pets'),
          available: await count("pets WHERE status = 'available'"),
          pendingRequests: await count("requests WHERE type != 'rescue' AND status = 'pending'"),
          newReports: await count("requests WHERE type = 'rescue' AND status = 'pending'"),
        );
      });

  // ---------------------------------------------------------------- Settings

  @override
  Future<String?> getSetting(String key) => _run(() async {
        final rows = await _db.query('settings', where: 'key = ?', whereArgs: [key]);
        return rows.isEmpty ? null : rows.first['value'] as String;
      });

  @override
  Future<void> saveSetting(String key, String value) => _run(
        () => _db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace),
      );

  // -------------------------------------------------------------- Shelter AI

  @override
  Future<List<PetMatch>> recommendPets(PetPreferences prefs, List<Pet> pets) async => PetMatcher.rank(prefs, pets);
}
