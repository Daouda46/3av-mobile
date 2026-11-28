import 'package:flutter/material.dart';

/// Palette 3AV — dérivée du logo (bleu institutionnel, orange, vert).
class AppColors {
  AppColors._();

  // ── Marque ────────────────────────────────────────────────
  static const Color primary = Color(0xFF1565D8);
  static const Color primaryDark = Color(0xFF0B3B8C);
  static const Color primaryDeep = Color(0xFF071F4D);
  static const Color primaryLight = Color(0xFF4C8DF6);
  static const Color primarySoft = Color(0xFFE8F1FE);

  static const Color accent = Color(0xFFFF8A1F);
  static const Color accentSoft = Color(0xFFFFF1E3);

  static const Color success = Color(0xFF1F9D55);
  static const Color successSoft = Color(0xFFE4F6EB);
  static const Color warning = Color(0xFFF5A524);
  static const Color warningSoft = Color(0xFFFFF6E0);
  static const Color danger = Color(0xFFE5484D);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color info = Color(0xFF0EA5E9);

  // ── Neutres ───────────────────────────────────────────────
  static const Color ink = Color(0xFF0F1B2D);
  static const Color body = Color(0xFF475569);
  static const Color muted = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE6EAF2);
  static const Color fill = Color(0xFFF1F4F9);
  static const Color background = Color(0xFFF4F7FC);
  static const Color surface = Colors.white;

  // ── Dégradés ──────────────────────────────────────────────
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDeep, primaryDark, primary],
    stops: [0.0, 0.45, 1.0],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFA94D), accent],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34C779), success],
  );

  /// Ombre douce teintée de la couleur de marque.
  static List<BoxShadow> softShadow([Color color = primary]) => [
        BoxShadow(
          color: color.withOpacity(0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  /// Convertit "#RRGGBB" en Color (repli sur [fallback]).
  static Color fromHex(String? hex, {Color fallback = primary}) {
    try {
      if (hex == null || hex.isEmpty) return fallback;
      return Color(int.parse(hex.replaceFirst('#', '0xff')));
    } catch (_) {
      return fallback;
    }
  }

  static Color darken(Color color, [double amount = 0.12]) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}
