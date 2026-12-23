import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'seed_data.dart';

/// Opens the SQLite database and creates its tables the first time.
abstract final class AppDatabase {
  static const String fileName = 'shelter.db';
  static const int version = 1;

  /// [factory] and [path] are only passed by the tests.
  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        // SQLite checks foreign keys only when this is switched on.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          for (final table in _tables) {
            await db.execute(table);
          }
          await SeedData.insert(db);
        },
      ),
    );
  }

  static const List<String> _tables = [
    '''
    CREATE TABLE users (
      id            INTEGER PRIMARY KEY AUTOINCREMENT,
      name          TEXT NOT NULL,
      email         TEXT NOT NULL UNIQUE COLLATE NOCASE,
      phone         TEXT NOT NULL DEFAULT '',
      password_hash TEXT NOT NULL,
      password_salt TEXT NOT NULL,
      role          TEXT NOT NULL DEFAULT 'customer'
    )''',
    '''
    CREATE TABLE pets (
      id           INTEGER PRIMARY KEY AUTOINCREMENT,
      name         TEXT NOT NULL,
      type         TEXT NOT NULL,
      age_years    INTEGER NOT NULL,
      gender       TEXT NOT NULL,
      health       TEXT NOT NULL,
      location     TEXT NOT NULL,
      description  TEXT NOT NULL,
      image_path   TEXT NOT NULL,
      shelter_name TEXT NOT NULL,
      status       TEXT NOT NULL DEFAULT 'available',
      is_featured  INTEGER NOT NULL DEFAULT 0,
      size         TEXT NOT NULL,
      energy       TEXT NOT NULL
    )''',
    '''
    CREATE TABLE favorites (
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      pet_id  INTEGER NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
      PRIMARY KEY (user_id, pet_id)
    )''',
    '''
    CREATE TABLE opportunities (
      id         INTEGER PRIMARY KEY AUTOINCREMENT,
      title      TEXT NOT NULL,
      date       TEXT NOT NULL,
      place      TEXT NOT NULL,
      image_path TEXT NOT NULL
    )''',
    // Adoption applications, stray reports and volunteer applications.
    // The last columns are used only by the type that needs them.
    '''
    CREATE TABLE requests (
      id               INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id          INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      type             TEXT NOT NULL,
      title            TEXT NOT NULL,
      image_path       TEXT NOT NULL,
      status           TEXT NOT NULL DEFAULT 'pending',
      created_at       TEXT NOT NULL,
      has_update       INTEGER NOT NULL DEFAULT 0,
      pet_id           INTEGER REFERENCES pets(id) ON DELETE SET NULL,
      opportunity_id   INTEGER REFERENCES opportunities(id) ON DELETE SET NULL,
      contact_name     TEXT,
      contact_phone    TEXT,
      address          TEXT,
      owns_pets        INTEGER,
      has_space        INTEGER,
      has_experience   INTEGER,
      reason           TEXT,
      animal_type      TEXT,
      animal_condition TEXT,
      location         TEXT,
      description      TEXT
    )''',
    'CREATE INDEX idx_requests_user ON requests(user_id)',
    // Small app settings: who is logged in, dark mode, notifications.
    '''
    CREATE TABLE settings (
      key   TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )''',
  ];
}
