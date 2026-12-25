import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import 'dish_art.dart';

/// Cached remote image. Without a photo it shows a drawing of [dish], or
/// [fallbackIcon] when the picture isn't food.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.dish,
    this.fallbackIcon = Icons.restaurant_rounded,
    this.semanticLabel,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final DishKind? dish;
  final IconData fallbackIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    Widget placeholder() => Container(
          width: width,
          height: height,
          color: p.surfaceAlt,
          alignment: Alignment.center,
          child: dish != null
              ? DishArt(dish!, size: ((height ?? 48) * .84).clamp(24, 150))
              : Icon(fallbackIcon,
                  color: p.textHint,
                  size: ((height ?? 48) * 0.35).clamp(18, 40)),
        );

    final hasUrl = url != null && url!.trim().isNotEmpty;
    Widget image = hasUrl
        ? CachedNetworkImage(
            imageUrl: url!,
            width: width,
            height: height,
            fit: fit,
            memCacheWidth: width != null && width!.isFinite
                ? (width! * dpr).round()
                : null,
            fadeInDuration: const Duration(milliseconds: 180),
            placeholder: (_, __) =>
                Container(width: width, height: height, color: p.surfaceAlt),
            errorWidget: (_, __, ___) => placeholder(),
          )
        : placeholder();

    image = semanticLabel != null
        ? Semantics(image: true, label: semanticLabel, child: image)
        : ExcludeSemantics(child: image);
    return borderRadius == null
        ? image
        : ClipRRect(borderRadius: borderRadius!, child: image);
  }
}

/// Square picture of a dish or restaurant in a list row.
class DishPicture extends StatelessWidget {
  const DishPicture({
    super.key,
    required this.url,
    required this.dish,
    this.size = 60,
  });

  final String? url;
  final DishKind dish;
  final double size;

  @override
  Widget build(BuildContext context) => AppNetworkImage(
        url: url,
        dish: dish,
        width: size,
        height: size,
        borderRadius: BorderRadius.circular(
            size > 64 ? AppSpacing.radiusLg : AppSpacing.radiusMd),
      );
}
