import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

enum ButtonVariant { primary, secondary, ghost, danger }

enum ButtonSize { sm, md, lg }

/// SpendFlow action button. Gradient brand fill by default; press scales to
/// 0.97 while keeping its glow, per the design system.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool fullWidth;
  final bool loading;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.md,
    this.fullWidth = false,
    this.loading = false,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null || widget.loading;

  ({double height, double fontSize, double radius, double iconSize, EdgeInsets pad}) get _dims =>
      switch (widget.size) {
        ButtonSize.sm => (height: 38, fontSize: 13, radius: AppRadii.md, iconSize: 18, pad: const EdgeInsets.symmetric(horizontal: 14)),
        ButtonSize.md => (height: 48, fontSize: 15, radius: AppRadii.md, iconSize: 20, pad: const EdgeInsets.symmetric(horizontal: 20)),
        ButtonSize.lg => (height: 56, fontSize: 16, radius: AppRadii.lg, iconSize: 22, pad: const EdgeInsets.symmetric(horizontal: 26)),
      };

  @override
  Widget build(BuildContext context) {
    final d = _dims;
    final isPrimary = widget.variant == ButtonVariant.primary;

    final Color fg = switch (widget.variant) {
      ButtonVariant.primary => Colors.white,
      ButtonVariant.secondary => AppColors.brand600,
      ButtonVariant.ghost => AppColors.brand600,
      ButtonVariant.danger => Colors.white,
    };

    final BoxDecoration decoration = switch (widget.variant) {
      ButtonVariant.primary => BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(d.radius),
          boxShadow: _disabled ? null : AppShadows.brand,
        ),
      ButtonVariant.secondary => BoxDecoration(
          color: AppColors.brand50,
          borderRadius: BorderRadius.circular(d.radius),
          border: Border.all(color: AppColors.brand100, width: 1.5),
        ),
      ButtonVariant.ghost => BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(d.radius),
        ),
      ButtonVariant.danger => BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(d.radius),
        ),
    };

    final content = widget.loading
        ? SizedBox(
            height: d.iconSize,
            width: d.iconSize,
            child: CircularProgressIndicator(
                strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(fg)),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.leadingIcon != null) ...[
                Icon(widget.leadingIcon, size: d.iconSize, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: TextStyle(
                    fontSize: d.fontSize, fontWeight: FontWeight.w600, color: fg),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.trailingIcon, size: d.iconSize, color: fg),
              ],
            ],
          );

    return Opacity(
      opacity: _disabled && !widget.loading ? 0.5 : 1,
      child: GestureDetector(
        onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: d.height,
            width: widget.fullWidth ? double.infinity : null,
            padding: d.pad,
            alignment: Alignment.center,
            decoration: decoration,
            child: DefaultTextStyle.merge(
                style: TextStyle(color: fg), child: content),
          ),
        ),
      ),
    );
  }
}
