import 'dart:io';

import 'package:flutter/material.dart';

import '../models/tutorial.dart';
import '../theme/app_colors.dart';

/// Imagen del tutorial: archivo offline → asset del APK → URL → icono.
class TutorialImage extends StatelessWidget {
  const TutorialImage({
    super.key,
    required this.tutorial,
    this.iconSize = 56,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  final Tutorial tutorial;
  final double iconSize;
  final BorderRadius? borderRadius;

  /// En miniaturas suele ser [BoxFit.cover]; en pantalla completa, [BoxFit.contain].
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppRadii.control);

    Widget placeholder = ColoredBox(
      color: tutorial.color,
      child: Center(
        child: Icon(
          tutorial.icon,
          size: iconSize,
          color: AppColors.textPrimary,
        ),
      ),
    );

    Widget networkOrPlaceholder() {
      if (tutorial.hasNetworkImage) {
        return Image.network(
          tutorial.imageUrl,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) => placeholder,
        );
      }
      return placeholder;
    }

    Widget image;
    if (tutorial.hasLocalImage) {
      image = Image.file(
        File(tutorial.localImagePath),
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          // Si falla el archivo bajado, probamos el asset del APK.
          if (tutorial.hasBundledImage) {
            return Image.asset(
              tutorial.resolvedImageAsset,
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) =>
                  networkOrPlaceholder(),
            );
          }
          return networkOrPlaceholder();
        },
      );
    } else if (tutorial.hasBundledImage) {
      image = Image.asset(
        tutorial.resolvedImageAsset,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => networkOrPlaceholder(),
      );
    } else {
      image = networkOrPlaceholder();
    }

    return ClipRRect(borderRadius: radius, child: image);
  }
}
