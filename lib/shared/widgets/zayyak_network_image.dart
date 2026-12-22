import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';

/// Product / banner photography with a soft loading state.
///
/// Tries the cached image first; if that fails (some browsers reject the
/// cache manager's request) it falls back to a plain network image, and
/// finally to a quiet placeholder. Never throws a red error box.
class ZayyakNetworkImage extends StatelessWidget {
  const ZayyakNetworkImage({
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    super.key,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final src = url;
    if (src == null || src.isEmpty) return const ImagePlaceholder();

    return CachedNetworkImage(
      imageUrl: src,
      fit: fit,
      width: width,
      height: height,
      placeholder: (_, __) =>
          const SkeletonBox(height: double.infinity, radius: 0),
      errorWidget: (_, __, ___) => Image.network(
        src,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => const ImagePlaceholder(),
      ),
    );
  }
}

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.softBeige,
      child: Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 30,
          color: AppColors.mutedGray,
        ),
      ),
    );
  }
}
