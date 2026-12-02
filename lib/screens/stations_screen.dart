import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/db.dart';
import '../core/models.dart';
import '../core/money.dart';
import '../core/repositories.dart';
import '../core/services.dart';
import '../core/state.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'session_dialogs.dart';

class StationsScreen extends ConsumerWidget {
  const StationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationsProvider);
    final active = ref.watch(activeSessionsProvider);

    return AppShell(
      navIndex: 1,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(stationsProvider);
          ref.invalidate(activeSessionsProvider);
        },
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: stations.when(
            data: (list) => active.when(
              data: (sessions) => _Grid(stations: list, sessions: sessions),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('خطأ: $e'),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('خطأ: $e',
                style: const TextStyle(color: AppColors.danger)),
          ),
        ),
      ),
    );
  }
}

class _Grid extends ConsumerWidget {
  final List<Station> stations;
  final List<GameSession> sessions;
  const _Grid({required this.stations, required this.sessions});

  GameSession? _for(String id) {
    for (final s in sessions) {
      if (s.stationId == id) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (stations.isEmpty) {
      return const Center(
          child: Text('لا توجد أجهزة — أضف أجهزة من شاشة الإعدادات.',
              style: TextStyle(color: AppColors.textSecondary)));
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.95,
      ),
      itemCount: stations.length,
      itemBuilder: (_, i) {
        final st = stations[i];
        final sess = _for(st.id);
        return _StationCard(station: st, session: sess);
      },
    );
  }
}

class _StationCard extends ConsumerWidget {
  final Station station;
  final GameSession? session;
  const _StationCard({required this.station, required this.session});

  Color get _statusColor => switch (station.status) {
        StationStatus.available => AppColors.success,
        StationStatus.running => AppColors.cyan,
        StationStatus.paused => AppColors.warning,
        StationStatus.maintenance => AppColors.danger,
        StationStatus.disabled => AppColors.textSecondary,
      };

  String get _statusLabel => switch (station.status) {
        StationStatus.available => 'متاح',
        StationStatus.running => 'قيد اللعب',
        StationStatus.paused => 'متوقف مؤقتًا',
        StationStatus.maintenance => 'صيانة',
        StationStatus.disabled => 'معطل',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = Money(station.hourlyRatePiasters);

    return StreamBuilder<int>(
      stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
      builder: (context, _) {
        Duration? elapsed;
        Money? bill;
        if (session != null) {
          elapsed = session!.effectiveElapsed(DateTime.now());
          bill = Money(PricingService.computeBillPiasters(
            elapsed: elapsed,
            hourlyRatePiasters: session!.hourlyRateSnapshotPiasters,
            roundingMinutes: session!.roundingMinutes,
          ));
        }
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: _statusColor.withOpacity(0.55), width: 1.4),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(const Color(0xFF16233F), _statusColor, 0.08)!,
                const Color(0xFF0F1B31),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _statusColor.withOpacity(0.5)),
                    ),
                    child: Text(_statusLabel,
                        style: TextStyle(
                            color: _statusColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700)),
                  ),
                  const Spacer(),
                  Text(station.platform,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 10),
              Text(station.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              Text(rate.format() + ' / ساعة',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
              const Spacer(),
              if (session != null) ...[
                Text(_fmt(elapsed!),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                Text(bill!.format(),
                    style: const TextStyle(
                        color: AppColors.cyan,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (session!.status == SessionStatus.running)
                      IconButton(
                        tooltip: 'إيقاف مؤقت',
                        onPressed: () => _pause(context, ref),
                        icon: const Icon(Icons.pause_circle_outline,
                            color: AppColors.warning),
                      )
                    else
                      IconButton(
                        tooltip: 'استئناف',
                        onPressed: () => _resume(context, ref),
                        icon: const Icon(Icons.play_circle_outline,
                            color: AppColors.success),
                      ),
                    const Spacer(),
                    FilledButton.tonalIcon(
                      onPressed: () => _end(context, ref),
                      icon: const Icon(Icons.stop_circle_outlined, size: 18),
                      label: const Text('إنهاء'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.danger.withOpacity(0.2),
                        foregroundColor: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ] else
                FilledButton.icon(
                  onPressed: station.status == StationStatus.available
                      ? () => _start(context, ref)
                      : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('بدء جلسة'),
                ),
            ],
          ),
        );
      },
    );
  }

  String _fmt(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final type = await showStartSessionDialog(context);
    if (type == null) return;
    try {
      final db = ref.read(dbProvider);
      final user = ref.read(appStateProvider).user!;
      await SessionService(
        SessionRepository(db),
        StationRepository(db),
        AuditRepository(db),
      ).startSession(station: station, operator_: user, type: type);
      ref.invalidate(activeSessionsProvider);
      ref.invalidate(stationsProvider);
      ref.invalidate(dashboardProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  Future<void> _pause(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(dbProvider);
      final user = ref.read(appStateProvider).user!;
      await SessionService(
        SessionRepository(db),
        StationRepository(db),
        AuditRepository(db),
      ).pause(session!, user);
      ref.invalidate(activeSessionsProvider);
      ref.invalidate(stationsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  Future<void> _resume(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(dbProvider);
      final user = ref.read(appStateProvider).user!;
      await SessionService(
        SessionRepository(db),
        StationRepository(db),
        AuditRepository(db),
      ).resume(session!, user);
      ref.invalidate(activeSessionsProvider);
      ref.invalidate(stationsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  Future<void> _end(BuildContext context, WidgetRef ref) async {
    await showEndSessionDialog(
      context,
      station: station,
      session: session!,
    );
    ref.invalidate(activeSessionsProvider);
    ref.invalidate(stationsProvider);
    ref.invalidate(dashboardProvider);
  }
}