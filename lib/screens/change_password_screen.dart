import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/state.dart';
import '../core/theme.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  ConsumerState<ChangePasswordScreen> createState() => _State();
}

class _State extends ConsumerState<ChangePasswordScreen> {
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  String? _err;
  bool _busy = false;

  Future<void> _submit() async {
    setState(() {
      _err = null;
      _busy = true;
    });
    try {
      if (_p1.text != _p2.text) throw 'كلمتا المرور غير متطابقتين';
      await ref
          .read(appStateProvider.notifier)
          .completePasswordChange(_p1.text);
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 440,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('تغيير إجباري لكلمة المرور',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text(
                      'هذه أول مرة تدخل بها. اختر كلمة مرور جديدة قبل المتابعة.',
                      style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _p1,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _p2,
                    obscureText: true,
                    decoration:
                        const InputDecoration(labelText: 'تأكيد كلمة المرور'),
                  ),
                  if (_err != null) ...[
                    const SizedBox(height: 10),
                    Text(_err!, style: const TextStyle(color: AppColors.danger)),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: const Text('حفظ ومتابعة'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}