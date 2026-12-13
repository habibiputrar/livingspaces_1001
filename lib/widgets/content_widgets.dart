import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.horizontal = false});

  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final asset = dark
        ? 'logo_inverse'
        : horizontal
        ? 'logo_horizontal'
        : 'logo_vertical';
    return Image.asset(
      'assets/branding/$asset.webp',
      width: horizontal ? 140 : 144,
      height: horizontal ? 48 : 112,
      fit: BoxFit.contain,
      semanticLabel: 'Living Spaces',
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineSmall),
        if (subtitle case final description?)
          Text(
            description,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
      ],
    );
  }
}

class ContentMessage extends StatelessWidget {
  const ContentMessage(this.message, {super.key, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry case final retry?)
            TextButton(onPressed: retry, child: const Text('Coba lagi')),
        ],
      ),
    ),
  );
}

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({super.key, required this.url, this.heroTag});

  final String url;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: colors.secondaryContainer,
        child: Image.network(
          url,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, error, stack) => Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: colors.onSurfaceVariant,
              semanticLabel: 'Gambar tidak tersedia',
            ),
          ),
        ),
      ),
    );
    return heroTag == null ? image : Hero(tag: heroTag!, child: image);
  }
}
