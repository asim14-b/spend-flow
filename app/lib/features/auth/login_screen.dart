import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_input.dart';
import '../../shared/widgets/logo_mark.dart';
import '../../shared/widgets/pin_boxes.dart';
import '../../shared/widgets/primary_button.dart';
import '../../state/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  String _pin = '';
  bool _loading = false;
  bool _pinError = false;
  String? _error;

  bool get _ready => _pin.length == 6 && _email.text.contains('@');

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _onKey(String k) {
    setState(() {
      _pinError = false;
      _error = null;
      if (k == 'del') {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else if (_pin.length < 6) {
        _pin += k;
      }
    });
  }

  Future<void> _submit() async {
    if (!_ready || _loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(email: _email.text.trim(), pin: _pin);
      // Router redirect handles navigation on auth state change.
    } on ApiException catch (e) {
      setState(() {
        _loading = false;
        _pinError = true;
        _pin = '';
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
      backgroundColor: AppColors.bgApp,
      body: Column(
        children: [
          // Gradient header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(28, 64, 28, 40),
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    LogoMark(size: 40),
                    SizedBox(width: 12),
                    Text('SpendFlow',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 28),
                const Text('Welcome back',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.5)),
                const SizedBox(height: 6),
                Text('Log in with your email and 6-digit PIN.',
                    style: TextStyle(
                        fontSize: 14, color: Colors.white.withOpacity(0.85))),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppInput(
                    label: 'Email',
                    controller: _email,
                    leadingIcon: Icons.mail_outline,
                    hintText: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 22),
                  const Text('Enter your PIN',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textStrong)),
                  const SizedBox(height: 12),
                  PinBoxes(value: _pin, error: _pinError),
                  const SizedBox(height: 20),
                  NumericKeypad(onKey: _onKey),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(_error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Log in',
                    size: ButtonSize.lg,
                    fullWidth: true,
                    loading: _loading,
                    onPressed: _ready ? _submit : null,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () => context.push('/forgot-pin'),
                      child: const Text('Forgot PIN?',
                          style: TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: GestureDetector(
                      onTap: () => context.push('/signup'),
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
                          children: [
                            TextSpan(text: "New to SpendFlow? "),
                            TextSpan(
                                text: 'Create an account',
                                style: TextStyle(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
