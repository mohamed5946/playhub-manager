import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/db.dart';
import '../core/models.dart';
import '../core/money.dart';
import '../core/repositories.dart';
import '../core/state.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appStateProvider).user;
    final isAdmin = user?.role == UserRole.admin;

    return AppShell(
      navIndex: 2,
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              labelColor: AppColors.cyan,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.cyan,
              tabs: [
                Tab(text: 'الأجهزة'),
                Tab(text: 'معلومات النظام'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  isAdmin
                      ? const _StationsSettings()
                      : const Center(
                          child: Text('تحتاج صلاحية الأدمن',
                              style: TextStyle(color: AppColors.danger))),
                  const _InfoTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StationsSettings extends ConsumerWidget {
  const _StationsSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationsProvider);
    return stations.when(
      data: (list) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text('الأجهزة / الـ Partitions',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => _addDialog(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة جهاز'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('لا توجد أجهزة بعد'))
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final s = list[i];
                        return GlassCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 14),
                          child: Row(
                            children: [
                              const Icon(Icons.videogame_asset,
                                  color: AppColors.cyan),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(s.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    Text(
                                        '${s.platform} • ${Money(s.hourlyRatePiasters).format()}/ساعة • ${s.status.name}',
                                        style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'تعديل',
                                onPressed: () => _editDialog(context, ref, s),
                                icon: const Icon(Icons.edit,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('خطأ: $e'),
    );
  }

  Future<void> _addDialog(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final platform = TextEditingController(text: 'PS4');
    final rate = TextEditingController(text: '30');
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة جهاز جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'الاسم')),
            const SizedBox(height: 8),
            TextField(
                controller: platform,
                decoration: const InputDecoration(labelText: 'المنصة')),
            const SizedBox(height: 8),
            TextField(
                controller: rate,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'سعر الساعة (ج.م)')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              final db = ref.read(dbProvider);
              final s = Station(
                id: const Uuid().v4(),
                name: name.text.trim().isEmpty ? 'جهاز' : name.text.trim(),
                platform: platform.text.trim(),
                hourlyRatePiasters: Money.fromEgp(
                        double.tryParse(rate.text) ?? 0)
                    .piasters,
                status: StationStatus.available,
                notes: null,
                createdAt: DateTime.now(),
              );
              await StationRepository(db).insert(s);
              ref.invalidate(stationsProvider);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _editDialog(
      BuildContext context, WidgetRef ref, Station s) async {
    final name = TextEditingController(text: s.name);
    final rate = TextEditingController(text: Money(s.hourlyRatePiasters).egp.toStringAsFixed(2));
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تعديل الجهاز'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'الاسم')),
            const SizedBox(height: 8),
            TextField(
                controller: rate,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'سعر الساعة (ج.م)')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              final db = ref.read(dbProvider);
              final updated = Station(
                id: s.id,
                name: name.text.trim(),
                platform: s.platform,
                hourlyRatePiasters: Money.fromEgp(
                        double.tryParse(rate.text) ?? 0)
                    .piasters,
                status: s.status,
                notes: s.notes,
                createdAt: s.createdAt,
              );
              await StationRepository(db).update(updated);
              ref.invalidate(stationsProvider);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}

class _InfoTab extends ConsumerWidget {
  const _InfoTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('PlayHub Manager v1.2',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            SizedBox(height: 10),
            Text(
              'نظام إدارة محلات الألعاب — Local-First، بدون اتصال بالإنترنت.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.6),
            ),
            SizedBox(height: 10),
            Text(
              'Flutter · Dart · SQLite · Riverpod · GoRouter',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}