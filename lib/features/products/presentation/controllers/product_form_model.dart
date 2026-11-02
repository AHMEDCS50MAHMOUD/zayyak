import 'package:flutter/foundation.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/entities/product_variant.dart';
import 'package:zayyak/features/products/presentation/widgets/product_options.dart';

/// Editing state of the size x color matrix of one product.
/// Pure presentation logic: no Flutter widgets, no network.
class ProductFormModel extends ChangeNotifier {
  ProductFormModel({Product? initial}) {
    if (initial == null) return;
    for (final v in initial.variants) {
      _sizes.add(v.size);
      _colors.add(v.color);
      _stock[(v.size, v.color)] = v.stock;
      _priceOverride[(v.size, v.color)] = v.priceOverride;
    }
    _colorImages.addAll(initial.colorImages);
  }

  final Set<String> _sizes = {};
  final Set<String> _colors = {};
  final Map<(String, String), int> _stock = {};
  final Map<(String, String), double?> _priceOverride = {};
  final Map<String, String> _colorImages = {};

  Set<String> get sizes => Set.unmodifiable(_sizes);
  Set<String> get colors => Set.unmodifiable(_colors);

  List<String> get orderedSizes => _sorted(_sizes, ProductOptions.allSizes);
  List<String> get orderedColors => _sorted(_colors, ProductOptions.colorNames);

  String? imageOf(String color) => _colorImages[color];

  int stockOf(String size, String color) => _stock[(size, color)] ?? 0;

  void toggleSize(String size) {
    if (!_sizes.remove(size)) _sizes.add(size);
    notifyListeners();
  }

  void addSize(String size) {
    final value = size.trim();
    if (value.isEmpty) return;
    _sizes.add(value);
    notifyListeners();
  }

  void toggleColor(String color) {
    if (_colors.remove(color)) {
      _colorImages.remove(color);
    } else {
      _colors.add(color);
    }
    notifyListeners();
  }

  void addColor(String color) {
    final value = color.trim();
    if (value.isEmpty) return;
    _colors.add(value);
    notifyListeners();
  }

  // No notifyListeners: the text field already shows what was typed.
  void setStock(String size, String color, int value) {
    _stock[(size, color)] = value < 0 ? 0 : value;
  }

  void setColorImage(String color, String url) {
    _colorImages[color] = url;
    notifyListeners();
  }

  /// Returns a user-facing problem, or null when the form is valid.
  String? validate() {
    if (_sizes.isEmpty) return 'اختر مقاساً واحداً على الأقل';
    if (_colors.isEmpty) return 'اختر لوناً واحداً على الأقل';
    for (final color in orderedColors) {
      if (!_colorImages.containsKey(color)) {
        return 'أضف صورة للون $color';
      }
    }
    return null;
  }

  Map<String, String> buildColorImages() => {
        for (final color in orderedColors) color: _colorImages[color]!,
      };

  List<ProductVariant> buildVariants() => [
        for (final color in orderedColors)
          for (final size in orderedSizes)
            ProductVariant(
              size: size,
              color: color,
              stock: stockOf(size, color),
              priceOverride: _priceOverride[(size, color)],
            ),
      ];

  static List<String> _sorted(Iterable<String> values, List<String> preset) {
    int rank(String v) {
      final i = preset.indexOf(v);
      return i == -1 ? preset.length : i;
    }

    return values.toList()
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        return byRank != 0 ? byRank : a.compareTo(b);
      });
  }
}
