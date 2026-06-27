import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/money.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_input.dart';
import '../../shared/widgets/primary_button.dart';
import '../../state/auth_controller.dart';
import '../../state/dashboard_controller.dart';
import '../../state/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _threshold = TextEditingController();
  final _currentPin = TextEditingController();
  final _newPin = TextEditingController();

  bool _savingBudget = false;
  bool _savingPin = false;
  String? _pinMsg;
  String? _pinErr;
  bool _seeded = false;

  @override
  void dispose() {
    _threshold.dispose();
    _currentPin.dispose();
    _newPin.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    final value = double.tryParse(_threshold.text.replaceAll(',', '').trim());
    if (value == null || _savingBudget) return;
    FocusScope.of(context).unfocus();
    setState(() => _savingBudget = true);
    try {
      final user = await ref
          .read(settingsRepositoryProvider)
          .update(monthlyThreshold: value);
      ref.read(authControllerProvider.notifier).setUser(user);
      ref.read(dashboardControllerProvider.notifier).refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Monthly budget set to ${Money.label(value)}.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _savingBudget = false);
    }
  }

  Future<void> _changePin() async {
    setState(() {
      _pinMsg = null;
      _pinErr = null;
    });
    if (_currentPin.text.length < 4 || _newPin.text.length != 6) {
      setState(() => _pinErr = 'Enter your current PIN and a new 6-digit PIN.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _savingPin = true);
    try {
      final msg = await ref.read(authRepositoryProvider).changePin(
            currentPin: _currentPin.text,
            newPin: _newPin.text,
          );
      _currentPin.clear();
      _newPin.clear();
      setState(() => _pinMsg = msg);
    } on ApiException catch (e) {
      setState(() => _pinErr = e.message);
    } finally {
      if (mounted) setState(() => _savingPin = false);
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You\'ll need your email and PIN to log back in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;

    if (!_seeded && user?.monthlyThreshold != null) {
      _threshold.text = user!.monthlyThreshold!.toStringAsFixed(0);
      _seeded = true;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 16),
          child: Text('Settings',
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textStrong)),
        ),
        // Profile
        AppCard(
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(user?.initials ?? '?',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.fullName ?? '—',
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textStrong)),
                    const SizedBox(height: 2),
                    Text(user?.email ?? '',
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Monthly budget
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(icon: Icons.savings_outlined, title: 'Monthly budget'),
              const SizedBox(height: 6),
              const Text(
                  'Set a spending limit. SpendFlow warns you as you approach it.',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4)),
              const SizedBox(height: 14),
              AppInput(
                controller: _threshold,
                leadingIcon: Icons.payments_outlined,
                hintText: '40000',
                keyboardType: TextInputType.number,
                helper: 'Currency: ${user?.currency ?? 'PKR'}',
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Save budget',
                variant: ButtonVariant.secondary,
                fullWidth: true,
                loading: _savingBudget,
                onPressed: _saveBudget,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Change PIN
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(icon: Icons.lock_outline, title: 'Change PIN'),
              const SizedBox(height: 14),
              AppInput(
                label: 'Current PIN',
                controller: _currentPin,
                leadingIcon: Icons.lock_outline,
                obscureText: true,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              AppInput(
                label: 'New 6-digit PIN',
                controller: _newPin,
                leadingIcon: Icons.lock_reset,
                obscureText: true,
                keyboardType: TextInputType.number,
              ),
              if (_pinMsg != null) ...[
                const SizedBox(height: 12),
                Text(_pinMsg!,
                    style: const TextStyle(color: AppColors.success, fontSize: 13)),
              ],
              if (_pinErr != null) ...[
                const SizedBox(height: 12),
                Text(_pinErr!,
                    style: const TextStyle(color: AppColors.danger, fontSize: 13)),
              ],
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Update PIN',
                variant: ButtonVariant.secondary,
                fullWidth: true,
                loading: _savingPin,
                onPressed: _changePin,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Log out',
          variant: ButtonVariant.ghost,
          fullWidth: true,
          leadingIcon: Icons.logout,
          onPressed: _logout,
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text('SpendFlow v1.0.0',
              style: TextStyle(fontSize: 12, color: AppColors.textFaint)),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.brand500),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textStrong)),
      ],
    );
  }
}
