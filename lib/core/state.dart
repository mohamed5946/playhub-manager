import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'money.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'db.dart';
import 'models.dart';
import 'repositories.dart';
import 'services.dart';

class AppState {
  final bool adminInitialized;
  final User? user;
  const AppState({this.adminInitialized = false, this.user});
  bool get mustChangePassword => user?.mustChangePassword ?? false;
  bool get isAuthenticated => user != null && !mustChangePassword;
}

final appStateProvider =
    StateNotifierProvider<AppStateController, AppState>((ref) {
  final db = ref.watch(dbProvider);
  return AppStateController(db);
});

class AppStateController extends StateNotifier<AppState> {
  final Database db;
  AppStateController(this.db) : super(const AppState()) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final rows = await db.query('app_meta',
        where: 'key = ?', whereArgs: ['admin_password_hash']);
    final initialized = rows.isNotEmpty;
    state = AppState(adminInitialized: initialized, user: state.user);
  }

  Future<void> saveAdminPassword(String password) async {
    if (password.length < 4) {
      throw AuthException('كلمة المرور يجب أن تكون 4 أحرف على الأقل');
    }
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(password, salt);
    final batch = db.batch();
    batch.insert('app_meta', {'key': 'admin_password_hash', 'value': hash},
        conflictAlgorithm: ConflictAlgorithm.replace);
    batch.insert('app_meta', {'key': 'admin_password_salt', 'value': salt},
        conflictAlgorithm: ConflictAlgorithm.replace);
    await batch.commit();
    state = AppState(adminInitialized: true, user: state.user);
  }

  Future<void> verifyAdminPassword(String password) async {
    final rows = await db.query('app_meta',
        where: 'key IN (?, ?)',
        whereArgs: ['admin_password_hash', 'admin_password_salt']);
    final map = {for (var r in rows) r['key'] as String: r['value'] as String};
    final ok = PasswordHasher.verify(
      password,
      map['admin_password_salt'] ?? '',
      map['admin_password_hash'] ?? '',
    );
    if (!ok) throw AuthException('كلمة مرور الأدمن غير صحيحة');
  }

  Future<void> login(String username, String password) async {
    final auth = AuthService(UserRepository(db), AuditRepository(db));
    final u = await auth.login(username, password);
    state = AppState(adminInitialized: state.adminInitialized, user: u);
  }

  Future<void> completePasswordChange(String newPassword) async {
    final u = state.user!;
    final auth = AuthService(UserRepository(db), AuditRepository(db));
    await auth.changePassword(u, newPassword);
    final refreshed = await UserRepository(db).findById(u.id);
    state = AppState(adminInitialized: state.adminInitialized, user: refreshed);
  }

  Future<void> logout() async {
    state = AppState(adminInitialized: state.adminInitialized);
  }

  Future<void> createAdminUserIfMissing({
    required String username,
    required String password,
  }) async {
    final users = UserRepository(db);
    final existing = await users.findByUsername(username);
    if (existing != null) return;
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(password, salt);
    final admin = User(
      id: const Uuid().v4(),
      username: username,
      passwordHash: hash,
      salt: salt,
      role: UserRole.admin,
      mustChangePassword: false,
      isActive: true,
      createdAt: DateTime.now(),
    );
    await users.insert(admin);
  }
}

// Simple providers
final stationsProvider = FutureProvider.autoDispose<List<Station>>((ref) async {
  final db = ref.watch(dbProvider);
  return StationRepository(db).all();
});

final activeSessionsProvider =
    FutureProvider.autoDispose<List<GameSession>>((ref) async {
  final db = ref.watch(dbProvider);
  return SessionRepository(db).allActive();
});

final dashboardProvider = FutureProvider.autoDispose<DashboardStats>((ref) async {
  final db = ref.watch(dbProvider);
  final invoices = InvoiceRepository(db);
  final sessions = SessionRepository(db);
  final stations = StationRepository(db);

  final (total, count) = await invoices.todayTotals();
  final allStations = await stations.all();
  final running = allStations
      .where((s) =>
          s.status == StationStatus.running ||
          s.status == StationStatus.paused)
      .length;
  final avail = allStations
      .where((s) => s.status == StationStatus.available)
      .length;
  final maint = allStations
      .where((s) => s.status == StationStatus.maintenance)
      .length;
  final playMins = await sessions.playMinutesToday();

  return DashboardStats(
    revenueTodayPiasters: total,
    invoiceCountToday: count,
    runningSessions: running,
    availableStations: avail,
    maintenanceStations: maint,
    playMinutesToday: playMins,
    totalStations: allStations.length,
  );
});
