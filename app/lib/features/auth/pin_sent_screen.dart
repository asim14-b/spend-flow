import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../shared/widgets/primary_button.dart';

class PinSentScreen extends StatelessWidget {
  final String email;
  final String message;

  const PinSentScreen({super.key, required this.email, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.brand,
                  ),
                  child: const Icon(Icons.mark_email_read_outlined,
                      size: 40, color: Colors.white),
                ),
              ),
              const SizedBox(height: 28),
              const Text('Check your email',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textStrong)),
              const SizedBox(height: 10),
              Text(
                'We sent a 6-digit PIN to $email. Use it with your email to log in.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, color: AppColors.textMuted, height: 1.45),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tip: in dev, the PIN is printed to the backend console.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12, color: AppColors.textFaint, height: 1.4),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Continue to log in',
                size: ButtonSize.lg,
                fullWidth: true,
                onPressed: () => context.go('/login'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
