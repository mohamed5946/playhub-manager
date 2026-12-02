import 'package:flutter_test/flutter_test.dart';
import 'package:playhub_manager/core/models.dart';

void main() {
  GameSession session({
    required DateTime startedAt,
    DateTime? endedAt,
    DateTime? pausedAt,
    int pausedTotalSeconds = 0,
  }) =>
      GameSession(
        id: 'x',
        stationId: 's',
        userId: 'u',
        type: SessionType.payAsYouPlay,
        status: SessionStatus.running,
        startedAt: startedAt,
        endedAt: endedAt,
        pausedAt: pausedAt,
        pausedTotalSeconds: pausedTotalSeconds,
        hourlyRateSnapshotPiasters: 3000,
        roundingMinutes: 1,
        notes: null,
      );

  test('elapsed from started_at', () {
    final start = DateTime(2024, 1, 1, 10, 0, 0);
    final now = DateTime(2024, 1, 1, 10, 30, 0);
    expect(
        session(startedAt: start).effectiveElapsed(now), const Duration(minutes: 30));
  });

  test('elapsed stops at ended_at', () {
    final start = DateTime(2024, 1, 1, 10, 0, 0);
    final end = DateTime(2024, 1, 1, 10, 45, 0);
    final now = DateTime(2024, 1, 1, 12, 0, 0);
    expect(
        session(startedAt: start, endedAt: end).effectiveElapsed(now),
        const Duration(minutes: 45));
  });

  test('paused session excludes the paused window', () {
    final start = DateTime(2024, 1, 1, 10, 0, 0);
    final pause = DateTime(2024, 1, 1, 10, 20, 0);
    final now = DateTime(2024, 1, 1, 11, 0, 0); // still paused
    expect(
      session(startedAt: start, pausedAt: pause).effectiveElapsed(now),
      const Duration(minutes: 20),
    );
  });

  test('accumulated pauses are subtracted from total', () {
    final start = DateTime(2024, 1, 1, 10, 0, 0);
    final now = DateTime(2024, 1, 1, 11, 0, 0);
    // 60 real minutes but 600 (10 min) of accumulated pauses
    expect(
      session(startedAt: start, pausedTotalSeconds: 600).effectiveElapsed(now),
      const Duration(minutes: 50),
    );
  });
}