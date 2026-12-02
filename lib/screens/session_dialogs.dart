import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/db.dart';
import '../core/models.dart';
import '../core/money.dart';
import '../core/repositories.dart';
import '../core/services.dart';
import '../core/state.dart';
import '../core/theme.dart';

Future<SessionType?> showStartSessionDialog(BuildContext context) async {
  return showDialog<SessionType>(
    context: context,
    builder: (_) => SimpleDialog(
      title: const Text('بدء جلسة'),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, SessionType.payAsYouPlay),
          child: const ListTile(
            leading: Icon(Icons.timer, color: AppColors.cyan),
            title: Text('اللعب بالوقت'),
            subtitle: Text('ادفع على قد ما تلعب'),
          ),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, SessionType.fixedDuration),
          child: const ListTile(
            leading: Icon(Icons.timelapse, color: AppColors.primary),
            title: Text('مدة محددة'),
            subtitle: Text('جلسة بمدة يحددها الموظف'),
          ),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, SessionType.vip),
          child: const ListTile(
            leading: Icon(Icons.star, color: AppColors.warning),
            title: Text('جلسة VIP'),
          ),
        ),
      ],
    ),
  );
}

Future<void> showEndSessionDialog(
  BuildContext context, {
  required Station station,
  required GameSession session,
}) async {
  final providerContainer = ProviderScope.containerOf(context);
  final db = providerContainer.read(dbProvider);
  final user = providerContainer.read(appStateProvider).user!;

  final now = DateTime.now();
  final elapsed = session.effectiveElapsed(now);
  final subtotal = PricingService.computeBillPiasters(
    elapsed: elapsed,
    hourlyRatePiasters: session.hourlyRateSnapshotPiasters,
    roundingMinutes: session.roundingMinutes,
  );

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: Text('إنهاء جلسة — ${station.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Row('المدة', _fmtDuration(elapsed)),
          _Row('التسعير/ساعة', Money(session.hourlyRateSnapshotPiasters).format()),
          _Row('التقريب', '${session.roundingMinutes} دقيقة'),
          const Divider(),
          _Row('الإجمالي', Money(subtotal).format(), bold: true, color: AppColors.cyan),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () async {
            try {
              final sessionService = SessionService(
                SessionRepository(db),
                StationRepository(db),
                AuditRepository(db),
              );
              final ended = await sessionService.end(session, user);
              final invoice = Invoice(
                id: const Uuid().v4(),
                sessionId: ended.id,
                subtotalPiasters: subtotal,
                totalPiasters: subtotal,
                paidPiasters: subtotal,
                paymentMethod: PaymentMethod.cash,
                status: 'paid',
                createdAt: DateTime.now(),
                createdByUserId: user.id,
                notes: null,
              );
              await InvoiceRepository(db).insert(invoice);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          'تم إنهاء الجلسة — الإجمالي: ${Money(subtotal).format()}')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('خطأ: $e')));
              }
            }
          },
          child: const Text('تأكيد وإنهاء'),
        ),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _Row(this.label, this.value, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  color: color ?? AppColors.textPrimary,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    );
  }
}

String _fmtDuration(Duration d) {
  final h = d.inHours.toString().padLeft(2, '0');
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}