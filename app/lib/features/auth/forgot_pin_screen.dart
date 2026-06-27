import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_input.dart';
import '../../shared/widgets/primary_button.dart';
import '../../state/providers.dart';

class ForgotPinScreen extends ConsumerStatefulWidget {
  const ForgotPinScreen({super.key});

  @override
  ConsumerState<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends ConsumerState<ForgotPinScreen> {
  final _email = TextEditingController();
  bool _loading = false;
  String? _sent;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_email.text.contains('@') || _loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final msg = await ref.read(authRepositoryProvider).forgotPin(_email.text.trim());
      setState(() {
        _loading = false;
        _sent = msg;
      });
    } on ApiException catch (e) {
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset PIN')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Forgot your PIN?',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textStrong)),
            const SizedBox(height: 6),
            const Text(
                "Enter your email and we'll send a fresh 6-digit PIN.",
                style: TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.4)),
            const SizedBox(height: 24),
            AppInput(
              label: 'Email',
              controller: _email,
              leadingIcon: Icons.mail_outline,
              hintText: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() {}),
            ),
            if (_sent != null) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_sent!,
                          style: const TextStyle(
                              color: Color(0xFF14532D), fontSize: 13, height: 1.4)),
                    ),
                  ],
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13)),
            ],
            const SizedBox(height: 28),
            PrimaryButton(
              label: _sent == null ? 'Send fresh PIN' : 'Back to log in',
              size: ButtonSize.lg,
              fullWidth: true,
              loading: _loading,
              onPressed: _sent == null
                  ? (_email.text.contains('@') ? _submit : null)
                  : () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }
}
