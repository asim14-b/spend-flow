import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_input.dart';
import '../../shared/widgets/primary_button.dart';
import '../../state/providers.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  bool _loading = false;
  String? _error;

  bool get _ready =>
      _name.text.trim().isNotEmpty && _email.text.contains('@');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_ready || _loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final message = await ref.read(authRepositoryProvider).signup(
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            mobile: _mobile.text.trim(),
          );
      if (mounted) {
        context.pushReplacement('/pin-sent', extra: {
          'email': _email.text.trim(),
          'message': message,
        });
      }
    } on ApiException catch (e) {
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Welcome to SpendFlow',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textStrong)),
            const SizedBox(height: 6),
            const Text(
                "Tell us a little about you. We'll email you a 6-digit PIN to log in with.",
                style: TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.4)),
            const SizedBox(height: 24),
            AppInput(
              label: 'Full name',
              controller: _name,
              leadingIcon: Icons.person_outline,
              hintText: 'Asim Raza',
              autofillHints: const [AutofillHints.name],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 18),
            AppInput(
              label: 'Email',
              controller: _email,
              leadingIcon: Icons.mail_outline,
              hintText: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 18),
            AppInput(
              label: 'Mobile (optional)',
              controller: _mobile,
              leadingIcon: Icons.phone_outlined,
              hintText: '+92 300 1234567',
              keyboardType: TextInputType.phone,
              helper: 'We capture this for later — PINs are emailed in v1.',
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13)),
            ],
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Create account',
              size: ButtonSize.lg,
              fullWidth: true,
              loading: _loading,
              onPressed: _ready ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}
