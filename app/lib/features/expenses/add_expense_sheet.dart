import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/date_format.dart';
import '../../data/models/category.dart';
import '../../shared/widgets/app_input.dart';
import '../../shared/widgets/category_chip.dart';
import '../../shared/widgets/pin_boxes.dart';
import '../../shared/widgets/primary_button.dart';
import '../../state/dashboard_controller.dart';
import '../../state/history_controller.dart';
import '../../state/providers.dart';

/// Opens the add-expense sheet. Returns true if an expense was saved.
Future<bool> showAddExpenseSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddExpenseSheet(),
  );
  return result ?? false;
}

class _AddExpenseSheet extends ConsumerStatefulWidget {
  const _AddExpenseSheet();

  @override
  ConsumerState<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends ConsumerState<_AddExpenseSheet> {
  final _name = TextEditingController();
  String _amountRaw = ''; // digits + optional single dot
  Category? _category;
  DateTime _spentAt = DateTime.now();
  bool _saving = false;
  String? _error;

  double get _amount => double.tryParse(_amountRaw) ?? 0;
  bool get _ready => _amount > 0 && _name.text.trim().isNotEmpty && _category != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _onKey(String k) {
    setState(() {
      _error = null;
      if (k == 'del') {
        if (_amountRaw.isNotEmpty) {
          _amountRaw = _amountRaw.substring(0, _amountRaw.length - 1);
        }
      } else if (k == '.') {
        if (!_amountRaw.contains('.') && _amountRaw.isNotEmpty) _amountRaw += '.';
      } else {
        // guard max two decimals
        if (_amountRaw.contains('.')) {
          final dec = _amountRaw.split('.')[1];
          if (dec.length >= 2) return;
        }
        if (_amountRaw.length < 10) _amountRaw += k;
      }
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _spentAt,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_spentAt),
    );
    setState(() {
      _spentAt = DateTime(
        date.year, date.month, date.day,
        time?.hour ?? _spentAt.hour, time?.minute ?? _spentAt.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_ready || _saving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(expenseRepositoryProvider).create(
            name: _name.text.trim(),
            amount: _amount,
            categoryId: _category!.id,
            spentAt: _spentAt,
          );
      await ref.read(dashboardControllerProvider.notifier).refresh();
      ref.read(historyControllerProvider.notifier).refresh();
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() {
        _saving = false;
        _error = e.message;
      });
    } catch (_) {
      setState(() {
        _saving = false;
        _error = 'Could not save. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomInset),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.bgApp,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xxl)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.slate300,
                      borderRadius: BorderRadius.circular(99)),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Add expense',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textStrong)),
              const SizedBox(height: 16),
              // Amount display
              Container(
                padding: const EdgeInsets.symmetric(vertical: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(color: AppColors.slate100),
                ),
                child: RichText(
                  text: TextSpan(
                    style: AppTheme.amount(size: 40),
                    children: [
                      TextSpan(
                        text: 'Rs ',
                        style: AppTheme.amount(size: 24, weight: FontWeight.w600)
                            .copyWith(color: AppColors.textFaint),
                      ),
                      TextSpan(
                        text: _amountRaw.isEmpty ? '0' : _amountRaw,
                        style: AppTheme.amount(size: 40),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AppInput(
                label: 'What was it for?',
                controller: _name,
                hintText: 'e.g. Lunch at Kolachi',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              const Text('Category',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textStrong)),
              const SizedBox(height: 10),
              cats.when(
                loading: () => const SizedBox(
                    height: 40, child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Text('Could not load categories',
                    style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                data: (list) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: list.map((c) {
                    return CategoryChip(
                      label: c.name,
                      icon: c.icon,
                      color: c.color,
                      selected: _category?.id == c.id,
                      onTap: () => setState(() => _category = c),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: AppColors.slate100),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event, size: 20, color: AppColors.textMuted),
                      const SizedBox(width: 10),
                      Text(Dates.full(_spentAt),
                          style: const TextStyle(fontSize: 14, color: AppColors.textBody)),
                      const Spacer(),
                      const Icon(Icons.chevron_right, color: AppColors.textFaint),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              NumericKeypad(onKey: _onKey, showDecimal: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger, fontSize: 13)),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Save expense',
                size: ButtonSize.lg,
                fullWidth: true,
                loading: _saving,
                leadingIcon: Icons.check,
                onPressed: _ready ? _save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
