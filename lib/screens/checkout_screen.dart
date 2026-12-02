import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Placeholder for Phase 2 — Checkout Screen will live here.
/// It is NOT routed yet, because it doesn't have real logic in Phase 1.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'شاشة الفاتورة — ستُبنى في Phase 2',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}