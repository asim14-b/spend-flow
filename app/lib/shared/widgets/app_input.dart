import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Labeled text field — rounded, soft-filled, violet focus ring with a 4px halo,
/// matching the design system's Input.
class AppInput extends StatefulWidget {
  final String? label;
  final TextEditingController? controller;
  final String? hintText;
  final IconData? leadingIcon;
  final String? helper;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final List<String>? autofillHints;

  const AppInput({
    super.key,
    this.label,
    this.controller,
    this.hintText,
    this.leadingIcon,
    this.helper,
    this.errorText,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.autofillHints,
  });

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  final _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? AppColors.danger
        : _focused
            ? AppColors.accent
            : AppColors.borderSubtle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textStrong)),
          const SizedBox(height: 7),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: widget.enabled ? AppColors.surfaceCard : AppColors.slate100,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: _focused
                ? const [BoxShadow(color: AppColors.focusRing, spreadRadius: 4, blurRadius: 0)]
                : null,
          ),
          child: Row(
            children: [
              if (widget.leadingIcon != null) ...[
                Icon(widget.leadingIcon,
                    size: 20,
                    color: _focused ? AppColors.accent : AppColors.textFaint),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  keyboardType: widget.keyboardType,
                  obscureText: widget.obscureText,
                  onChanged: widget.onChanged,
                  autofillHints: widget.autofillHints,
                  style: const TextStyle(
                      fontSize: 15, color: AppColors.textStrong),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: widget.hintText,
                    hintStyle: const TextStyle(color: AppColors.textFaint),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.helper != null || hasError) ...[
          const SizedBox(height: 6),
          Text(widget.errorText ?? widget.helper!,
              style: TextStyle(
                  fontSize: 12,
                  color: hasError ? AppColors.danger : AppColors.textMuted)),
        ],
      ],
    );
  }
}
