import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'state.dart';
import 'theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const GlassCard(
      {super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16233F), Color(0xFF0F1B31)],
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x332E7CF6), blurRadius: 24, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}

class AppShell extends ConsumerWidget {
  final Widget body;
  final int navIndex;
  const AppShell({super.key, required this.body, required this.navIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final user = state.user;
    return Scaffold(
      body: Row(
        children: [
          _SideNav(navIndex: navIndex),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _titleFor(navIndex),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      if (user != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'مرحبًا، ${user.username}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ),
                      IconButton(
                        tooltip: 'خروج',
                        onPressed: () async {
                          await ref.read(appStateProvider.notifier).logout();
                        },
                        icon: const Icon(Icons.logout, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _titleFor(int i) => switch (i) {
        0 => 'لوحة التحكم',
        1 => 'الأجهزة والجلسات',
        2 => 'الإعدادات',
        _ => 'PlayHub Manager',
      };
}

class _SideNav extends StatelessWidget {
  final int navIndex;
  const _SideNav({required this.navIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.cyan]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.sports_esports,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                const Text(
                  'PlayHub',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: 0.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _NavItem(icon: Icons.dashboard, label: 'لوحة التحكم', selected: navIndex == 0, onTap: () => context.go('/dashboard')),
          _NavItem(icon: Icons.videogame_asset, label: 'الأجهزة', selected: navIndex == 1, onTap: () => context.go('/stations')),
          _NavItem(icon: Icons.settings, label: 'الإعدادات', selected: navIndex == 2, onTap: () => context.go('/settings')),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: selected ? AppColors.primary.withOpacity(0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(icon,
                    size: 20,
                    color: selected ? AppColors.cyan : AppColors.textSecondary),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}