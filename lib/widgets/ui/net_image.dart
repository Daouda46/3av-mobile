import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../constants/constants.dart';
import '../../theme/app_colors.dart';
import 'skeleton.dart';

/// Image réseau (chemin API) avec cache, squelette de chargement et repli.
class NetImage extends StatelessWidget {
  final String? path;
  final double? width;
  final double? height;
  const NetImage({super.key, this.path, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: AppColors.primaryLight, size: 32),
    );
    if (path == null || path!.isEmpty) return placeholder;
    return CachedNetworkImage(
      imageUrl: '$imageUrl/$path',
      width: width,
      height: height,
      fit: BoxFit.cover,
      placeholder: (_, __) => Shimmer(child: SkeletonBox(width: width, height: height ?? 240, radius: 0)),
      errorWidget: (_, __, ___) => placeholder,
    );
  }
}
