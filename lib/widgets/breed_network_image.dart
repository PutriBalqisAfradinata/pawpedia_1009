import 'package:flutter/material.dart';

class BreedNetworkImage extends StatelessWidget {
  const BreedNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIconSize = 32,
    this.semanticLabel,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double placeholderIconSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final url = imageUrl?.trim();

    Widget content;
    if (url == null || url.isEmpty) {
      content = _FallbackBox(
        colorScheme: colorScheme,
        iconSize: placeholderIconSize,
      );
    } else {
      content = Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          final expected = loadingProgress.expectedTotalBytes;
          final loaded = loadingProgress.cumulativeBytesLoaded;
          final progress = expected != null && expected > 0
              ? loaded / expected
              : null;

          return Container(
            width: width,
            height: height,
            color: colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                value: progress,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _FallbackBox(
            colorScheme: colorScheme,
            iconSize: placeholderIconSize,
          );
        },
      );
    }

    final sized = SizedBox(width: width, height: height, child: content);
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: sized);
    }
    return sized;
  }
}

class _FallbackBox extends StatelessWidget {
  const _FallbackBox({
    required this.colorScheme,
    required this.iconSize,
  });

  final ColorScheme colorScheme;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: colorScheme.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.pets_rounded,
        size: iconSize,
        color: colorScheme.onSecondaryContainer,
      ),
    );
  }
}
