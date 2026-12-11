import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/cart/domain/entities/cart_item.dart';
import 'package:zayyak/features/cart/presentation/providers/cart_providers.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/entities/product_variant.dart';
import 'package:zayyak/features/products/presentation/widgets/product_options.dart';
import 'package:zayyak/features/reviews/presentation/widgets/product_reviews_section.dart';
import 'package:zayyak/shared/widgets/color_selector.dart';
import 'package:zayyak/shared/widgets/loading_skeleton.dart';
import 'package:zayyak/shared/widgets/price_widget.dart';
import 'package:zayyak/shared/widgets/quantity_selector.dart';
import 'package:zayyak/shared/widgets/size_selector.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({required this.product, super.key});

  final Product product;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  late String _color;
  String? _size;
  int _quantity = 1;
  late final PageController _imageCtrl;
  int _imagePage = 0;

  Product get p => widget.product;

  List<String> get _colors =>
      ProductOptions.sortColors(p.variants.map((v) => v.color));

  List<String> get _sizesForColor => ProductOptions.sortSizes(
    p.variants.where((v) => v.color == _color).map((v) => v.size),
  );

  Set<String> get _inStockColors => p.variants
      .where((v) => v.stock > 0)
      .map((v) => v.color)
      .toSet();

  Set<String> get _inStockSizesForColor => p.variants
      .where((v) => v.color == _color && v.stock > 0)
      .map((v) => v.size)
      .toSet();

  ProductVariant? _variant(String color, String? size) {
    for (final v in p.variants) {
      if (v.color == color && v.size == size) return v;
    }
    return null;
  }

  String? _firstAvailableSize() {
    for (final size in _sizesForColor) {
      if (_inStockSizesForColor.contains(size)) return size;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final inStock = _inStockColors;
    _color = inStock.isNotEmpty ? _colors.firstWhere(inStock.contains) : _colors.first;
    _size = _firstAvailableSize();
    _imageCtrl = PageController();
  }

  @override
  void dispose() {
    _imageCtrl.dispose();
    super.dispose();
  }

  void _onColorChanged(String color) {
    setState(() {
      _color = color;
      final stillOk = _inStockSizesForColor.contains(_size);
      if (!stillOk) _size = _firstAvailableSize();
      _quantity = 1;
      final colorIndex = _colors.indexOf(color);
      if (colorIndex >= 0) {
        _imageCtrl.animateToPage(
          colorIndex,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  Future<void> _addToCart(ProductVariant variant) async {
    final price = variant.priceOverride ?? p.basePrice;
    await ref.read(cartControllerProvider.notifier).add(
      CartItem(
        variantId: variant.id!,
        productId: p.id,
        storeId: p.storeId,
        storeName: p.storeName ?? 'متجر',
        productName: p.name,
        size: variant.size,
        color: variant.color,
        unitPrice: price,
        quantity: _quantity,
        maxQuantity: variant.stock,
        imageUrl: p.colorImages[variant.color] ?? p.coverImage,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تمت الإضافة إلى سلتك'),
        action: SnackBarAction(
          label: 'عرض السلة',
          textColor: AppColors.taupeLight,
          // go(), not push(): the cart is a tab inside the ShellRoute, and
          // pushing it over a page that already sits on that shell makes the
          // Navigator see two pages with the same key (and crash).
          onPressed: () => context.go(AppRoutes.cart),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final variant = _variant(_color, _size);
    final stock = variant?.stock ?? 0;
    final price = variant?.priceOverride ?? p.basePrice;
    final canAdd = variant != null && variant.id != null && stock > 0;

    final galleryUrls = <String>[];
    for (final c in _colors) {
      final url = p.colorImages[c] ?? p.coverImage;
      if (url != null && url.isNotEmpty && !galleryUrls.contains(url)) {
        galleryUrls.add(url);
      }
    }
    if (galleryUrls.isEmpty) {
      for (final url in p.colorImages.values) {
        if (url.isNotEmpty && !galleryUrls.contains(url)) {
          galleryUrls.add(url);
        }
      }
    }
    if (galleryUrls.isEmpty && p.coverImage != null && p.coverImage!.isNotEmpty) {
      galleryUrls.add(p.coverImage!);
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: _CircleBtn(
            icon: Icons.arrow_back_ios_rounded,
            onTap: () => context.pop(),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: _CircleBtn(
              icon: Icons.shopping_bag_outlined,
              onTap: () => context.go(AppRoutes.cart),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        price: price,
        canAdd: canAdd,
        stock: stock,
        onAdd: canAdd ? () => _addToCart(variant) : null,
        quantity: _quantity,
        onQuantityChanged: (v) => setState(() => _quantity = v),
      ),
      body: CustomScrollView(
        slivers: [
          // ── Image gallery ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.52,
              child: Stack(
                children: [
                  if (galleryUrls.isNotEmpty)
                    PageView.builder(
                      controller: _imageCtrl,
                      itemCount: galleryUrls.length,
                      onPageChanged: (i) {
                        setState(() {
                          _imagePage = i;
                          if (i < _colors.length) {
                            _onColorChanged(_colors[i]);
                          }
                        });
                      },
                      itemBuilder: (context, index) {
                        final url = galleryUrls[index];
                        return CachedNetworkImage(
                          imageUrl: url,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const SkeletonBox(
                            height: double.infinity,
                            radius: 0,
                          ),
                          errorWidget: (_, __, ___) => Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const _ImagePlaceholder(),
                          ),
                        );
                      },
                    )
                  else
                    const _ImagePlaceholder(),
                  // Dots
                  if (galleryUrls.length > 1)
                    Positioned(
                      bottom: AppSpacing.md,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < galleryUrls.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _imagePage ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i == _imagePage
                                    ? AppColors.white
                                    : AppColors.white.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Product info ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.storeName != null)
                    Text(
                      p.storeName!,
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 12,
                        color: AppColors.mutedText,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PriceWidget(
                    price: price,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (p.description != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      p.description!,
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 14,
                        color: AppColors.mutedText,
                        height: 1.7,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Color ──────────────────────────────────────────────
                  Row(
                    children: [
                      const Text(
                        'اللون:',
                        style: TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _color,
                        style: const TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 15,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ColorSelector(
                    colors: _colors,
                    selected: _color,
                    enabledColors: _inStockColors,
                    onSelect: _onColorChanged,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Size ───────────────────────────────────────────────
                  const Text(
                    'المقاس:',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizeSelector(
                    sizes: _sizesForColor,
                    selected: _size,
                    enabledSizes: _inStockSizesForColor,
                    onSelect: (s) => setState(() {
                      _size = s;
                      _quantity = 1;
                    }),
                  ),
                  if (stock > 0 && stock <= 3) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'متبقي $stock قطع فقط!',
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (!canAdd && _size != null)
                    const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        'هذا الخيار غير متوفر حالياً',
                        style: TextStyle(
                          fontFamily: AppFonts.family,
                          fontSize: 13,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ProductReviewsSection(
              productId: p.id,
              productName: p.name,
              avgRating: p.avgRating,
              reviewCount: p.reviewCount,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: AppColors.charcoal),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.price,
    required this.canAdd,
    required this.stock,
    required this.onAdd,
    required this.quantity,
    required this.onQuantityChanged,
  });

  final double price;
  final bool canAdd;
  final int stock;
  final VoidCallback? onAdd;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  String _fmt(double v) {
    final s = v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
    return '$s ج.م';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        MediaQuery.of(context).padding.bottom + AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.divider, width: .8)),
      ),
      child: Row(
        children: [
          if (canAdd) ...[
            QuantitySelector(
              value: quantity,
              max: stock,
              onChanged: onQuantityChanged,
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: FilledButton(
              onPressed: onAdd,
              style: FilledButton.styleFrom(
                backgroundColor: canAdd ? AppColors.charcoal : AppColors.border,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
              child: Text(
                canAdd
                    ? 'أضف للسلة · ${_fmt(price * quantity)}'
                    : 'اختر المقاس أولاً',
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: AppColors.surface,
        child: Center(
          child: Icon(Icons.image_outlined, size: 48, color: AppColors.border),
        ),
      );
}