import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../constants/constants.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Avatar réseau avec cache, initiales en repli et anneau optionnel.
class AppAvatar extends StatelessWidget {
  /// Chemin relatif renvoyé par l'API (préfixé par [imageUrl]), URL complète,
  /// ou image embarquée préfixée par `asset:` (ex. `asset:images/logo.jpg`).
  final String? image;
  final String name;
  final double size;
  final Color ringColor;
  final double ringWidth;
  final bool online;

  const AppAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 56,
    this.ringColor = Colors.white,
    this.ringWidth = 0,
    this.online = false,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Color get _tint {
    const palette = [
      AppColors.primary,
      AppColors.accent,
      AppColors.success,
      Color(0xFF7C3AED),
      Color(0xFF0891B2),
      Color(0xFFDB2777),
    ];
    return palette[name.hashCode.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final raw = image?.trim() ?? '';
    // "default.png" = pas de photo côté serveur → initiales.
    final hasImage = raw.isNotEmpty && raw != 'default.png' && raw != 'null';
    final isAsset = raw.startsWith('asset:');
    final url = !hasImage
        ? null
        : isAsset
            ? raw.substring('asset:'.length)
            : raw.startsWith('http')
                ? raw
                : '$imageUrl/${raw.replaceFirst(RegExp(r'^/+'), '')}';

    final fallback = Container(
      color: _tint.withOpacity(0.14),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: AppTheme.font(size: size * 0.34, weight: FontWeight.w800, color: _tint),
      ),
    );

    final avatar = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ringWidth > 0 ? ringColor : null,
      ),
      child: ClipOval(
        child: url == null
            ? fallback
            : isAsset
                ? Image.asset(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback)
                : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => fallback,
                errorWidget: (_, __, ___) => fallback,
              ),
      ),
    );

    if (!online) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: size * 0.02,
          bottom: size * 0.02,
          child: Container(
            width: size * 0.26,
            height: size * 0.26,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
