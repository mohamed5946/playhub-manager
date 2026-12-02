import 'package:uuid/uuid.dart';

import 'models.dart';
import 'money.dart';
import 'repositories.dart';

class AuthService {
  final UserRepository _users;
  final AuditRepository _audit;
  AuthService(this._users, this._audit);

  Future<User> login(String username, String password) async {
    final u = await _users.findByUsername(username);
    if (u == null) {
      await _audit.log(action: 'login_failed', entity: 'user', newValue: username);
      throw AuthException('اسم المستخدم غير موجود');
    }
    if (!PasswordHasher.verify(password, u.salt, u.passwordHash)) {
      await _audit.log(
        userId: u.id,
        action: 'login_failed',
        entity: 'user',
        entityId: u.id,
      );
      throw AuthException('كلمة المرور غير صحيحة');
    }
    await _audit.log(userId: u.id, action: 'login_success', entity: 'user', entityId: u.id);
    return u;
  }

  Future<void> changePassword(User u, String newPassword) async {
    if (newPassword.length < 4) {
      throw AuthException('كلمة المرور يجب أن تكون 4 أحرف على الأقل');
    }
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(newPassword, salt);
    await _users.updatePassword(u.id, hash, salt, mustChange: false);
    await _audit.log(
      userId: u.id,
      action: 'password_changed',
      entity: 'user',
      entityId: u.id,
    );
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class SessionService {
  final SessionRepository _sessions;
  final StationRepository _stations;
  final AuditRepository _audit;
  SessionService(this._sessions, this._stations, this._audit);

  Future<GameSession> startSession({
    required Station station,
    required User operator_,
    required SessionType type,
    int roundingMinutes = 1,
  }) async {
    final existing = await _sessions.activeByStation(station.id);
    if (existing != null) {
      throw StateError('هذا الجهاز عليه جلسة نشطة بالفعل');
    }
    final s = GameSession(
      id: const Uuid().v4(),
      stationId: station.id,
      userId: operator_.id,
      type: type,
      status: SessionStatus.running,
      startedAt: DateTime.now(),
      endedAt: null,
      pausedAt: null,
      pausedTotalSeconds: 0,
      hourlyRateSnapshotPiasters: station.hourlyRatePiasters,
      roundingMinutes: roundingMinutes,
      notes: null,
    );
    await _sessions.insert(s);
    await _stations.updateStatus(station.id, StationStatus.running);
    await _audit.log(
      userId: operator_.id,
      action: 'session_started',
      entity: 'session',
      entityId: s.id,
    );
    return s;
  }

  Future<GameSession> pause(GameSession s, User operator_) async {
    if (s.status != SessionStatus.running) throw StateError('الجلسة ليست نشطة');
    final updated = GameSession(
      id: s.id,
      stationId: s.stationId,
      userId: s.userId,
      type: s.type,
      status: SessionStatus.paused,
      startedAt: s.startedAt,
      endedAt: null,
      pausedAt: DateTime.now(),
      pausedTotalSeconds: s.pausedTotalSeconds,
      hourlyRateSnapshotPiasters: s.hourlyRateSnapshotPiasters,
      roundingMinutes: s.roundingMinutes,
      notes: s.notes,
    );
    await _sessions.update(updated);
    await _stations.updateStatus(s.stationId, StationStatus.paused);
    return updated;
  }

  Future<GameSession> resume(GameSession s, User operator_) async {
    if (s.status != SessionStatus.paused || s.pausedAt == null) {
      throw StateError('الجلسة ليست موقوفة');
    }
    final pauseSeconds = DateTime.now().difference(s.pausedAt!).inSeconds;
    final updated = GameSession(
      id: s.id,
      stationId: s.stationId,
      userId: s.userId,
      type: s.type,
      status: SessionStatus.running,
      startedAt: s.startedAt,
      endedAt: null,
      pausedAt: null,
      pausedTotalSeconds: s.pausedTotalSeconds + pauseSeconds,
      hourlyRateSnapshotPiasters: s.hourlyRateSnapshotPiasters,
      roundingMinutes: s.roundingMinutes,
      notes: s.notes,
    );
    await _sessions.update(updated);
    await _stations.updateStatus(s.stationId, StationStatus.running);
    return updated;
  }

  Future<GameSession> end(GameSession s, User operator_) async {
    final updated = GameSession(
      id: s.id,
      stationId: s.stationId,
      userId: s.userId,
      type: s.type,
      status: SessionStatus.ended,
      startedAt: s.startedAt,
      endedAt: DateTime.now(),
      pausedAt: null,
      pausedTotalSeconds: s.pausedTotalSeconds,
      hourlyRateSnapshotPiasters: s.hourlyRateSnapshotPiasters,
      roundingMinutes: s.roundingMinutes,
      notes: s.notes,
    );
    await _sessions.update(updated);
    await _stations.updateStatus(s.stationId, StationStatus.available);
    await _audit.log(
      userId: operator_.id,
      action: 'session_ended',
      entity: 'session',
      entityId: s.id,
    );
    return updated;
  }
}

class PricingService {
  /// Returns the amount due in piasters, honoring the rounding rule.
  static int computeBillPiasters({
    required Duration elapsed,
    required int hourlyRatePiasters,
    required int roundingMinutes,
  }) {
    if (elapsed.inSeconds <= 0) return 0;
    final rawMinutes = elapsed.inSeconds / 60.0;
    final rounded = (rawMinutes / roundingMinutes).ceil() * roundingMinutes;
    return (hourlyRatePiasters * rounded / 60).round();
  }
}