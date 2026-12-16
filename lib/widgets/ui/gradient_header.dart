import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// En-tête de page avec dégradé de marque, motifs décoratifs et coins arrondis.
///
/// [bottom] s'affiche sous le titre (recherche, onglets, chiffres clés…).
class GradientHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;
  final bool showBack;
  final EdgeInsets padding;
  final Gradient gradient;

  const GradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.showBack = false,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.gradient = AppColors.heroGradient,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final canPop = showBack && Navigator.of(context).canPop();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: Stack(
          children: [
            const Positioned(top: -60, right: -40, child: _Orb(size: 180, opacity: 0.10)),
            const Positioned(bottom: -70, left: -30, child: _Orb(size: 160, opacity: 0.07)),
            Positioned(
              top: 30 + top,
              right: 70,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
              ),
            ),
            Padding(
              padding: padding.copyWith(top: padding.top + top),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (canPop) ...[
                        HeaderIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (leading != null) ...[leading!, const SizedBox(width: 12)],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (eyebrow != null)
                              Text(
                                eyebrow!,
                                style: AppTheme.font(
                                  size: 13,
                                  color: Colors.white.withOpacity(0.75),
                                ),
                              ),
                            Text(
                              title,
                              style: AppTheme.font(
                                // Titres longs (noms complets) un peu plus petits,
                                // mais toujours affichés en entier.
                                size: title.length > 40
                                    ? 18
                                    : title.length > 24
                                        ? 20
                                        : 24,
                                weight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.6,
                                height: 1.2,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                style: AppTheme.font(
                                  size: 13,
                                  color: Colors.white.withOpacity(0.75),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      ...actions.expand((a) => [const SizedBox(width: 8), a]),
                    ],
                  ),
                  if (bottom != null) ...[const SizedBox(height: 20), bottom!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton rond translucide pour les en-têtes en dégradé.
class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final int? badge;

  const HeaderIconButton({super.key, required this.icon, this.onTap, this.tooltip, this.badge});

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.white.withOpacity(0.14),
      shape: CircleBorder(side: BorderSide(color: Colors.white.withOpacity(0.18))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
    return Tooltip(
      message: tooltip ?? '',
      child: badge == null || badge == 0
          ? button
          : Stack(
              clipBehavior: Clip.none,
              children: [
                button,
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badge',
                      style: AppTheme.font(size: 10, weight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Champ de recherche "verre dépoli" pour l'intérieur d'un [GradientHeader].
class HeaderSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  const HeaderSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: AppTheme.font(size: 15),
          decoration: InputDecoration(
            hintText: hint,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

/// Habillage dégradé pour les `AppBar` classiques des pages secondaires.
class AppBarStyle {
  AppBarStyle._();

  static const double toolbarHeight = 72;
  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle.light;
  static const ShapeBorder shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
  );
  /// Solid fallback colour, painted under the gradient so white text
  /// and icons always stay readable.
  static const Color color = AppColors.primaryDark;

  static Widget get background => const SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
        ),
      );
}

class _Orb extends StatelessWidget {
  final double size;
  final double opacity;
  const _Orb({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(opacity * 1.6), width: 24),
        color: Colors.white.withOpacity(opacity * 0.4),
      ),
    );
  }
}
