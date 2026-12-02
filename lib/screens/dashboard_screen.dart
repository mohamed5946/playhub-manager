import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/state.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardProvider);
    return AppShell(
      navIndex: 0,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardProvider),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              DateFormat('EEEE، d MMMM y', 'ar').format(DateTime.now()),
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            stats.when(
              data: (s) => _Body(s: s),
              loading: () => const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator())),
              error: (e, _) => Text('خطأ: $e',
                  style: const TextStyle(color: AppColors.danger)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final dynamic s;
  const _Body({required this.s});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.6,
          children: [
            _StatCard(
              label: 'إيراد اليوم',
              value: s.revenueToday.format(),
              icon: Icons.attach_money,
              color: AppColors.success,
            ),
            _StatCard(
              label: 'عدد الفواتير',
              value: '${s.invoiceCountToday}',
              icon: Icons.receipt_long,
              color: AppColors.primary,
            ),
            _StatCard(
              label: 'جلسات نشطة',
              value: '${s.runningSessions}',
              icon: Icons.play_circle,
              color: AppColors.cyan,
            ),
            _StatCard(
              label: 'أجهزة متاحة',
              value: '${s.availableStations} / ${s.totalStations}',
              icon: Icons.videogame_asset,
              color: AppColors.warning,
            ),
            _StatCard(
              label: 'دقائق لعب اليوم',
              value: '${s.playMinutesToday}',
              icon: Icons.timer,
              color: AppColors.primary,
            ),
            _StatCard(
              label: 'متوسط الفاتورة',
              value: s.averageInvoice.format(),
              icon: Icons.trending_up,
              color: AppColors.success,
            ),
            _StatCard(
              label: 'أجهزة صيانة',
              value: '${s.maintenanceStations}',
              icon: Icons.build,
              color: AppColors.danger,
            ),
            _StatCard(
              label: 'إجمالي الأجهزة',
              value: '${s.totalStations}',
              icon: Icons.hub,
              color: AppColors.textSecondary,
            ),
          ],
        ),
        const SizedBox(height: 24),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('نظرة سريعة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              SizedBox(height: 8),
              Text(
                'هذه الأرقام حقيقية ومقروءة لحظيًا من قاعدة SQLite المحلية. '
                'لا توجد بيانات وهمية ولا اتصال بأي خادم خارجي.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16233F), Color(0xFF0F1B31)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const Spacer(),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}