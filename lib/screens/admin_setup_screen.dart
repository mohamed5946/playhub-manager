import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/state.dart';
import '../core/theme.dart';

class AdminSetupScreen extends ConsumerStatefulWidget {
  const AdminSetupScreen({super.key});
  @override
  ConsumerState<AdminSetupScreen> createState() => _State();
}

class _State extends ConsumerState<AdminSetupScreen> {
  final _userCtrl = TextEditingController(text: 'admin');
  final _pwdCtrl = TextEditingController();
  final _pwd2Ctrl = TextEditingController();
  String? _error;
  bool _busy = false;

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_pwdCtrl.text.length < 4) {
      setState(() => _error = 'كلمة المرور يجب أن تكون 4 أحرف على الأقل');
      return;
    }
    if (_pwdCtrl.text != _pwd2Ctrl.text) {
      setState(() => _error = 'كلمتا المرور غير متطابقتين');
      return;
    }
    setState(() => _busy = true);
    try {
      final c = ref.read(appStateProvider.notifier);
      await c.saveAdminPassword(_pwdCtrl.text);
      await c.createAdminUserIfMissing(
        username: _userCtrl.text.trim(),
        password: _pwdCtrl.text,
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 460,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('مرحبًا بك في PlayHub Manager',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text(
                      'هذه أول مرة يعمل فيها البرنامج. أنشئ كلمة مرور الأدمن وباسورد الدخول الأول (Admin).',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _userCtrl,
                    decoration: const InputDecoration(labelText: 'اسم مستخدم الأدمن'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pwdCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'كلمة مرور الأدمن'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pwd2Ctrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: AppColors.danger)),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('حفظ وبدء الاستخدام'),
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