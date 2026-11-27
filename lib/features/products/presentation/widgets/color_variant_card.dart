import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One color of the product: its image and the stock of every size.
class ColorVariantCard extends StatelessWidget {
  const ColorVariantCard({
    required this.color,
    required this.sizes,
    required this.stockOf,
    required this.onStockChanged,
    required this.onPickImage,
    this.swatch,
    this.imageUrl,
    this.uploading = false,
    super.key,
  });

  final String color;
  final Color? swatch;
  final String? imageUrl;
  final bool uploading;
  final List<String> sizes;
  final int Function(String size) stockOf;
  final void Function(String size, int value) onStockChanged;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (swatch != null) ...[
                  CircleAvatar(
                    radius: 8,
                    backgroundColor: swatch,
                    child: swatch == Colors.white
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                            child: const SizedBox.expand(),
                          )
                        : null,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  color,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ImageBox(
                  imageUrl: imageUrl,
                  uploading: uploading,
                  onTap: uploading ? null : onPickImage,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final size in sizes)
                        SizedBox(
                          width: 84,
                          child: TextFormField(
                            // Stable key keeps typed values when sizes change.
                            key: ValueKey('$color|$size'),
                            initialValue: stockOf(size).toString(),
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              labelText: size,
                              isDense: true,
                            ),
                            onChanged: (text) =>
                                onStockChanged(size, int.tryParse(text) ?? 0),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageBox extends StatelessWidget {
  const _ImageBox({
    required this.imageUrl,
    required this.uploading,
    required this.onTap,
  });

  final String? imageUrl;
  final bool uploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
          color: scheme.surfaceContainerHighest,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null && imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              )
            else
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined),
                  SizedBox(height: 4),
                  Text('صورة', style: TextStyle(fontSize: 12)),
                ],
              ),
            if (uploading)
              const ColoredBox(
                color: Colors.black38,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
