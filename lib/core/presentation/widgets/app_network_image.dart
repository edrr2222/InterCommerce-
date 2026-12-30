import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Caché en disco: máximo 300 imágenes durante 7 días.
class ProductImageCacheManager extends CacheManager with ImageCacheManager {
  factory ProductImageCacheManager() => _instance;

  ProductImageCacheManager._()
    : super(
        Config(
          'productImages',
          stalePeriod: const Duration(days: 7),
          maxNrOfCacheObjects: 300,
        ),
      );

  static final _instance = ProductImageCacheManager._();
}

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _ImageError();

    return LayoutBuilder(
      builder: (context, constraints) {
        // En memoria se guarda la imagen ya redimensionada al tamaño en
        // pantalla, no el original, para reducir el consumo de RAM.
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final width = constraints.maxWidth.isFinite
            ? (constraints.maxWidth * dpr).round()
            : null;

        return CachedNetworkImage(
          imageUrl: url,
          cacheManager: ProductImageCacheManager(),
          memCacheWidth: width,
          fit: fit,
          fadeInDuration: const Duration(milliseconds: 200),
          placeholder: (_, _) => const _ImagePlaceholder(),
          errorWidget: (_, _, _) => const _ImageError(),
        );
      },
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
  );
}

class _ImageError extends StatelessWidget {
  const _ImageError();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.image_not_supported_outlined, color: colors.outline),
      ),
    );
  }
}
