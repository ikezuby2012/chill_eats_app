import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class AppNetworkImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AppNetworkImage({
    super.key, required this.url,
    this.width, this.height, this.fit = BoxFit.cover, this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget img = CachedNetworkImage(
      imageUrl: url, width: width, height: height, fit: fit,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: isDark ? AppColors.darkCard : const Color(0xFFE5E7EB),
        highlightColor: isDark ? AppColors.darkBorder : const Color(0xFFF9FAFB),
        child: Container(width: width, height: height, color: AppColors.darkCard),
      ),
      errorWidget: (_, __, ___) => Container(
        width: width, height: height,
        color: isDark ? AppColors.darkCard : AppColors.lightBorder,
        child: const Icon(Icons.fastfood, color: AppColors.textGrey),
      ),
    );
    if (borderRadius != null) return ClipRRect(borderRadius: borderRadius!, child: img);
    return img;
  }
}