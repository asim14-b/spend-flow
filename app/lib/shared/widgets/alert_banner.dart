import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

enum BannerTone { info, success, caution, danger }

/// In-app budget alert banner — SpendFlow's v1 threshold notification.
class AlertBanner extends StatelessWidget {
  final BannerTone tone;
  final String? title;
  final String message;
  final VoidCallback? onDismiss;

  const AlertBanner({
    super.key,
    this.tone = BannerTone.caution,
    this.title,
    required this.message,
    this.onDismiss,
  });

  ({Color bg, Color accent, Color fg, IconData icon}) get _style => switch (tone) {
        BannerTone.info => (
            bg: AppColors.infoSoft,
            accent: AppColors.info,
            fg: const Color(0xFF1E3A8A),
            icon: Icons.info
          ),
        BannerTone.success => (
            bg: AppColors.successSoft,
            accent: AppColors.success,
            fg: const Color(0xFF14532D),
            icon: Icons.check_circle
          ),
        BannerTone.caution => (
            bg: AppColors.warningSoft,
            accent: AppColors.warning,
            fg: const Color(0xFF7C2D12),
            icon: Icons.warning_amber_rounded
          ),
        BannerTone.danger => (
            bg: AppColors.dangerSoft,
            accent: AppColors.danger,
            fg: const Color(0xFF7F1D1D),
            icon: Icons.error
          ),
      };

  @override
  Widget build(BuildContext context) {
    final s = _style;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border(left: BorderSide(color: s.accent, width: 4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(s.icon, size: 22, color: s.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title!,
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700, color: s.fg)),
                if (title != null) const SizedBox(height: 2),
                Text(message,
                    style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: s.fg.withOpacity(0.85))),
              ],
            ),
          ),
          if (onDismiss != null)
            GestureDetector(
              onTap: onDismiss,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 2),
                child: Icon(Icons.close, size: 20, color: s.accent),
              ),
            ),
        ],
      ),
    );
  }
}
