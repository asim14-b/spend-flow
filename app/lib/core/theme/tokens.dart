import 'package:flutter/widgets.dart';

/// SpendFlow design-system tokens, translated 1:1 from the design bundle
/// (tokens/colors.css, spacing.css, radius.css, typography.css).
///
/// The hero is the purple→blue brand gradient; everything else is a restrained
/// slate ramp plus a fixed category palette. Keep these values in lockstep with
/// the design system — do not hand-pick colors elsewhere in the app.
class AppColors {
  AppColors._();

  // Brand
  static const brandViolet = Color(0xFF7C3AED);
  static const brandIndigo = Color(0xFF5A4BF0);
  static const brandBlue = Color(0xFF2563EB);
  static const brandViolet700 = Color(0xFF6D28D9);
  static const brandBlue700 = Color(0xFF1D4ED8);

  // Brand tint ramp (50→700)
  static const brand50 = Color(0xFFF3F0FF);
  static const brand100 = Color(0xFFE9E3FF);
  static const brand200 = Color(0xFFD6CBFF);
  static const brand300 = Color(0xFFB7A4FB);
  static const brand400 = Color(0xFF9B82F7);
  static const brand500 = Color(0xFF7C3AED);
  static const brand600 = Color(0xFF6D28D9);
  static const brand700 = Color(0xFF5B21B6);

  // Slate / neutral ramp
  static const slate0 = Color(0xFFFFFFFF);
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE7ECF3);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);
  static const slate900 = Color(0xFF0F172A);
  static const ink = Color(0xFF11131C);

  // Semantic
  static const success = Color(0xFF16A34A);
  static const successSoft = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFDC2626);
  static const dangerSoft = Color(0xFFFEE2E2);
  static const info = Color(0xFF2563EB);
  static const infoSoft = Color(0xFFDBEAFE);

  // Category palette (one fixed hue per category)
  static const catFood = Color(0xFFFB923C);
  static const catUtility = Color(0xFF14B8A6);
  static const catShisha = Color(0xFFA855F7);
  static const catEntertainment = Color(0xFFEC4899);
  static const catTravel = Color(0xFF3B82F6);
  static const catMisc = Color(0xFF94A3B8);
  static const catGroceries = Color(0xFF22C55E);
  static const catHealth = Color(0xFFEF4444);
  static const catShopping = Color(0xFFF59E0B);
  static const catSubscriptions = Color(0xFF6366F1);

  // Surfaces / text / borders
  static const bgApp = Color(0xFFF4F6FB);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceSunken = Color(0xFFF1F5F9);

  static const textStrong = slate900;
  static const textBody = slate700;
  static const textMuted = slate500;
  static const textFaint = slate400;
  static const textOnBrand = Color(0xFFFFFFFF);
  static const textOnBrandDim = Color(0xB8FFFFFF); // rgba(255,255,255,.72)

  static const borderSubtle = slate200;
  static const borderDefault = slate300;
  static const borderStrong = slate400;

  static const accent = brand500;
  static const accentPress = brand600;
  static const focusRing = Color(0x667C3AED); // rgba(124,58,237,.40)

  // The signature 135° purple→blue gradient. One moment per screen.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandViolet, Color(0xFF4F46E5), brandBlue],
    stops: [0.0, 0.45, 1.0],
  );

  static const brandGradientSoft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDE9FE), Color(0xFFDBEAFE)],
  );
}

/// Corner radii — large and consistent; roundness is a core brand signal.
class AppRadii {
  AppRadii._();
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0; // controls / chips
  static const lg = 20.0;
  static const xl = 24.0; // cards
  static const xxl = 28.0; // sheets / hero
  static const pill = 999.0;
}

/// 4px base spacing grid. Screen edge gutter is 20.
class AppSpacing {
  AppSpacing._();
  static const s0 = 0.0;
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 20.0;
  static const s6 = 24.0;
  static const s7 = 32.0;
  static const s8 = 40.0;
  static const s9 = 48.0;
  static const s10 = 64.0;
  static const gutter = 20.0;
}

/// Soft, diffuse, low-opacity slate shadows on a light canvas.
class AppShadows {
  AppShadows._();
  static const sm = [
    BoxShadow(color: Color(0x0F0F172A), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const md = [
    BoxShadow(color: Color(0x140F172A), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const lg = [
    BoxShadow(color: Color(0x1F0F172A), blurRadius: 40, offset: Offset(0, 16)),
  ];
  // Brand / FAB elements get a colored violet glow rather than a grey shadow.
  static const brand = [
    BoxShadow(color: Color(0x596339D9), blurRadius: 28, offset: Offset(0, 12)),
  ];
  static const fab = [
    BoxShadow(color: Color(0x664F46E5), blurRadius: 24, offset: Offset(0, 10)),
  ];
}
