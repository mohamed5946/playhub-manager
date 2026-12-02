import 'money.dart';
enum UserRole { admin, manager, cashier }

class User {
  final String id;
  final String username;
  final String passwordHash;
  final String salt;
  final UserRole role;
  final bool mustChangePassword;
  final bool isActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.salt,
    required this.role,
    required this.mustChangePassword,
    required this.isActive,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'username': username,
    'password_hash': passwordHash,
    'salt': salt,
    'role': role.name,
    'must_change_password': mustChangePassword ? 1 : 0,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory User.fromMap(Map<String, dynamic> m) => User(
    id: m['id'] as String,
    username: m['username'] as String,
    passwordHash: m['password_hash'] as String,
    salt: m['salt'] as String,
    role: UserRole.values.byName(m['role'] as String),
    mustChangePassword: (m['must_change_password'] as int) == 1,
    isActive: (m['is_active'] as int) == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
  );
}

enum StationStatus { available, running, paused, maintenance, disabled }

class Station {
  final String id;
  final String name;
  final String platform;
  final int hourlyRatePiasters;
  final StationStatus status;
  final String? notes;
  final DateTime createdAt;

  Station({
    required this.id,
    required this.name,
    required this.platform,
    required this.hourlyRatePiasters,
    required this.status,
    required this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'platform': platform,
    'hourly_rate_piasters': hourlyRatePiasters,
    'status': status.name,
    'notes': notes,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory Station.fromMap(Map<String, dynamic> m) => Station(
    id: m['id'] as String,
    name: m['name'] as String,
    platform: m['platform'] as String,
    hourlyRatePiasters: m['hourly_rate_piasters'] as int,
    status: StationStatus.values.byName(m['status'] as String),
    notes: m['notes'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
  );
}

enum SessionType { payAsYouPlay, fixedDuration, openSession, packageSession, vip }
enum SessionStatus { running, paused, ended }

class GameSession {
  final String id;
  final String stationId;
  final String userId;
  final SessionType type;
  final SessionStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final DateTime? pausedAt;
  final int pausedTotalSeconds;
  final int hourlyRateSnapshotPiasters;
  final int roundingMinutes;
  final String? notes;

  GameSession({
    required this.id,
    required this.stationId,
    required this.userId,
    required this.type,
    required this.status,
    required this.startedAt,
    required this.endedAt,
    required this.pausedAt,
    required this.pausedTotalSeconds,
    required this.hourlyRateSnapshotPiasters,
    required this.roundingMinutes,
    required this.notes,
  });

  Duration effectiveElapsed(DateTime now) {
    final cut = endedAt ?? pausedAt ?? now;
    final raw = cut.difference(startedAt) -
        Duration(seconds: pausedTotalSeconds);
    return raw.isNegative ? Duration.zero : raw;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'station_id': stationId,
    'user_id': userId,
    'type': type.name,
    'status': status.name,
    'started_at': startedAt.millisecondsSinceEpoch,
    'ended_at': endedAt?.millisecondsSinceEpoch,
    'paused_at': pausedAt?.millisecondsSinceEpoch,
    'paused_total_seconds': pausedTotalSeconds,
    'hourly_rate_snapshot_piasters': hourlyRateSnapshotPiasters,
    'rounding_minutes': roundingMinutes,
    'notes': notes,
  };

  factory GameSession.fromMap(Map<String, dynamic> m) => GameSession(
    id: m['id'] as String,
    stationId: m['station_id'] as String,
    userId: m['user_id'] as String,
    type: SessionType.values.byName(m['type'] as String),
    status: SessionStatus.values.byName(m['status'] as String),
    startedAt: DateTime.fromMillisecondsSinceEpoch(m['started_at'] as int),
    endedAt: m['ended_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m['ended_at'] as int),
    pausedAt: m['paused_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m['paused_at'] as int),
    pausedTotalSeconds: m['paused_total_seconds'] as int,
    hourlyRateSnapshotPiasters: m['hourly_rate_snapshot_piasters'] as int,
    roundingMinutes: m['rounding_minutes'] as int,
    notes: m['notes'] as String?,
  );
}

enum PaymentMethod { cash, electronic, mixed }

class Invoice {
  final String id;
  final String? sessionId;
  final int subtotalPiasters;
  final int totalPiasters;
  final int paidPiasters;
  final PaymentMethod paymentMethod;
  final String status; // 'paid' | 'partial'
  final DateTime createdAt;
  final String createdByUserId;
  final String? notes;

  Invoice({
    required this.id,
    required this.sessionId,
    required this.subtotalPiasters,
    required this.totalPiasters,
    required this.paidPiasters,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.createdByUserId,
    required this.notes,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'session_id': sessionId,
    'subtotal_piasters': subtotalPiasters,
    'total_piasters': totalPiasters,
    'paid_piasters': paidPiasters,
    'payment_method': paymentMethod.name,
    'status': status,
    'created_at': createdAt.millisecondsSinceEpoch,
    'created_by_user_id': createdByUserId,
    'notes': notes,
  };

  factory Invoice.fromMap(Map<String, dynamic> m) => Invoice(
    id: m['id'] as String,
    sessionId: m['session_id'] as String?,
    subtotalPiasters: m['subtotal_piasters'] as int,
    totalPiasters: m['total_piasters'] as int,
    paidPiasters: m['paid_piasters'] as int,
    paymentMethod: PaymentMethod.values.byName(m['payment_method'] as String),
    status: m['status'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    createdByUserId: m['created_by_user_id'] as String,
    notes: m['notes'] as String?,
  );
}

class DashboardStats {
  final int revenueTodayPiasters;
  final int invoiceCountToday;
  final int runningSessions;
  final int availableStations;
  final int maintenanceStations;
  final int playMinutesToday;
  final int totalStations;

  DashboardStats({
    required this.revenueTodayPiasters,
    required this.invoiceCountToday,
    required this.runningSessions,
    required this.availableStations,
    required this.maintenanceStations,
    required this.playMinutesToday,
    required this.totalStations,
  });

  Money get revenueToday => Money(revenueTodayPiasters);
  Money get averageInvoice => invoiceCountToday == 0
      ? Money.zero()
      : Money(revenueTodayPiasters ~/ invoiceCountToday);
}