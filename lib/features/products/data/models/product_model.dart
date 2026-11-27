import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/products/data/models/product_variant_model.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.storeId,
    required super.name,
    required super.basePrice,
    required super.isActive,
    required super.colorImages,
    required super.variants,
    super.categoryId,
    super.description,
    super.storeName,
    super.avgRating,
    super.reviewCount,
  });

  /// Expects a `products` row with embedded `product_variants(*)`
  /// and optionally `stores(name)`.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawVariants = (json['product_variants'] as List?) ?? const [];
    final store = json['stores'];

    return ProductModel(
      id: json['id'] as String,
      storeId: json['store_id'] as String,
      storeName: store is Map ? store['name'] as String? : null,
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      categoryId: json['category_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      basePrice: (json['base_price'] as num).toDouble(),
      isActive: json['is_active'] as bool,
      colorImages: _parseColorImages(json),
      variants: [
        for (final v in rawVariants)
          ProductVariantModel.fromJson(Map<String, dynamic>.from(v as Map)),
      ],
    );
  }

  static Map<String, String> _parseColorImages(Map<String, dynamic> json) {
    final result = <String, String>{};

    final raw = json['color_images'] ??
        json['images'] ??
        json['image_url'] ??
        json['cover_image'] ??
        json['image'] ??
        json['photo'] ??
        json['picture'] ??
        json['thumbnail'];

    if (raw != null) {
      dynamic data = raw;
      if (raw is String && raw.trim().isNotEmpty) {
        final trimmed = raw.trim();
        if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
          try {
            data = jsonDecode(trimmed);
          } catch (_) {
            data = trimmed;
          }
        } else {
          data = trimmed;
        }
      }

      if (data is Map) {
        for (final entry in data.entries) {
          final k = entry.key?.toString() ?? '';
          final v = _fixUrl(entry.value?.toString() ?? '');
          if (k.isNotEmpty && v.isNotEmpty) {
            result[k] = v;
          }
        }
      } else if (data is List) {
        for (var i = 0; i < data.length; i++) {
          final item = data[i];
          if (item is Map) {
            final key = item['color']?.toString() ??
                item['name']?.toString() ??
                'default_$i';
            final val = _fixUrl(
              (item['image'] ?? item['url'] ?? item['image_url'] ?? item['photo'])?.toString() ?? '',
            );
            if (val.isNotEmpty) {
              result[key] = val;
            }
          } else if (item is String && item.trim().isNotEmpty) {
            final val = _fixUrl(item);
            if (val.isNotEmpty) {
              result['default_$i'] = val;
            }
          }
        }
      } else if (data is String && data.trim().isNotEmpty) {
        final val = _fixUrl(data);
        if (val.isNotEmpty) {
          result['default'] = val;
        }
      }
    }

    // Fallback: check product_variants for image_url or color_image if color_images is empty
    if (result.isEmpty && json['product_variants'] is List) {
      for (final v in (json['product_variants'] as List)) {
        if (v is Map) {
          final color = (v['color'] ?? 'default').toString();
          final img = (v['image_url'] ?? v['image'] ?? v['color_image'] ?? v['photo'])?.toString();
          if (img != null && img.trim().isNotEmpty) {
            final fixed = _fixUrl(img);
            if (fixed.isNotEmpty) {
              result[color] = fixed;
            }
          }
        }
      }
    }

    return result;
  }

  static String _fixUrl(String rawUrl) {
    var url = rawUrl.trim();
    if (url.isEmpty || url == 'null') return '';

    // Remove surrounding quotes if any
    if ((url.startsWith('"') && url.endsWith('"')) || (url.startsWith("'") && url.endsWith("'"))) {
      url = url.substring(1, url.length - 1).trim();
    }

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    try {
      var path = url;
      if (path.startsWith('product-images/')) {
        path = path.replaceFirst('product-images/', '');
      }
      if (path.startsWith('/')) {
        path = path.substring(1);
      }
      return Supabase.instance.client.storage.from('product-images').getPublicUrl(path);
    } catch (_) {
      return url;
    }
  }
}
