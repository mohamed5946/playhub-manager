import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'models.dart';

class UserRepository {
  final Database db;
  UserRepository(this.db);

  Future<User?> findByUsername(String username) async {
    final rows = await db.query(
      'users',
      where: 'username = ? AND is_active = 1',
      whereArgs: [username],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  Future<User?> findById(String id) async {
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  Future<void> insert(User u) async {
    await db.insert('users', u.toMap());
  }

  Future<void> updatePassword(String id, String hash, String salt,
      {required bool mustChange}) async {
    await db.update(
      'users',
      {
        'password_hash': hash,
        'salt': salt,
        'must_change_password': mustChange ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

class StationRepository {
  final Database db;
  StationRepository(this.db);

  Future<List<Station>> all() async {
    final rows = await db.query('stations', orderBy: 'created_at ASC');
    return rows.map(Station.fromMap).toList();
  }

  Future<Station?> findById(String id) async {
    final rows = await db.query('stations', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Station.fromMap(rows.first);
  }

  Future<void> insert(Station s) => db.insert('stations', s.toMap());

  Future<void> update(Station s) async {
    await db.update('stations', s.toMap(),
        where: 'id = ?', whereArgs: [s.id]);
  }

  Future<void> updateStatus(String id, StationStatus status) async {
    await db.update('stations', {'status': status.name},
        where: 'id = ?', whereArgs: [id]);
  }
}

class SessionRepository {
  final Database db;
  SessionRepository(this.db);

  Future<GameSession?> activeByStation(String stationId) async {
    final rows = await db.query(
      'sessions',
      where: 'station_id = ? AND status IN (?, ?)',
      whereArgs: [stationId, SessionStatus.running.name, SessionStatus.paused.name],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GameSession.fromMap(rows.first);
  }

  Future<List<GameSession>> allActive() async {
    final rows = await db.query(
      'sessions',
      where: 'status IN (?, ?)',
      whereArgs: [SessionStatus.running.name, SessionStatus.paused.name],
    );
    return rows.map(GameSession.fromMap).toList();
  }

  Future<void> insert(GameSession s) => db.insert('sessions', s.toMap());

  Future<void> update(GameSession s) async {
    await db.update('sessions', s.toMap(),
        where: 'id = ?', whereArgs: [s.id]);
  }

  Future<int> playMinutesToday() async {
    final startOfDay = DateTime.now();
    final start = DateTime(startOfDay.year, startOfDay.month, startOfDay.day)
        .millisecondsSinceEpoch;
    final rows = await db.rawQuery(
      'SELECT SUM((COALESCE(ended_at, ?) - started_at) / 60000 - paused_total_seconds/60) AS m '
      'FROM sessions WHERE started_at >= ?',
      [DateTime.now().millisecondsSinceEpoch, start],
    );
    return (rows.first['m'] as int?) ?? 0;
  }
}

class InvoiceRepository {
  final Database db;
  InvoiceRepository(this.db);

  Future<void> insert(Invoice i) => db.insert('invoices', i.toMap());

  Future<(int totalPiasters, int count)> todayTotals() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .millisecondsSinceEpoch;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(total_piasters),0) t, COUNT(*) c '
      'FROM invoices WHERE created_at >= ?',
      [start],
    );
    return ((rows.first['t'] as int), (rows.first['c'] as int));
  }
}

class AuditRepository {
  final Database db;
  AuditRepository(this.db);

  Future<void> log({
    String? userId,
    required String action,
    required String entity,
    String? entityId,
    String? oldValue,
    String? newValue,
  }) async {
    await db.insert('audit_log', {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'user_id': userId,
      'action': action,
      'entity': entity,
      'entity_id': entityId,
      'old_value': oldValue,
      'new_value': newValue,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }
}