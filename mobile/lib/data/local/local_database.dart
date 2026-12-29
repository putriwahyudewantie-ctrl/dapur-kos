import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  static const schemaVersion = 1;
  static const fileName = 'dapur_kos.db';

  static const tableMeta = 'meta';
  static const tableCatalog = 'catalog';
  static const tableUserSnapshot = 'user_snapshot';
  static const tableOutbox = 'outbox';

  Database? _database;

  LocalDatabase({Database? database}) {
    _database = database;
  }

  Future<Database> open() async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    final directory = await getApplicationDocumentsDirectory();
    final path = p.join(directory.path, fileName);
    final db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    _database = db;
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE catalog (
        kind TEXT PRIMARY KEY,
        payload_json TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE user_snapshot (
        user_id TEXT NOT NULL,
        kind TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (user_id, kind)
      )
    ''');
    await db.execute('''
      CREATE TABLE outbox (
        seq INTEGER PRIMARY KEY AUTOINCREMENT,
        client_request_id TEXT NOT NULL UNIQUE,
        user_id TEXT NOT NULL,
        method TEXT NOT NULL,
        path TEXT NOT NULL,
        payload_json TEXT,
        created_at TEXT NOT NULL,
        attempts INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'pending',
        last_error TEXT
      )
    ''');
    await db.execute('CREATE INDEX ix_outbox_user_seq ON outbox(user_id, seq)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  Future<T> transaction<T>(Future<T> Function(DatabaseExecutor txn) action) async {
    final db = await open();
    return db.transaction((txn) => action(txn));
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) await db.close();
  }
}
