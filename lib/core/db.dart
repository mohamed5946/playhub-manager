import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final dbProvider = Provider<Database>((ref) {
  throw UnimplementedError('dbProvider must be overridden in main()');
});

Future<Database> openDatabase() async {
  final dir = await getApplicationSupportDirectory();
  final file = p.join(dir.path, 'playhub.db');
  return databaseFactory.openDatabase(
    file,
    options: OpenDatabaseOptions(
      version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    ),
  );
}

Future<void> _onCreate(Database db, int version) async {
  await db.execute('''
    CREATE TABLE app_meta(
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''');

  await db.execute('''
    CREATE TABLE users(
      id TEXT PRIMARY KEY,
      username TEXT UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL,
      role TEXT NOT NULL,
      must_change_password INTEGER NOT NULL DEFAULT 0,
      is_active INTEGER NOT NULL DEFAULT 1,
      created_at INTEGER NOT NULL
    )
  ''');

  await db.execute('''
    CREATE TABLE stations(
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      platform TEXT NOT NULL,
      hourly_rate_piasters INTEGER NOT NULL,
      status TEXT NOT NULL,
      notes TEXT,
      created_at INTEGER NOT NULL
    )
  ''');

  await db.execute('''
    CREATE TABLE sessions(
      id TEXT PRIMARY KEY,
      station_id TEXT NOT NULL,
      user_id TEXT NOT NULL,
      type TEXT NOT NULL,
      status TEXT NOT NULL,
      started_at INTEGER NOT NULL,
      ended_at INTEGER,
      paused_at INTEGER,
      paused_total_seconds INTEGER NOT NULL DEFAULT 0,
      hourly_rate_snapshot_piasters INTEGER NOT NULL,
      rounding_minutes INTEGER NOT NULL DEFAULT 1,
      notes TEXT,
      FOREIGN KEY(station_id) REFERENCES stations(id),
      FOREIGN KEY(user_id) REFERENCES users(id)
    )
  ''');

  await db.execute('''
    CREATE TABLE invoices(
      id TEXT PRIMARY KEY,
      session_id TEXT,
      subtotal_piasters INTEGER NOT NULL,
      total_piasters INTEGER NOT NULL,
      paid_piasters INTEGER NOT NULL,
      payment_method TEXT NOT NULL,
      status TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      created_by_user_id TEXT NOT NULL,
      notes TEXT,
      FOREIGN KEY(session_id) REFERENCES sessions(id),
      FOREIGN KEY(created_by_user_id) REFERENCES users(id)
    )
  ''');

  await db.execute('''
    CREATE TABLE audit_log(
      id TEXT PRIMARY KEY,
      user_id TEXT,
      action TEXT NOT NULL,
      entity TEXT NOT NULL,
      entity_id TEXT,
      old_value TEXT,
      new_value TEXT,
      created_at INTEGER NOT NULL
    )
  ''');

  await db.execute(
    'CREATE INDEX idx_sessions_station ON sessions(station_id, status)',
  );
  await db.execute(
    'CREATE INDEX idx_invoices_created ON invoices(created_at)',
  );
}